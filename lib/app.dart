import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/domain/entities/entities.dart';
import 'core/domain/enums.dart';
import 'core/domain/finance_data.dart';
import 'core/l10n/l10n.dart';
import 'core/l10n/locale_providers.dart';
import 'core/providers/core_providers.dart';
import 'core/providers/data_providers.dart';
import 'core/router/app_router.dart';
import 'core/services/app_lock.dart';
import 'core/services/home_widget_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/privacy_shield_service.dart';
import 'core/sync/sync_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/dates.dart';
import 'core/utils/haptics.dart';
import 'core/widgets/lock_gate.dart';
import 'core/widgets/money_text.dart';
import 'features/app_update/application/update_providers.dart';
import 'features/dashboard/application/reminder_providers.dart';
import 'features/portfolio/application/market_providers.dart';
import 'features/transactions/presentation/quick_add_sheet.dart';

/// Radice dell'app: tema pastello live, lingua, router, blocco biometrico e
/// attività di manutenzione (registrazione automatica delle ricorrenze,
/// notifiche, ricalcolo al cambio di giorno).
class FinCoupleApp extends ConsumerStatefulWidget {
  const FinCoupleApp({super.key});

  @override
  ConsumerState<FinCoupleApp> createState() => _FinCoupleAppState();
}

