import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/portfolio.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/pastel_palette.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/finance_badges.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../application/market_providers.dart';
import 'holding_sheets.dart';

/// Portafoglio di un Conto Titoli: controvalore, variazione di oggi,
/// plus/minus latente, allocazione per classe/valuta, posizioni e liquidità.
class PortfolioSection extends ConsumerStatefulWidget {
  const PortfolioSection({
    super.key,
    required this.account,
    required this.data,
    required this.editable,
  });

  final Account account;
  final FinanceData data;
  final bool editable;

  @override
  ConsumerState<PortfolioSection> createState() => _PortfolioSectionState();
}

class _PortfolioSectionState extends ConsumerState<PortfolioSection> {
  bool _showTotalPnl = false;

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final data = widget.data;
    final editable = widget.editable;
    final l10n = context.l10n;
    final summary = data.portfolioOf(account.id);
    final refresh = ref.watch(marketQuotesControllerProvider);
    final cash = data.cashBalanceOf(account.id);
    final slices = summary.allocation(cashCents: cash);
    final currencies = summary.currencyExposure;

    final status = refresh.refreshing
        ? l10n.portfolioRefreshing
        : switch (refresh.issue) {
            MarketRefreshIssue.rateLimited => l10n.portfolioRateLimited,
            MarketRefreshIssue.offline => l10n.portfolioStale,
            MarketRefreshIssue.none =>
              summary.lastUpdate == null
                  ? null
                  : l10n.portfolioUpdatedAt(
                      Dates.relativeWithTime(summary.lastUpdate!),
                    ),
          };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.portfolioTitle,
          trailing: summary.isEmpty
              ? null
              : MarketStatusBadge(state: summary.marketState, dense: true),
        ),
        if (!summary.isEmpty) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Metric(
                        label: l10n.portfolioHoldingsValue,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: MoneyText(
                            summary.valueCents,
                            style: context.text.titleLarge,
                          ),
                        ),
                      ),
                    ),
                    if (summary.hasLivePrices) ...[
                      const SizedBox(width: 8),
                      _Metric(
                        label: l10n.portfolioToday,
                        alignEnd: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            MoneyText(
                              summary.dayChangeCents,
                              showSign: true,
                              colored: true,
                              style: context.text.titleSmall,
                            ),
                            if (summary.dayChangeRatio != null)
                              ChangeChip(ratio: summary.dayChangeRatio!),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (summary.hasCost) ...[
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: l10n.portfolioCostBasis,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: MoneyText(
                              summary.costCents,
                              style: context.text.titleSmall,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _Metric(
                        label: l10n.portfolioGain,
                        alignEnd: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            MoneyText(
                              summary.gainCents,
                              showSign: true,
                              colored: true,
                              style: context.text.titleSmall,
                            ),
                            if (summary.gainRatio != null)
                              ChangeChip(ratio: summary.gainRatio!),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                if (status != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      AppIcon(
                        refresh.refreshing
                            ? AppIcons.sync
                            : (refresh.issue == MarketRefreshIssue.none
                                  ? AppIcons.marketPulse
                                  : AppIcons.wifiOff),
                        size: 14,
                        color: context.fin.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(status, style: context.text.labelSmall),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (slices.length > 1 || currencies.length > 1) ...[
            const SizedBox(height: 12),
            _AllocationCard(slices: slices, currencies: currencies),
          ],
          const SizedBox(height: 12),
          if (summary.hasCost && summary.hasLivePrices) ...[
            Align(
              alignment: Alignment.centerRight,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.portfolioMetricToday),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.portfolioMetricTotal),
                  ),
                ],
                selected: {_showTotalPnl},
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                ),
                onSelectionChanged: (s) {
                  Haptics.selection();
                  setState(() => _showTotalPnl = s.first);
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              children: [
                for (final (i, p) in summary.positions.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 64,
                      color: context.colors.outline.withValues(alpha: 0.4),
                    ),
                  HoldingTile(
                    valuation: p,
                    weight: summary.positions.length > 1
                        ? summary.weightOf(p)
                        : null,
                    showTotalPnl: _showTotalPnl,
                    onTap: () => showHoldingDetail(
                      context,
                      holdingId: p.holding.id,
                      editable: editable,
                    ),
                  ).entrance(i, baseDelayMs: 40),
                ],
              ],
            ),
          ),
        ] else
          AppCard(
            child: EmptyState(
              icon: AppIcons.duoInvestment,
              title: l10n.portfolioEmptyTitle,
              message: l10n.portfolioEmptyMessage,
              actionLabel: editable ? l10n.portfolioAdd : null,
              onAction: editable
                  ? () => showHoldingForm(context, account: account)
                  : null,
              compact: true,
            ),
          ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              const IconBadge(icon: AppIcons.duoWallet, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.portfolioCash,
                      style: context.text.labelMedium?.copyWith(
                        color: context.fin.textSecondary,
                      ),
                    ),
                    MoneyText(cash, style: context.text.titleSmall),
                  ],
                ),
              ),
              if (editable)
                IconButton.filledTonal(
                  tooltip: l10n.portfolioCashAdjust,
                  onPressed: () =>
                      showCashAdjustSheet(context, account: account),
                  icon: const Icon(AppIcons.editLine, size: 20),
                ),
            ],
          ),
        ),
        if (editable && !summary.isEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => showHoldingForm(context, account: account),
            child: FittedIconLabel(icon: AppIcons.add, label: l10n.portfolioAdd),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          l10n.portfolioLiveData,
          textAlign: TextAlign.center,
          style: context.text.labelSmall?.copyWith(
            color: context.fin.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.child,
    this.alignEnd = false,
  });

  final String label;
  final Widget child;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.labelMedium?.copyWith(
            color: context.fin.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        child,
      ],
    );
  }
}

