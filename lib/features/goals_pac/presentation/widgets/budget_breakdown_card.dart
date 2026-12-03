import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common.dart';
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
            'Reverse budgeting · ${budget.title}',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Prima gli obiettivi, poi quello che resta da spendere.',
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
            label: 'Entrate mensili',
            cents: budget.income,
            color: fin.positive,
            sign: '',
            lines: budget.incomeLines,
          ),
          _Line(
            label: 'Spese fisse e ricorrenti',
            cents: -budget.fixedCosts,
            color: fin.negative,
            ratio: budget.fixedCosts / income,
            lines: budget.fixedLines,
          ),
          if (budget.autoInvestments > 0)
            _Line(
              label: 'Investimenti automatici',
              cents: -budget.autoInvestments,
              color: fin.info,
              ratio: budget.autoInvestments / income,
              lines: budget.investmentLines,
            ),
          _Line(
            label: 'Accantonamento obiettivi',
            cents: -budget.goalsProvision,
            color: context.colors.primary,
            ratio: budget.goalsProvision / income,
            lines: budget.goalLines,
          ),
          _Line(
            label: 'Spese programmate',
            cents: -budget.scheduledProvision,
            color: fin.warning,
            ratio: budget.scheduledProvision / income,
            lines: budget.scheduledLines,
          ),
          const Divider(height: 22),
          InfoRow(
            label: 'Budget libero spendibile',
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
            label: 'Già speso (variabili) questo mese',
            value: MoneyText(budget.spentVariable),
          ),
          InfoRow(
            label: 'Spesa variabile attesa',
            value: MoneyText(budget.expectedVariable),
          ),
          const SizedBox(height: 10),
          MutedBox(
            color: context.colors.primaryContainer,
            child: Row(
              children: [
                Icon(
                  AppIcons.duoInvestment,
                  color: context.colors.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Surplus investibile (Capacità PAC)',
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        'Al netto della spesa attesa e di un cuscinetto del ${Money.percent(budget.bufferRatio)} (${Money.formatRounded(budget.bufferAmount)})',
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
              'I conti privati del partner non sono inclusi.',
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
    this.sign = '−',
  });

  final String label;
  final int cents;
  final Color color;
  final double? ratio;
  final String sign;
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
                '${Money.percent(ratio!.clamp(0.0, 9.99))} delle entrate',
                style: context.text.labelSmall,
              ),
        trailing: MoneyText(cents, style: context.text.titleSmall),
        children: [
          if (lines.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Nessuna voce', style: context.text.bodySmall),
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
                      Money.format(l.amountCents),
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
