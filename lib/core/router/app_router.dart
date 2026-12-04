import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/accounts/presentation/account_detail_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/calendar_forecast/presentation/calendar_screen.dart';
import '../../features/calendar_forecast/presentation/scheduled_detail_screen.dart';
import '../../features/couple_sync/presentation/couple_screen.dart';
import '../../features/couple_sync/presentation/invite_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/dashboard/presentation/main_shell.dart';
import '../../features/goals_pac/presentation/goal_detail_screen.dart';
import '../../features/goals_pac/presentation/goals_screen.dart';
import '../../features/goals_pac/presentation/net_worth_screen.dart';
import '../../features/goals_pac/presentation/what_if_screen.dart';
import '../../features/ocr_scanner/data/ocr_service.dart';
import '../../features/ocr_scanner/presentation/receipt_detail_screen.dart';
import '../../features/ocr_scanner/presentation/receipt_review_screen.dart';
import '../../features/ocr_scanner/presentation/receipts_archive_screen.dart';
import '../../features/ocr_scanner/presentation/scanner_screen.dart';
import '../../features/onboarding/presentation/cloud_connect_screen.dart';
import '../../features/onboarding/presentation/mode_choice_screen.dart';
import '../../features/onboarding/presentation/pairing_screen.dart';
import '../../features/onboarding/presentation/setup_wizard_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/settings/presentation/accounts_settings_screen.dart';
import '../../features/settings/presentation/cloud_settings_screen.dart';
import '../../features/settings/presentation/data_settings_screen.dart';
import '../../features/settings/presentation/incomes_settings_screen.dart';
import '../../features/settings/presentation/language_settings_screen.dart';
import '../../features/settings/presentation/profile_settings_screen.dart';
import '../../features/settings/presentation/recurring_settings_screen.dart';
import '../../features/settings/presentation/security_settings_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/split_settings_screen.dart';
import '../../features/settings/presentation/theme_settings_screen.dart';
import '../../features/statement_import/presentation/statement_import_screen.dart';
import '../../features/transactions/presentation/transaction_detail_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../domain/macroarea.dart';
import '../providers/core_providers.dart';

