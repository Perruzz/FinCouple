import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/finance_badges.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../analytics/application/analytics_providers.dart';
import '../../analytics/domain/analytics_engine.dart';
import '../../dashboard/presentation/home_screen.dart';

/// Patrimonio netto = liquidità + salvadanai + PAC/investimenti − debiti.
class NetWorthScreen extends ConsumerStatefulWidget {
  const NetWorthScreen({super.key});

  @override
  ConsumerState<NetWorthScreen> createState() => _NetWorthScreenState();
}

class _NetWorthScreenState extends ConsumerState<NetWorthScreen> {
  BudgetScope _scope = BudgetScope.couple;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.netWorthTitle),
        actions: const [PrivacyEyeButton()],
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final history = ref.watch(netWorthHistoryProvider(_scope));
          if (history.isEmpty) return const LoadingView();
          final current = history.last;
          final previous = history.length > 1
              ? history[history.length - 2]
              : null;
          final delta = previous == null
              ? 0
              : current.netWorth - previous.netWorth;
          final yearDelta = current.netWorth - history.first.netWorth;

          return RefreshIndicator(
            onRefresh: () => refreshEverything(ref),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                ScopeSwitcher(
                  data: data,
                  value: _scope,
                  onChanged: (s) => setState(() => _scope = s),
                ),
                const SizedBox(height: 14),
                HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.netWorthOf(data.scopeLabel(_scope)),
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: MoneyText(
                          current.netWorth,
                          countUp: true,
                          style: context.text.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          StatusPill(
                            context.l10n.netWorthVsLastMonth(
                              context.moneyRounded(delta.abs()),
                            ),
                            icon: delta >= 0
                                ? AppIcons.trendUp
                                : AppIcons.trendDown,
                            color: delta >= 0
                                ? context.fin.positive
                                : context.fin.negative,
                          ),
                          StatusPill(
                            context.l10n.netWorthIn12Months(
                              context.moneyRounded(yearDelta.abs()),
                            ),
                            icon: yearDelta >= 0
                                ? AppIcons.trendUp
                                : AppIcons.trendDown,
                            color: yearDelta >= 0
                                ? context.fin.positive
                                : context.fin.negative,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      EuroLineChart(
                        points: [
                          for (final p in history)
                            SeriesPoint(p.date, p.netWorth),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _Breakdown(point: current),
                const SizedBox(height: 16),
                _AccountsList(data: data, scope: _scope),
                if (data.isPartialFor(data.partnerForScope(_scope)?.id) &&
                    _scope != BudgetScope.me) ...[
                  const SizedBox(height: 10),
                  Text(
                    context.l10n.netWorthPartialNote,
                    style: context.text.labelSmall,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.point});

  final NetWorthPoint point;

  @override
  Widget build(BuildContext context) {
    final fin = context.fin;
    final items = [
      (
        context.l10n.netWorthLiquidity,
        point.liquidity,
        AppIcons.duoWallet,
        fin.info,
      ),
      (
        context.l10n.netWorthGoals,
        point.goals,
        AppIcons.duoSavings,
        context.colors.primary,
      ),
      (
        context.l10n.netWorthInvestments,
        point.investments,
        AppIcons.duoInvestment,
        fin.positive,
      ),
      (
        context.l10n.netWorthDebts,
        -point.debts,
        AppIcons.duoLoan,
        fin.negative,
      ),
    ];
    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        for (final (i, item) in items.indexed)
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(icon: item.$3, tint: item.$4, size: 36),
                const Spacer(),
                Text(
                  item.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMedium?.copyWith(
                    color: fin.textSecondary,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MoneyText(
                    item.$2,
                    decimals: false,
                    style: context.text.titleMedium,
                  ),
                ),
              ],
            ),
          ).entrance(i),
      ],
    );
  }
}

class _AccountsList extends StatelessWidget {
  const _AccountsList({required this.data, required this.scope});

  final FinanceData data;
  final BudgetScope scope;

  @override
  Widget build(BuildContext context) {
    final partner = data.partnerForScope(scope);
    final accounts = partner == null
        ? data.activeAccounts
        : data.accountsOf(partner.id);
    if (accounts.isEmpty) {
      return AppCard(
        child: EmptyState(
          icon: AppIcons.duoBank,
          title: context.l10n.txNoAccounts,
          compact: true,
        ),
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (final a in accounts)
            ListTile(
              onTap: () => context.push('/accounts/${a.id}'),
              leading: IconBadge(
                icon: a.type.icon,
                tint: accountColor(context, a, data),
                size: 38,
              ),
              title: Text(a.name),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      a.isJoint
                          ? a.type.label
                          : '${data.nameOf(a.ownerId)} · ${a.type.label}',
                      style: context.text.bodySmall,
                    ),
                    PrivacyBadge(account: a, data: data, compact: true),
                  ],
                ),
              ),
              trailing: MoneyText(
                data.balanceOf(a.id),
                style: context.text.titleSmall,
              ),
            ),
        ],
      ),
    );
  }
}
