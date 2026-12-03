import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/domain/entities/entities.dart';
import 'core/domain/enums.dart';
import 'core/domain/finance_data.dart';
import 'core/providers/core_providers.dart';
import 'core/providers/data_providers.dart';
import 'core/router/app_router.dart';
import 'core/services/app_lock.dart';
import 'core/services/notification_service.dart';
import 'core/sync/sync_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/dates.dart';
import 'core/utils/haptics.dart';
import 'core/widgets/lock_gate.dart';
import 'features/app_update/application/update_providers.dart';
import 'features/dashboard/application/reminder_providers.dart';

/// Radice dell'app: tema pastello live, router, blocco biometrico e attività
/// di manutenzione (registrazione automatica delle ricorrenze, notifiche).
class FinCoupleApp extends ConsumerStatefulWidget {
  const FinCoupleApp({super.key});

  @override
  ConsumerState<FinCoupleApp> createState() => _FinCoupleAppState();
}

class _FinCoupleAppState extends ConsumerState<FinCoupleApp>
    with WidgetsBindingObserver {
  DateTime? _lastAutoPost;
  bool _autoPosting = false;
  Timer? _notificationsDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Controllo aggiornamenti su GitHub all'avvio (se sono passate 24 ore).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(updateControllerProvider.notifier).checkIfDue());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationsDebounce?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = ref.read(appLockProvider.notifier);
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        lock.onBackground();
      case AppLifecycleState.resumed:
        lock.onForeground();
        _lastAutoPost = null;
        final data = ref.read(financeDataOrNullProvider);
        if (data != null) unawaited(_autoPost(data));
        unawaited(ref.read(syncControllerProvider.notifier).syncNow());
        unawaited(ref.read(updateControllerProvider.notifier).checkIfDue());
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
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
            accounts: <String, Account>{
              for (final a in data.allAccounts) a.id: a,
            },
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

  void _scheduleNotifications() {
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
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final router = ref.watch(appRouterProvider);
    Haptics.enabled = settings.hapticsEnabled;

    // Tiene attivo il motore di sincronizzazione (solo in modalità cloud).
    ref.listen(syncControllerProvider, (_, _) {});
    ref.listen(financeDataOrNullProvider, (previous, next) {
      if (next == null) return;
      unawaited(_autoPost(next));
      _scheduleNotifications();
    });
    ref.listen(
      settingsControllerProvider.select((s) => s.notificationsEnabled),
      (_, _) => _scheduleNotifications(),
    );

    return MaterialApp.router(
      title: 'FinCouple',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(settings.palette, Brightness.light),
      darkTheme: AppTheme.build(settings.palette, Brightness.dark),
      themeMode: settings.themeMode,
      // Cambio palette o Light/Soft Dark: AnimatedTheme interpola colori,
      // superfici e FinColors (ThemeExtension.lerp) in modo continuo.
      themeAnimationDuration: const Duration(milliseconds: 550),
      themeAnimationCurve: Curves.easeInOutCubic,
      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('it', 'IT')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
      builder: (context, child) =>
          LockGate(child: child ?? const SizedBox.shrink()),
    );
  }
}