part 'app_router.g.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Transizione morbida tra schermate: dissolvenza + scorrimento verticale
/// leggero in ingresso; la pagina sottostante si attenua e arretra appena.
/// Curve "emphasized" di Material 3, fluide a 60/120 fps.
CustomTransitionPage<void> _page(
  GoRouterState state,
  Widget child, {
  bool modal = false,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    fullscreenDialog: modal,
    transitionDuration: Duration(milliseconds: modal ? 460 : 400),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuart,
        reverseCurve: Curves.easeInCubic,
      );
      final background = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
      );
      final offset = Offset(0, modal ? 0.08 : 0.035);
      return FadeTransition(
        opacity: Tween(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.7, curve: Curves.easeOut),
            reverseCurve: Curves.easeIn,
          ),
        ),
        child: SlideTransition(
          position: Tween(begin: offset, end: Offset.zero).animate(curved),
          child: FadeTransition(
            opacity: Tween(begin: 1.0, end: 0.9).animate(background),
            child: ScaleTransition(
              scale: Tween(begin: 1.0, end: 0.985).animate(background),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

GoRoute _route(
  String path,
  Widget Function(GoRouterState state) builder, {
  bool modal = false,
  List<RouteBase> routes = const [],
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: _rootKey,
    pageBuilder: (context, state) => _page(state, builder(state), modal: modal),
    routes: routes,
  );
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(
    sessionControllerProvider.select((s) => s.isReady),
    (_, _) => refresh.value++,
  );
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    refreshListenable: refresh,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      final inOnboarding = state.matchedLocation.startsWith('/onboarding');
      if (!session.isReady) return inOnboarding ? null : '/onboarding';
      if (inOnboarding) return '/home';
      return null;
    },
    routes: [
      // ----------------------------------------------------------- onboarding
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => _page(state, const WelcomeScreen()),
        routes: [
          GoRoute(
            path: 'mode',
            pageBuilder: (context, state) =>
                _page(state, const ModeChoiceScreen()),
          ),
          GoRoute(
            path: 'setup',
            pageBuilder: (context, state) => _page(
              state,
              SetupWizardScreen(cloudRole: state.uri.queryParameters['role']),
            ),
          ),
          GoRoute(
            path: 'cloud',
            pageBuilder: (context, state) =>
                _page(state, const CloudConnectScreen()),
          ),
          GoRoute(
            path: 'pair',
            pageBuilder: (context, state) =>
                _page(state, const PairingScreen()),
          ),
        ],
      ),

      // ------------------------------------------------------------ app shell
      StatefulShellRoute(
        builder: (context, state, shell) => MainShell(shell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            FadeThroughBranchContainer(
              currentIndex: shell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) {
                  final rawMonth = state.uri.queryParameters['month'];
                  DateTime? parsedMonth;
                  if (rawMonth != null) {
                    final parts = rawMonth.split('-');
                    if (parts.length == 2) {
                      final y = int.tryParse(parts[0]);
                      final m = int.tryParse(parts[1]);
                      if (y != null && m != null && m >= 1 && m <= 12) {
                        parsedMonth = DateTime(y, m);
                      }
                    }
                  }
                  return TransactionsScreen(
                    initialAccountId: state.uri.queryParameters['account'],
                    initialMacroarea: Macroarea.tryParse(
                      state.uri.queryParameters['macroarea'],
                    ),
                    initialMonth: parsedMonth,
                  );
                },
                routes: [
                  _route(
                    ':id',
                    (s) => TransactionDetailScreen(
                      transactionId: s.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (context, state) => const CalendarScreen(),
                routes: [
                  _route(
                    'scheduled/:id',
                    (s) => ScheduledDetailScreen(
                      scheduledId: s.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/goals',
                builder: (context, state) => const GoalsScreen(),
                routes: [
                  _route(
                    'simulator',
                    (s) => WhatIfScreen(goalId: s.uri.queryParameters['goal']),
                  ),
                  _route(
                    ':id',
                    (s) => GoalDetailScreen(goalId: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/couple',
                builder: (context, state) => const CoupleScreen(),
                routes: [_route('invite', (s) => const InviteScreen())],
              ),
            ],
          ),
        ],
      ),

      // ------------------------------------------------------- schermate piene
      _route('/analytics', (s) => const AnalyticsScreen()),
      _route(
        '/import',
        (s) => StatementImportScreen(
          initialAccountId: s.uri.queryParameters['account'],
        ),
      ),
      _route(
        '/accounts/:id',
        (s) => AccountDetailScreen(accountId: s.pathParameters['id']!),
      ),
      _route('/net-worth', (s) => const NetWorthScreen()),
      _route(
        '/scanner',
        (s) => const ScannerScreen(),
        modal: true,
        routes: [
          _route(
            'review',
            (s) => ReceiptReviewScreen(
              scan: s.extra is ScanResult ? s.extra! as ScanResult : null,
            ),
          ),
        ],
      ),
      _route(
        '/receipts',
        (s) => const ReceiptsArchiveScreen(),
        routes: [
          _route(
            ':id',
            (s) => ReceiptDetailScreen(receiptId: s.pathParameters['id']!),
          ),
        ],
      ),
      _route(
        '/settings',
        (s) => const SettingsScreen(),
        routes: [
          _route('profile', (s) => const ProfileSettingsScreen()),
          _route('accounts', (s) => const AccountsSettingsScreen()),
          _route('incomes', (s) => const IncomesSettingsScreen()),
          _route('recurring', (s) => const RecurringSettingsScreen()),
          _route('split', (s) => const SplitSettingsScreen()),
          _route('theme', (s) => const ThemeSettingsScreen()),
          _route('language', (s) => const LanguageSettingsScreen()),
          _route('security', (s) => const SecuritySettingsScreen()),
          _route('cloud', (s) => const CloudSettingsScreen()),
          _route('data', (s) => const DataSettingsScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}

/// Contenitore dei tab con transizione "fade through" e stato preservato.
class FadeThroughBranchContainer extends StatelessWidget {
  const FadeThroughBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (var i = 0; i < children.length; i++)
          _BranchView(
            key: ValueKey('branch-$i'),
            active: i == currentIndex,
            child: children[i],
          ),
      ],
    );
  }
}

class _BranchView extends StatelessWidget {
  const _BranchView({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !active,
        child: ExcludeSemantics(
          excluding: !active,
          // Le animazioni di ingresso/uscita stanno FUORI dal TickerMode: con
          // i ticker spenti la dissolvenza della scheda lasciata non partiva
          // e, se questa stava sopra nello Stack (es. Obiettivi → Calendario),
          // restava visibile al posto della nuova.
          child: AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            child: AnimatedSlide(
              offset: active ? Offset.zero : const Offset(0, 0.012),
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              child: AnimatedScale(
                scale: active ? 1 : 0.985,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: TickerMode(enabled: active, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
