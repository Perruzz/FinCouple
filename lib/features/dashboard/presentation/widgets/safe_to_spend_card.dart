import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/finance_data.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/progress.dart';
import '../../../goals_pac/application/budget_providers.dart';

/// Card principale: quanto posso spendere oggi senza intaccare gli obiettivi
/// e quanto posso investire nel PAC in sicurezza.
class SafeToSpendCard extends ConsumerWidget {
  const SafeToSpendCard({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(selectedBudgetScopeProvider);
    final effectiveScope = scope == BudgetScope.partner && data.other == null
        ? BudgetScope.me
        : scope;
    final budget = ref.watch(budgetProvider(effectiveScope));
    final fin = context.fin;
    final l10n = context.l10n;

    return HeroCard(
      onTap: () => context.go('/goals'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(
                AppIcons.duoWallet,
                size: 18,
                color: context.colors.onSurface.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.homeFreeBudget,
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ScopeSwitcher(
              data: data,
              value: effectiveScope,
              dense: true,
              onChanged: (s) =>
                  ref.read(selectedBudgetScopeProvider.notifier).select(s),
            ),
          ),
          const SizedBox(height: 14),
          if (budget == null)
            const SizedBox(height: 120, child: LoadingView())
          else ...[
            Text(l10n.homeCanSpendToday, style: context.text.bodyMedium),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: MoneyText(
                budget.safeToSpendToday,
                countUp: true,
                style: context.text.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              budget.isOverBudget
                  ? l10n.homeOverBudget(
                      context.moneyRounded(-budget.remainingMonth),
                    )
                  : l10n.homeRemaining(
                      budget.daysLeft,
                      context.moneyRounded(budget.remainingMonth),
                      context.moneyRounded(budget.safeToSpendMonth),
                    ),
              style: context.text.bodySmall?.copyWith(
                color: budget.isOverBudget
                    ? fin.negative
                    : context.colors.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedProgressBar(
              value: budget.spentRatio,
              height: 10,
              color: budget.spentRatio > 0.9
                  ? fin.negative
                  : (budget.spentRatio > 0.7
                        ? fin.warning
                        : context.colors.primary),
              backgroundColor: context.colors.surface.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    icon: AppIcons.duoInvestment,
                    label: l10n.homePacSurplus,
                    suffix: l10n.commonPerMonthSuffix,
                    child: MoneyText(
                      budget.pacCapacity,
                      decimals: false,
                      style: context.text.titleMedium,
                      countUp: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Metric(
                    icon: AppIcons.duoSavings,
                    label: l10n.navGoals,
                    suffix: l10n.commonPerMonthSuffix,
                    child: MoneyText(
                      budget.goalsProvision,
                      decimals: false,
                      style: context.text.titleMedium,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Metric(
                    icon: AppIcons.duoReceipt,
                    label: l10n.homeFixedCosts,
                    suffix: l10n.commonPerMonthSuffix,
                    child: MoneyText(
                      budget.fixedCosts,
                      decimals: false,
                      style: context.text.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
            if (budget.partial) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    AppIcons.lock,
                    size: 14,
                    color: context.colors.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.homePartialData,
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.label,
    required this.child,
    this.suffix,
  });

  final IconData icon;
  final String label;
  final Widget child;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppIcon(
              icon,
              size: 14,
              color: context.colors.onSurface.withValues(alpha: 0.72),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurface.withValues(alpha: 0.72),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: child,
              ),
            ),
            if (suffix != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 2, left: 2),
                child: Text(suffix!, style: context.text.labelSmall),
              ),
          ],
        ),
      ],
    );
  }
}
