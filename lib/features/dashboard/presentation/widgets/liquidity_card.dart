import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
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
                child: Text('Liquidità reale', style: context.text.titleMedium),
              ),
              _HorizonChip(days: horizon),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Saldo attuale − spese programmate imminenti',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 14),
          if (indicators.isEmpty)
            Text(
              'Aggiungi un conto per vedere la previsione.',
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
      tooltip: 'Orizzonte di previsione',
      initialValue: days,
      onSelected: (d) =>
          ref.read(settingsControllerProvider.notifier).setLiquidityHorizon(d),
      itemBuilder: (_) => [
        for (final d in const [7, 14, 30, 60, 90])
          PopupMenuItem(value: d, child: Text('Prossimi $d giorni')),
      ],
      child: StatusPill(
        '$days giorni',
        color: context.colors.primary,
        icon: AppIcons.clock,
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
    final levelLabel = switch (indicator.level) {
      LiquidityLevel.ok => 'Tranquillo',
      LiquidityLevel.warning => 'Attenzione',
      LiquidityLevel.danger => 'Allerta',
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
                          ? '${Money.formatRounded(indicator.balance)} − ${Money.formatRounded(indicator.upcoming)} programmate'
                          : 'Nessun conto liquido visibile',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MoneyText(
                    indicator.available,
                    decimals: false,
                    countUp: true,
                    style: context.text.titleMedium?.copyWith(
                      color: indicator.available < 0 ? fin.negative : null,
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
                'Include solo i conti visibili.',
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
              title: 'Spese imminenti · ${indicator.label}',
              subtitle:
                  'Prossimi ${indicator.horizonDays} giorni · entrate previste ${Money.formatRounded(indicator.inflows)}',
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
                            ? '${Money.formatRounded(e.optimisticCents)}–${Money.formatRounded(e.amountCents)}'
                            : Money.format(e.amountCents),
                        style: context.text.titleSmall,
                      ),
                    ),
                  const Divider(),
                  InfoRow(
                    label: 'Totale prudenziale',
                    emphasize: true,
                    value: Text(Money.format(indicator.upcoming)),
                  ),
                  InfoRow(
                    label: 'Saldo attuale',
                    value: Text(Money.format(indicator.balance)),
                  ),
                  InfoRow(
                    label: 'Liquidità reale',
                    emphasize: true,
                    value: Text(Money.format(indicator.available)),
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
