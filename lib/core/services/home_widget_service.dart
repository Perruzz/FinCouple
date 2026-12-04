import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../features/couple_sync/domain/ledger_engine.dart';
import '../../features/goals_pac/domain/budget_engine.dart';
import '../domain/enums.dart';
import '../domain/finance_data.dart';
import '../l10n/l10n.dart';
import '../providers/core_providers.dart';
import '../utils/dates.dart';
import '../utils/money.dart';

/// Fotografia leggera inviata ai widget nativi della schermata Home
/// (iOS WidgetKit + Android AppWidget).
@immutable
class HomeWidgetSnapshot {
  const HomeWidgetSnapshot({
    required this.safeTodayText,
    required this.safeMonthText,
    required this.safeRatio,
    required this.statusTone,
    required this.coupleStatusLabel,
    required this.coupleStatusAmount,
    required this.jointLabel,
    required this.jointAmount,
    required this.paletteName,
    required this.privacyMasked,
    required this.titleToday,
    required this.titleMonth,
    required this.quickAddLabel,
    required this.updatedAt,
  });

  final String safeTodayText;
  final String safeMonthText;
  final double safeRatio;

  /// `'ok'`, `'warning'` o `'alert'`.
  final String statusTone;
  final String coupleStatusLabel;
  final String coupleStatusAmount;
  final String jointLabel;
  final String jointAmount;
  final String paletteName;
  final bool privacyMasked;
  final String titleToday;
  final String titleMonth;
  final String quickAddLabel;
  final String updatedAt;

  /// Costruisce lo snapshot rispettando la privacy (Privacy Occhio o
  /// preferenza dedicata "Nascondi importi nei widget").
  factory HomeWidgetSnapshot.fromData(
    FinanceData data, {
    required BudgetBreakdown budget,
    required LedgerSummary ledger,
    required AppSettings settings,
    required AppLocalizations l10n,
  }) {
    final masked = settings.privacyMode || settings.hideWidgetAmounts;
    String fmt(int cents, {bool decimals = false}) {
      if (masked) return Money.masked;
      return decimals ? Money.format(cents) : Money.formatRounded(cents);
    }

    final ratio = budget.safeToSpendMonth <= 0
        ? (budget.remainingMonth >= 0 ? 1.0 : 0.0)
        : (budget.remainingMonth / budget.safeToSpendMonth).clamp(0.0, 1.0);
    final tone = budget.remainingMonth < 0
        ? 'alert'
        : (ratio < 0.25 ? 'warning' : 'ok');

    final totalLiquid = data.activeAccounts
        .where((a) => !a.type.isInvestment && !a.type.isLiability)
        .fold<int>(0, (s, a) => s + data.balanceOf(a.id));

    final String coupleLabel;
    final String coupleAmt;
    if (ledger.partnerB == null) {
      coupleLabel = l10n.netWorthLiquidity;
      coupleAmt = fmt(totalLiquid);
    } else if (ledger.isSettled) {
      coupleLabel = l10n.widgetCoupleEven;
      coupleAmt = fmt(0, decimals: true);
    } else {
      coupleLabel = l10n.widgetCoupleOwes(
        ledger.debtor!.displayName,
        ledger.creditor!.displayName,
      );
      coupleAmt = fmt(ledger.amount, decimals: true);
    }

    final joint = data.jointAccounts.firstOrNull;
    final jointLabel = joint?.name ?? l10n.netWorthLiquidity;
    final jointAmt = joint != null
        ? fmt(data.balanceOf(joint.id))
        : fmt(totalLiquid);

    return HomeWidgetSnapshot(
      safeTodayText: fmt(budget.safeToSpendToday),
      safeMonthText: fmt(budget.remainingMonth),
      safeRatio: ratio,
      statusTone: tone,
      coupleStatusLabel: coupleLabel,
      coupleStatusAmount: coupleAmt,
      jointLabel: jointLabel,
      jointAmount: jointAmt,
      paletteName: settings.palette.name,
      privacyMasked: masked,
      titleToday: l10n.widgetSafeToday,
      titleMonth: l10n.widgetLeftMonth,
      quickAddLabel: l10n.widgetQuickExpense,
      updatedAt: Dates.day(data.now),
    );
  }

