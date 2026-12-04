import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../calendar_forecast/application/forecast_providers.dart';
import '../../../calendar_forecast/domain/forecast_engine.dart';

/// Indicatore "Liquidità reale disponibile":
/// saldo attuale − spese programmate imminenti, per me, il partner e il
/// conto cointestato, con barra di allerta cromatica.
class LiquidityCard extends ConsumerWidget {
  const LiquidityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final indicators = ref.watch(liquidityIndicatorsProvider);
    final horizon = ref.watch(
      settingsControllerProvider.select((s) => s.liquidityHorizonDays),
    );
    return AppCard(
      onTap: () => context.go('/calendar'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.liquidityTitle,
                  style: context.text.titleMedium,
                ),
              ),
              _HorizonChip(days: horizon),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            context.l10n.liquiditySubtitle,
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 14),
          if (indicators.isEmpty)
            Text(
              context.l10n.liquidityEmpty,
              style: context.text.bodySmall,
            )
          else
            for (final (i, indicator) in indicators.indexed) ...[
              if (i > 0) const Divider(height: 22),
              _IndicatorRow(indicator: indicator),
            ],
        ],
      ),
    );
  }
}

class _HorizonChip extends ConsumerWidget {
  const _HorizonChip({required this.days});

  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<int>(
      tooltip: context.l10n.liquidityHorizon,
      initialValue: days,
      onSelected: (d) {
        Haptics.selection();
        ref.read(settingsControllerProvider.notifier).setLiquidityHorizon(d);
      },
      itemBuilder: (_) => [
        for (final d in const [7, 14, 30, 60, 90])
          PopupMenuItem(
            value: d,
            child: Text(context.l10n.liquidityNextDays(d)),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Center(
          child: StatusPill(
            context.l10n.liquidityDays(days),
            color: context.colors.primary,
            icon: AppIcons.clock,
          ),
        ),
      ),
    );
  }
}

class _IndicatorRow extends StatelessWidget {
  const _IndicatorRow({required this.indicator});

  final LiquidityIndicator indicator;

  @override
  Widget build(BuildContext context) {
    final fin = context.fin;
    final color = switch (indicator.level) {
      LiquidityLevel.ok => fin.positive,
      LiquidityLevel.warning => fin.warning,
      LiquidityLevel.danger => fin.negative,
    };
    final l10n = context.l10n;
    final levelLabel = switch (indicator.level) {
      LiquidityLevel.ok => l10n.liquidityOk,
      LiquidityLevel.warning => l10n.liquidityWarning,
      LiquidityLevel.danger => l10n.liquidityDanger,
    };
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: indicator.items.isEmpty
          ? null
          : () => _showDetails(context, indicator),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PartnerAvatar(partner: indicator.partner, size: 32, ring: false),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(indicator.label, style: context.text.titleSmall),
                    Text(
                      indicator.hasAccounts
                          ? l10n.liquidityFormula(
                              context.moneyRounded(indicator.balance),
                              context.moneyRounded(indicator.upcoming),
                            )
                          : l10n.liquidityNoAccounts,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MoneyText(
                    indicator.available,
                    decimals: false,
                    countUp: true,
                    style: context.text.titleMedium?.copyWith(
                      color:
                          !context.amountsHidden && indicator.available < 0
                          ? fin.negative
                          : null,
                    ),
                  ),
                  StatusPill(levelLabel, color: color),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedProgressBar(
            value: indicator.pressure.clamp(0.0, 1.0),
            color: color,
            height: 8,
          ),
          if (indicator.partial)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.liquidityPartial,
                style: context.text.labelSmall?.copyWith(
                  color: fin.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showDetails(BuildContext context, LiquidityIndicator indicator) {
    showAppSheet<void>(
      context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(
              title: context.l10n.liquidityUpcomingTitle(indicator.label),
              subtitle: context.l10n.liquidityUpcomingSubtitle(
                indicator.horizonDays,
                context.moneyRounded(indicator.inflows),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  for (final e in indicator.items)
                    ListTile(
                      leading: MacroareaIcon(
                        macroarea: e.category,
                        size: 38,
                        icon: e.isUncertain ? AppIcons.help : null,
                      ),
                      title: Text(e.title),
                      subtitle: Text(Dates.relative(e.date)),
                      trailing: Text(
                        e.isUncertain
                            ? (context.amountsHidden
                                  ? Money.maskedShort
                                  : '${context.moneyRounded(e.optimisticCents)}–${context.moneyRounded(e.amountCents)}')
                            : context.money(e.amountCents),
                        style: context.text.titleSmall,
                      ),
                    ),
                  const Divider(),
                  InfoRow(
                    label: context.l10n.liquidityPrudentTotal,
                    emphasize: true,
                    value: Text(context.money(indicator.upcoming)),
                  ),
                  InfoRow(
                    label: context.l10n.accountsCurrentBalance,
                    value: Text(context.money(indicator.balance)),
                  ),
                  InfoRow(
                    label: context.l10n.liquidityTitle,
                    emphasize: true,
                    value: Text(context.money(indicator.available)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