class _AllocationCard extends StatelessWidget {
  const _AllocationCard({required this.slices, required this.currencies});

  final List<AssetAllocationSlice> slices;
  final List<CurrencyExposure> currencies;

  static Color _colorFor(InstrumentType? type, BuildContext context) =>
      switch (type) {
        InstrumentType.etf => accentSwatch(0),
        InstrumentType.stock => accentSwatch(3),
        InstrumentType.bond => accentSwatch(5),
        InstrumentType.crypto => accentSwatch(1),
        InstrumentType.fund => accentSwatch(2),
        InstrumentType.other => accentSwatch(4),
        null => context.colors.outline,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (slices.length > 1) ...[
            Text(l10n.portfolioAllocationTitle, style: context.text.titleSmall),
            const SizedBox(height: 10),
            SegmentedBar(
              height: 10,
              segments: [
                for (final s in slices)
                  (s.valueCents.toDouble(), _colorFor(s.type, context)),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final s in slices)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LegendDot(color: _colorFor(s.type, context)),
                      const SizedBox(width: 5),
                      Text(
                        '${s.isCash ? l10n.portfolioCashSlice : s.type!.label} ${Money.percent(s.share)}',
                        style: context.text.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          if (currencies.length > 1) ...[
            if (slices.length > 1) const Divider(height: 20),
            Text(
              l10n.portfolioCurrencyExposure,
              style: context.text.labelMedium?.copyWith(
                color: context.fin.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in currencies)
                  StatusPill(
                    '${c.currency} ${Money.percent(c.share)}',
                    color: c.currency == 'EUR'
                        ? context.colors.primary
                        : context.fin.info,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Riga di una posizione: nome, ticker, quote, peso, prezzo e controvalore.
class HoldingTile extends StatelessWidget {
  const HoldingTile({
    super.key,
    required this.valuation,
    this.weight,
    this.showTotalPnl = false,
    this.onTap,
  });

  final HoldingValuation valuation;
  final double? weight;
  final bool showTotalPnl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final h = valuation.holding;
    final price = holdingPriceLabel(context, valuation);
    final qtyText = context.amountsHidden
        ? Money.maskedShort
        : Money.quantity(h.quantity);
    final details = [
      if (h.hasTicker) h.symbol,
      l10n.portfolioQuantityValue(qtyText),
      ?price,
      if (weight != null) Money.percent(weight!),
    ].join(' · ');
    return InkWell(
      onTap: onTap == null
          ? null
          : () {
              Haptics.light();
              onTap!();
            },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Row(
          children: [
            IconBadge(icon: h.type.icon, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h.name,
                    style: context.text.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details,
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyText(
                  valuation.valueCents,
                  animate: false,
                  style: context.text.titleSmall,
                ),
                if (showTotalPnl && valuation.gainCents != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MoneyText(
                        valuation.gainCents!,
                        showSign: true,
                        colored: true,
                        decimals: false,
                        animate: false,
                        style: context.text.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (valuation.gainRatio != null) ...[
                        const SizedBox(width: 4),
                        ChangeChip(
                          ratio: valuation.gainRatio!,
                          style: context.text.labelSmall,
                        ),
                      ],
                    ],
                  )
                else if (valuation.dayChangePercent != null)
                  ChangeChip(ratio: valuation.dayChangePercent! / 100)
                else
                  Text(
                    priceSourceLabel(context, valuation),
                    style: context.text.labelSmall?.copyWith(
                      color: context.fin.textSecondary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Prezzo per quota nella valuta di quotazione (es. "$346,85").
String? holdingPriceLabel(BuildContext context, HoldingValuation v) {
  final h = v.holding;
  if (context.amountsHidden &&
      (v.nativePrice != null || v.unitPriceEur != null)) {
    return Money.maskedShort;
  }
  if (v.isLive && v.nativePrice != null) {
    if (h.type == InstrumentType.bond) {
      return '${Money.decimal(v.nativePrice!, decimals: 2)}%';
    }
    return Money.unitPrice(v.nativePrice!, v.quote?.currency ?? h.currency);
  }
  final eur = v.unitPriceEur;
  if (eur == null) return null;
  return h.type == InstrumentType.bond
      ? '${Money.decimal(eur, decimals: 2)}%'
      : Money.unitPrice(eur, 'EUR');
}

/// Origine del prezzo quando non c'è una quotazione live.
String priceSourceLabel(BuildContext context, HoldingValuation v) {
  final l10n = context.l10n;
  if (v.fxMissing) return l10n.portfolioFxMissing;
  return switch (v.source) {
    PriceSource.live => '',
    PriceSource.manual => l10n.portfolioSourceManual,
    PriceSource.cost => l10n.portfolioSourceCost,
    PriceSource.none => l10n.portfolioSourceNone,
  };
}