  Map<String, Object?> toMap() => {
    'safeTodayText': safeTodayText,
    'safeMonthText': safeMonthText,
    'safeRatio': safeRatio,
    'statusTone': statusTone,
    'coupleStatusLabel': coupleStatusLabel,
    'coupleStatusAmount': coupleStatusAmount,
    'jointLabel': jointLabel,
    'jointAmount': jointAmount,
    'paletteName': paletteName,
    'privacyMasked': privacyMasked,
    'titleToday': titleToday,
    'titleMonth': titleMonth,
    'quickAddLabel': quickAddLabel,
    'updatedAt': updatedAt,
  };

  String toJsonString() => jsonEncode(toMap());
}

/// Ponte tra Flutter e i widget nativi Home Screen (iOS WidgetKit e Android
/// AppWidget), inclusa la gestione del deep link `fincouple://quick-add`.
class HomeWidgetService {
  HomeWidgetService._();

  static final HomeWidgetService instance = HomeWidgetService._();

  static const channel = MethodChannel('com.fincouple.app/widget');

  String? _lastPayload;
  void Function(String action)? _actionHandler;

  @visibleForTesting
  String? get lastPayload => _lastPayload;

  @visibleForTesting
  void reset() {
    _lastPayload = null;
    _actionHandler = null;
    channel.setMethodCallHandler(null);
  }

  /// Registra il listener per le azioni inviate dai widget quando l'app è già
  /// in esecuzione (`onWidgetAction`).
  void setActionHandler(void Function(String action)? handler) {
    _actionHandler = handler;
    if (kIsWeb) return;
    if (handler == null) {
      channel.setMethodCallHandler(null);
      return;
    }
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onWidgetAction') {
        final action = call.arguments as String?;
        if (action != null && action.isNotEmpty) {
          _actionHandler?.call(action);
        }
      }
    });
  }

  /// Legge e consuma l'eventuale azione che ha avviato l'app da un widget
  /// (es. `'quick_add'`).
  Future<String?> consumeInitialAction() async {
    if (kIsWeb) return null;
    try {
      final action = await channel.invokeMethod<String>('consumeInitialAction');
      return (action == null || action.isEmpty) ? null : action;
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('HomeWidgetService consumeInitialAction fallita: $e');
      return null;
    }
  }

  /// Invia lo snapshot ai widget nativi (aggiorna la cache locale solo dopo
  /// conferma nativa, così un canale non pronto viene ritentato).
  Future<bool> pushSnapshot(HomeWidgetSnapshot snapshot) async {
    if (kIsWeb) return false;
    final payload = snapshot.toJsonString();
    if (_lastPayload == payload) return true;
    try {
      await channel.invokeMethod<void>('updateSnapshot', snapshot.toMap());
      _lastPayload = payload;
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('HomeWidgetService updateSnapshot fallita: $e');
      return false;
    }
  }

  /// Rimuove i dati dai widget nativi (logout / svuota dispositivo).
  Future<void> clear() async {
    _lastPayload = null;
    if (kIsWeb) return;
    try {
      await channel.invokeMethod<void>('clearSnapshot');
    } on MissingPluginException {
      // Ambiente di test o piattaforma senza widget.
    } on PlatformException catch (e) {
      debugPrint('HomeWidgetService clearSnapshot fallita: $e');
    }
  }

  /// Helper di comodo: calcola lo snapshot dai motori di dominio e lo invia.
  Future<bool> syncFromData(
    FinanceData data, {
    required AppSettings settings,
    required AppLocalizations l10n,
  }) {
    final scope = data.partnerB == null ? BudgetScope.couple : BudgetScope.me;
    final budget = BudgetEngine(data).compute(scope);
    final ledger = LedgerEngine.compute(data);
    return pushSnapshot(
      HomeWidgetSnapshot.fromData(
        data,
        budget: budget,
        ledger: ledger,
        settings: settings,
        l10n: l10n,
      ),
    );
  }
}
