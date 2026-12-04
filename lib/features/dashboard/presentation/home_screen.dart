import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/bouncy_tap.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/money_text.dart';
import '../../app_update/presentation/update_banner.dart';
import '../../portfolio/application/market_providers.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import 'widgets/home_overview.dart';
import 'widgets/home_sections.dart';
import 'widgets/liquidity_card.dart';
import 'widgets/safe_to_spend_card.dart';

/// Dashboard: budget libero, liquidità reale, promemoria, obiettivi e movimenti.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      floatingActionButton: _QuickAddFab(),
      body: FinanceDataBuilder(
        builder: (context, data) => _HomeBody(data: data),
      ),
    );
  }
}

class _QuickAddFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        Haptics.heavy();
        context.push('/scanner');
      },
      child: BouncyTap(
        pressedScale: 0.94,
        child: FloatingActionButton.extended(
          heroTag: 'fab-home',
          tooltip: context.l10n.homeFabTooltip,
          onPressed: () => showQuickAdd(context),
          icon: const Icon(AppIcons.add),
          label: Text(context.l10n.homeFab),
        ),
      ),
    );
  }
}

/// Pull-to-refresh: forza la sincronizzazione con Firebase, aggiorna le
/// quotazioni dei Conti Titoli e ricalcola "oggi" se è cambiato il giorno.
Future<void> refreshEverything(WidgetRef ref) async {
  final data = ref.read(financeDataOrNullProvider);
  if (data != null && !Dates.isSameDay(data.now, DateTime.now())) {
    ref.invalidate(financeDataProvider);
  }
  await Future.wait([
    ref.read(syncControllerProvider.notifier).syncNow(),
    ref.read(marketQuotesControllerProvider.notifier).refresh(force: true),
  ]);
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.data});

  final FinanceData data;

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.homeGoodMorning;
    if (hour < 18) return l10n.homeGoodAfternoon;
    return l10n.homeGoodEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Gerarchia per priorità d'azione: 1. azioni in sospeso, 2. budget e
    // liquidità, 3. conti e coppia, 4. ultimi movimenti.
    final sections = <Widget>[
      const UpdateBanner(),
      DemoBanner(data: data),
      const SyncBanner(),
      const PendingActions(),
      SafeToSpendCard(data: data),
      const SizedBox(height: 14),
      const LiquidityCard(),
      const SizedBox(height: 14),
      const QuickActionsRow(),
      const SizedBox(height: 22),
      AccountsOverview(data: data),
      const SizedBox(height: 14),
      MonthCloseCard(data: data),
      const SizedBox(height: 22),
      SectionHeader(
        l10n.navGoals,
        action: l10n.commonSeeAll,
        onAction: () => context.go('/goals'),
      ),
      GoalsPreview(data: data),
      const SizedBox(height: 22),
      SectionHeader(
        l10n.homeRecent,
        action: l10n.commonSeeAll,
        onAction: () => context.go('/transactions'),
      ),
      RecentTransactions(data: data),
      const SizedBox(height: 110),
    ];

    return RefreshIndicator(
      onRefresh: () => refreshEverything(ref),
      edgeOffset: 72,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            toolbarHeight: 72,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting(l10n)}, ${data.me.displayName}',
                  style: context.text.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(Dates.full(data.today), style: context.text.bodySmall),
              ],
            ),
            actions: [
              const PrivacyEyeButton(),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Tooltip(
                  message: l10n.settingsTooltip,
                  child: Semantics(
                    button: true,
                    label: l10n.settingsTooltip,
                    child: BouncyTap(
                      pressedScale: 0.9,
                      haptic: TapHaptic.selection,
                      onTap: () => context.push('/settings'),
                      child: PartnerAvatar(partner: data.me, size: 40),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverList.list(
              children: [
                for (final (i, w) in sections.indexed)
                  if (w is SizedBox)
                    w
                  else
                    w.entrance(i, baseDelayMs: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
