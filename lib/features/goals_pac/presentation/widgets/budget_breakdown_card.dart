import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/progress.dart';
import '../../domain/budget_engine.dart';

/// Il "conto alla rovescia" del reverse budgeting, voce per voce.
class BudgetBreakdownCard extends StatelessWidget {
  const BudgetBreakdownCard({super.key, required this.budget});

  final BudgetBreakdown budget;

  @override
  Widget build(BuildContext context) {
    final fin = context.fin;
    final income = budget.income <= 0 ? 1 : budget.income;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.budgetTitle(budget.title),
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.budgetSubtitle,
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 16),
          SegmentedBar(
            height: 14,
            segments: [
              (
                budget.fixedCosts.toDouble(),
                fin.negative.withValues(alpha: 0.75),
              ),
              (budget.autoInvestments.toDouble(), fin.info),
              (budget.goalsProvision.toDouble(), context.colors.primary),
              (budget.scheduledProvision.toDouble(), fin.warning),
              (
                budget.safeToSpendMonth.clamp(0, budget.income).toDouble(),
                fin.positive,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Line(
            label: context.l10n.budgetIncome,
            cents: budget.income,
            color: fin.positive,
            lines: budget.incomeLines,
          ),
          _Line(
            label: context.l10n.budgetFixed,
            cents: -budget.fixedCosts,
            color: fin.negative,
            ratio: budget.fixedCosts / income,
            lines: budget.fixedLines,
          ),
          if (budget.autoInvestments > 0)
            _Line(
              label: context.l10n.budgetAutoInvest,
              cents: -budget.autoInvestments,
              color: fin.info,
              ratio: budget.autoInvestments / income,
              lines: budget.investmentLines,
            ),
          _Line(
            label: context.l10n.budgetGoals,
            cents: -budget.goalsProvision,
            color: context.colors.primary,
            ratio: budget.goalsProvision / income,
            lines: budget.goalLines,
          ),
          _Line(
            label: context.l10n.budgetScheduled,
            cents: -budget.scheduledProvision,
            color: fin.warning,
            ratio: budget.scheduledProvision / income,
            lines: budget.scheduledLines,
          ),
          const Divider(height: 22),
          InfoRow(
            label: context.l10n.budgetFree,
            emphasize: true,
            value: MoneyText(
              budget.safeToSpendMonth,
              style: context.text.titleMedium?.copyWith(
                color: budget.safeToSpendMonth < 0
                    ? fin.negative
                    : fin.positive,
              ),
            ),
          ),
          InfoRow(
            label: context.l10n.budgetSpent,
            value: MoneyText(budget.spentVariable),
          ),
          InfoRow(
            label: context.l10n.budgetExpected,
            value: MoneyText(budget.expectedVariable),
          ),
          const SizedBox(height: 10),
          MutedBox(
            color: context.colors.primaryContainer,
            child: Row(
              children: [
                AppIcon(
                  AppIcons.duoInvestment,
                  color: context.colors.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.budgetPacTitle,
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        context.l10n.budgetPacHint(
                          Money.percent(budget.bufferRatio),
                          context.moneyRounded(budget.bufferAmount),
                        ),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onPrimaryContainer.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                MoneyText(
                  budget.pacCapacity,
                  decimals: false,
                  style: context.text.titleLarge?.copyWith(
                    color: context.colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          if (budget.partial) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.budgetPrivateExcluded,
              style: context.text.labelSmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.cents,
    required this.color,
    required this.lines,
    this.ratio,
  });

  final String label;
  final int cents;
  final Color color;
  final double? ratio;
  final List<BudgetLine> lines;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(left: 22, bottom: 6),
        dense: true,
        leading: LegendDot(color: color, size: 12),
        title: Text(label, style: context.text.bodyMedium),
        subtitle: ratio == null
            ? null
            : Text(
                context.l10n.budgetOfIncome(Money.percent(ratio!.clamp(0.0, 9.99))),
                style: context.text.labelSmall,
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoneyText(cents, style: context.text.titleSmall),
            const SizedBox(width: 4),
            Icon(
              AppIcons.expand,
              size: 16,
              color: context.fin.textSecondary,
            ),
          ],
        ),
        children: [
          if (lines.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.l10n.budgetNoItems,
                style: context.text.bodySmall,
              ),
            )
          else
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.label,
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurface,
                            ),
                          ),
                          if (l.detail != null)
                            Text(l.detail!, style: context.text.labelSmall),
                        ],
                      ),
                    ),
                    Text(
                      context.money(l.amountCents),
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