class _FinCoupleAppState extends ConsumerState<FinCoupleApp>
    with WidgetsBindingObserver {
  DateTime? _lastAutoPost;
  DateTime? _lastQuotesCheck;
  bool _autoPosting = false;
  Timer? _notificationsDebounce;
  Timer? _midnightTimer;
  String? _pendingWidgetAction;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
    final initialSettings = ref.read(settingsControllerProvider);
    Haptics.enabled = initialSettings.hapticsEnabled;
    unawaited(
      PrivacyShieldService.instance.setEnabled(initialSettings.biometricLock),
    );
    HomeWidgetService.instance.setActionHandler(_handleWidgetAction);
    // Controllo aggiornamenti su GitHub all'avvio (se non bloccata), retry
    // dello schermo privacy e gestione eventuale apertura da widget Home.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        PrivacyShieldService.instance.setEnabled(
          ref.read(settingsControllerProvider).biometricLock,
        ),
      );
      unawaited(_checkInitialWidgetAction());
      _syncHomeWidgets();
      if (!ref.read(appLockProvider).locked) {
        unawaited(ref.read(updateControllerProvider.notifier).checkIfDue());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HomeWidgetService.instance.setActionHandler(null);
    _notificationsDebounce?.cancel();
    _midnightTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkInitialWidgetAction() async {
    final action = await HomeWidgetService.instance.consumeInitialAction();
    if (action != null && mounted) {
      _handleWidgetAction(action);
    }
  }

  void _handleWidgetAction(String action) {
    if (!mounted) return;
    if (action != 'quick_add') return;
    if (ref.read(appLockProvider).locked ||
        !ref.read(sessionControllerProvider).isReady) {
      _pendingWidgetAction = action;
      return;
    }
    _pendingWidgetAction = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(appLockProvider).locked) return;
      final navContext =
          ref.read(appRouterProvider).routerDelegate.navigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        showQuickAdd(navContext);
      }
    });
  }

  void _syncHomeWidgets([FinanceData? explicitData]) {
    final data = explicitData ?? ref.read(financeDataOrNullProvider);
    if (data == null) return;
    final settings = ref.read(settingsControllerProvider);
    unawaited(
      HomeWidgetService.instance.syncFromData(
        data,
        settings: settings,
        l10n: L10n.current,
      ),
    );
  }

  void _runActiveHousekeeping() {
    _refreshIfDayChanged();
    _scheduleMidnightRefresh();
    _lastAutoPost = null;
    final data = ref.read(financeDataOrNullProvider);
    if (data != null) unawaited(_autoPost(data));
    _lastQuotesCheck = null;
    if (data?.hasQuotedHoldings ?? false) _refreshQuotesIfStale();
    unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    unawaited(ref.read(updateControllerProvider.notifier).checkIfDue());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = ref.read(appLockProvider.notifier);
    switch (state) {
      case AppLifecycleState.inactive:
        lock.onInactive();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        lock.onBackground();
      case AppLifecycleState.resumed:
        final wasSuspended = lock.isLifecycleSuspended;
        lock.onForeground();
        if (wasSuspended || ref.read(appLockProvider).locked) return;
        _runActiveHousekeeping();
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    // Lingua di sistema cambiata: conta solo con la preferenza "Sistema".
    final device = (locales == null || locales.isEmpty)
        ? WidgetsBinding.instance.platformDispatcher.locale
        : locales.first;
    ref.read(deviceLocaleProvider.notifier).update(device);
  }

  /// "Oggi" è fissato quando i dati vengono letti: se nel frattempo è
  /// cambiato il giorno (app aperta a cavallo della mezzanotte o ripresa
  /// dal background), Safe-to-Spend, liquidità e scadenze si ricalcolano.
  void _refreshIfDayChanged() {
    final data = ref.read(financeDataOrNullProvider);
    if (data != null && !Dates.isSameDay(data.now, DateTime.now())) {
      ref.invalidate(financeDataProvider);
    }
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final midnight = Dates.addDays(Dates.dateOnly(now), 1);
    _midnightTimer = Timer(
      midnight.difference(now) + const Duration(seconds: 1),
      () {
        if (!mounted) return;
        _refreshIfDayChanged();
        _scheduleMidnightRefresh();
      },
    );
  }

  /// Dopo un cambio di lingua ricostruisce ogni widget, anche quelli che
  /// non dipendono da `Localizations` (importi, date, etichette degli enum
  /// formattati con [L10n.current]); navigazione e stato restano intatti.
  void _rebuildAll() {
    void mark(Element element) {
      element.markNeedsBuild();
      element.visitChildren(mark);
    }

    if (mounted) (context as Element).visitChildren(mark);
  }

  /// Registra stipendi e addebiti ricorrenti maturati (una volta al giorno).
  Future<void> _autoPost(FinanceData data) async {
    final today = Dates.today();
    if (_autoPosting ||
        (_lastAutoPost != null && Dates.isSameDay(_lastAutoPost!, today))) {
      return;
    }
    _autoPosting = true;
    _lastAutoPost = today;
    try {
      final isCloud = data.mode == DataMode.cloud;
      bool writable(String accountId) {
        final account = data.accountById[accountId];
        if (account == null) return false;
        return !isCloud || account.isJoint || account.ownerId == data.me.id;
      }

      await ref
          .read(financeRepositoryProvider)
          .postDueOccurrences(
            rules: data.allRecurring
                .where((r) => writable(r.accountId))
                .toList(),
            incomes: data.incomes
                .where((i) => !isCloud || i.partnerId == data.me.id)
                .toList(),
            coupleId: data.couple.id,
            fallbackPartnerId: data.me.id,
            couplePartnerId: data.partnerA?.id,
            defaultSplitMode: data.couple.splitMode,
            accounts: <String, Account>{
              for (final a in data.allAccounts) a.id: a,
            },
            confirmedKeys: data.confirmedIncomeKeys,
            shareA: (amount, mode, ratio) => data
                .splitFor(
                  amount,
                  mode ?? data.couple.splitMode,
                  overrideBp: ratio,
                )
                .a,
          );
    } catch (e) {
      debugPrint('Registrazione automatica non riuscita: $e');
      _lastAutoPost = null;
    } finally {
      _autoPosting = false;
    }
  }

  /// Quotazioni dei Conti Titoli vecchie di oltre 15 minuti: si aggiornano
  /// all'avvio e al ritorno in primo piano (al massimo ogni 5 minuti).
  void _refreshQuotesIfStale() {
    final now = DateTime.now();
    final last = _lastQuotesCheck;
    if (last != null && now.difference(last) < const Duration(minutes: 5)) {
      return;
    }
    _lastQuotesCheck = now;
    unawaited(
      ref.read(marketQuotesControllerProvider.notifier).refreshIfStale(),
    );
  }

  void _scheduleNotifications({bool clearDelivered = false}) {
    _notificationsDebounce?.cancel();
    _notificationsDebounce = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      final engine = ref.read(reminderEngineProvider);
      final enabled = ref.read(settingsControllerProvider).notificationsEnabled;
      if (engine == null) return;
      unawaited(
        NotificationService.instance.reschedule(
          engine.upcomingNotifications(),
          enabled: enabled,
          clearDelivered: clearDelivered,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(
      settingsControllerProvider.select(
        (s) => (s.palette, s.themeMode, s.privacyMode),
      ),
    );
    final (palette, themeMode, privacyMode) = appearance;
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(appLocaleProvider);

    // Tiene attivo il motore di sincronizzazione (solo in modalità cloud).
    ref.listen(syncControllerProvider, (_, _) {});
    ref.listen(settingsControllerProvider.select((s) => s.hapticsEnabled), (
      _,
      next,
    ) {
      Haptics.enabled = next;
    });
    ref.listen(settingsControllerProvider.select((s) => s.biometricLock), (
      _,
      next,
    ) {
      unawaited(PrivacyShieldService.instance.setEnabled(next));
    });
    ref.listen(appLockProvider.select((l) => l.locked), (previous, locked) {
      if (previous == true && !locked) {
        _runActiveHousekeeping();
        final pending = _pendingWidgetAction;
        if (pending != null) _handleWidgetAction(pending);
      }
    });
    ref.listen(financeDataOrNullProvider, (previous, next) {
      if (next == null) return;
      if (!ref.read(appLockProvider).locked) {
        unawaited(_autoPost(next));
        if (next.hasQuotedHoldings) _refreshQuotesIfStale();
      }
      _scheduleNotifications();
      _syncHomeWidgets(next);
      final pending = _pendingWidgetAction;
      if (pending != null) _handleWidgetAction(pending);
    });
    ref.listen(
      settingsControllerProvider.select(
        (s) => (
          s.notificationsEnabled,
          s.privacyMode,
          s.hideWidgetAmounts,
          s.palette,
        ),
      ),
      (previous, next) {
        final privacyEnabledNow = next.$2 && previous?.$2 != true;
        _scheduleNotifications(clearDelivered: privacyEnabledNow);
        _syncHomeWidgets();
      },
    );
    ref.listen(appLocaleProvider, (previous, next) {
      if (previous == next) return;
      // Testi delle notifiche programmate e dei widget nella nuova lingua.
      _scheduleNotifications();
      _syncHomeWidgets();
      WidgetsBinding.instance.addPostFrameCallback((_) => _rebuildAll());
    });

    return MaterialApp.router(
      title: 'FinCouple',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(palette, Brightness.light),
      darkTheme: AppTheme.build(palette, Brightness.dark),
      themeMode: themeMode,
      // Cambio palette o Light/Soft Dark: AnimatedTheme interpola colori,
      // superfici e FinColors (ThemeExtension.lerp) in modo continuo.
      themeAnimationDuration: const Duration(milliseconds: 550),
      themeAnimationCurve: Curves.easeInOutCubic,
      locale: locale,
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: L10n.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) => PrivacyScope(
        hidden: privacyMode,
        child: LockGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
