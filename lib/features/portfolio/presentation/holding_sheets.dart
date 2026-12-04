import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/portfolio.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/finance_badges.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../application/market_providers.dart';
import '../application/portfolio_service.dart';
import '../data/market_price_service.dart';
import 'portfolio_section.dart';

// ============================================================== dettaglio
Future<void> showHoldingDetail(
  BuildContext context, {
  required String holdingId,
  required bool editable,
}) => showAppSheet<void>(
  context,
  expand: true,
  builder: (_) => _HoldingDetail(holdingId: holdingId, editable: editable),
);

class _HoldingDetail extends ConsumerWidget {
  const _HoldingDetail({required this.holdingId, required this.editable});

  final String holdingId;
  final bool editable;

  Future<void> _delete(BuildContext context, WidgetRef ref, Holding h) async {
    final l10n = context.l10n;
    final ok = await confirmAction(
      context,
      title: l10n.holdingDeleteConfirm(h.shortLabel),
      message: l10n.holdingDeleteMessage,
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final service = ref.read(portfolioServiceProvider);
    await service.deleteHolding(h);
    await Haptics.medium();
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.holdingDeleted),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () => service.restoreHolding(h),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(financeDataOrNullProvider);
    final holding = data?.holdings.where((h) => h.id == holdingId).firstOrNull;
    if (data == null || holding == null) {
      return const SizedBox(height: 200, child: LoadingView());
    }
    final l10n = context.l10n;
    final v = data.valuationOf(holding);
    final quote = v.quote;
    final price = holdingPriceLabel(context, v);
    final trades = data.tradesOf(holding.id);
    final isForeign = v.isLive && (quote?.currency ?? 'EUR') != 'EUR';

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: holding.name,
            subtitle: [
              if (holding.hasTicker) holding.symbol,
              ?(quote?.exchange ?? holding.exchange),
              holding.type.label,
            ].join(' · '),
            trailing: editable
                ? PopupMenuButton<String>(
                    tooltip: l10n.holdingMoreActions,
                    icon: const Icon(AppIcons.filters),
                    onOpened: Haptics.selection,
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.of(context).pop();
                        showHoldingForm(
                          context,
                          account: data.accountById[holding.accountId]!,
                          holding: holding,
                        );
                      } else {
                        _delete(context, ref, holding);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(l10n.commonEdit),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.commonDelete),
                      ),
                    ],
                  )
                : null,
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(icon: holding.type.icon, size: 40),
                          const Spacer(),
                          MarketStatusBadge(state: v.marketState, dense: true),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.holdingLastPrice,
                        style: context.text.labelMedium?.copyWith(
                          color: context.fin.textSecondary,
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              price ?? '—',
                              style: context.text.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (v.dayChangePercent != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: ChangeChip(
                                ratio: v.dayChangePercent! / 100,
                              ),
                            ),
                        ],
                      ),
                      if (isForeign && v.unitPriceEur != null)
                        Text(
                          l10n.portfolioPriceInEur(
                            context.unitPrice(v.unitPriceEur!, 'EUR'),
                          ),
                          style: context.text.bodySmall,
                        ),
                      if (!v.isLive)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            priceSourceLabel(context, v),
                            style: context.text.bodySmall,
                          ),
                        ),
                      if (quote != null && v.isLive)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            l10n.portfolioUpdatedAt(
                              Dates.relativeWithTime(
                                quote.quoteTime ?? quote.fetchedAt,
                              ),
                            ),
                            style: context.text.labelSmall,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionHeader(l10n.holdingPosition),
                AppCard(
                  child: Column(
                    children: [
                      InfoRow(
                        label: l10n.portfolioQuantity,
                        value: Text(
                          context.amountsHidden
                              ? Money.maskedShort
                              : Money.quantity(holding.quantity),
                        ),
                      ),
                      if (holding.avgCost != null)
                        InfoRow(
                          label: l10n.portfolioAvgCost,
                          value: Text(
                            holding.type == InstrumentType.bond
                                ? (context.amountsHidden
                                      ? Money.maskedShort
                                      : '${Money.decimal(holding.avgCost!, decimals: 2)}%')
                                : context.unitPrice(holding.avgCost!, 'EUR'),
                          ),
                        ),
                      if (v.costCents != null)
                        InfoRow(
                          label: l10n.portfolioCostBasis,
                          value: MoneyText(v.costCents!),
                        ),
                      InfoRow(
                        label: l10n.portfolioMarketValue,
                        emphasize: true,
                        value: MoneyText(v.valueCents),
                      ),
                      if (v.gainCents != null)
                        InfoRow(
                          label: l10n.portfolioGain,
                          value: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MoneyText(
                                  v.gainCents!,
                                  showSign: true,
                                  colored: true,
                                ),
                                if (v.gainRatio != null) ...[
                                  const SizedBox(width: 6),
                                  ChangeChip(ratio: v.gainRatio!),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (editable) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => showTradeSheet(
                            context,
                            holding: holding,
                            sell: false,
                          ),
                          child: FittedIconLabel(
                            icon: AppIcons.buy,
                            label: l10n.holdingBuy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: holding.quantity <= PortfolioMath.epsilon
                              ? null
                              : () => showTradeSheet(
                                  context,
                                  holding: holding,
                                  sell: true,
                                ),
                          child: FittedIconLabel(
                            icon: AppIcons.sell,
                            label: l10n.holdingSell,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                SectionHeader(l10n.holdingTrades),
                AppCard(
                  padding: const EdgeInsets.all(8),
                  child: trades.isEmpty
                      ? EmptyState(
                          icon: AppIcons.duoReceipt,
                          title: l10n.holdingNoTrades,
                          compact: true,
                        )
                      : Column(
                          children: [
                            for (final t in trades.take(12))
                              TransactionTile(
                                tx: t,
                                data: data,
                                onTap: () {
                                  Navigator.of(context).pop();
                                  context.push('/transactions/${t.id}');
                                },
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================ nuovo / modifica
Future<void> showHoldingForm(
  BuildContext context, {
  required Account account,
  Holding? holding,
}) => showAppSheet<void>(
  context,
  expand: true,
  builder: (_) => _HoldingForm(account: account, holding: holding),
);

class _HoldingForm extends ConsumerStatefulWidget {
  const _HoldingForm({required this.account, this.holding});

  final Account account;
  final Holding? holding;

  @override
  ConsumerState<_HoldingForm> createState() => _HoldingFormState();
}

class _HoldingFormState extends ConsumerState<_HoldingForm> {
  late final HoldingDraft _draft = widget.holding == null
      ? HoldingDraft()
      : HoldingDraft(
          symbol: widget.holding!.symbol,
          name: widget.holding!.name,
          type: widget.holding!.type,
          currency: widget.holding!.currency,
          exchange: widget.holding!.exchange,
          quantity: widget.holding!.quantity,
          avgCost: widget.holding!.avgCost,
          manualPrice: widget.holding!.manualPrice,
          deductCash: false,
        );
  late final _symbol = TextEditingController(text: _draft.symbol);
  late final _name = TextEditingController(text: _draft.name);
  late final _currency = TextEditingController(text: _draft.currency);
  final _search = TextEditingController();
  String _query = '';
  late bool _manual = widget.holding != null;
  bool _saving = false;
  MarketQuote? _quote;

  bool get _isEdit => widget.holding != null;

  @override
  void dispose() {
    _symbol.dispose();
    _name.dispose();
    _currency.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _pick(InstrumentSuggestion s) async {
    await Haptics.selection();
    setState(() {
      _manual = true;
      _symbol.text = s.symbol;
      _name.text = s.name;
      _draft
        ..symbol = s.symbol
        ..name = s.name
        ..type = s.type
        ..exchange = s.exchange;
    });
    // Valuta e prezzo reali dalla quotazione (salvata subito in cache).
    try {
      final quote = await ref
          .read(marketPriceServiceProvider)
          .fetchQuote(s.symbol, type: s.type);
      final fx = quote.currency == 'EUR'
          ? const <String, MarketQuote>{}
          : await ref.read(marketPriceServiceProvider).fetchFxRates([
              quote.currency,
            ]);
      await ref.read(financeRepositoryProvider).saveQuotes([
        quote,
        ...fx.values,
      ]);
      if (!mounted) return;
      setState(() {
        _quote = quote;
        _draft
          ..currency = quote.currency
          ..exchange = quote.exchange ?? s.exchange;
        _currency.text = quote.currency;
      });
    } on MarketDataException {
      // Senza rete si continua a mano (valuta di default: euro).
    }
  }

  Future<void> _save(FinanceData data) async {
    _draft
      ..symbol = _symbol.text
      ..name = _name.text
      ..currency = _currency.text;
    final l10n = context.l10n;
    final error = _draft.validate();
    if (error != null) {
      await Haptics.error();
      if (mounted) showSnack(context, error, icon: AppIcons.info);
      return;
    }
    final symbol = _draft.symbol.trim().toUpperCase();
    final duplicate =
        symbol.isNotEmpty &&
        data
            .holdingsOf(widget.account.id)
            .any((h) => h.symbol == symbol && h.id != widget.holding?.id);
    if (duplicate) {
      await Haptics.error();
      if (!mounted) return;
      showSnack(
        context,
        l10n.holdingErrorDuplicate(symbol),
        icon: AppIcons.info,
      );
      return;
    }
    setState(() => _saving = true);
    final service = ref.read(portfolioServiceProvider);
    try {
      if (_isEdit) {
        await service.updateHolding(
          widget.holding!.copyWith(
            symbol: symbol,
            name: _draft.name.trim().isEmpty ? symbol : _draft.name.trim(),
            type: _draft.type,
            currency: _draft.currency.trim().toUpperCase(),
            exchange: _draft.exchange,
            quantity: PortfolioMath.roundQuantity(_draft.quantity),
            avgCost: _draft.avgCost,
            manualPrice: _draft.manualPrice,
          ),
        );
      } else {
        await service.addHolding(
          data: data,
          account: widget.account,
          draft: _draft,
          quote: _quote ?? data.quotes[PortfolioMath.quoteKey(symbol)],
        );
        // Prezzo aggiornato per il nuovo strumento.
        await ref
            .read(marketQuotesControllerProvider.notifier)
            .refresh(force: true);
      }
      await Haptics.success();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? l10n.holdingUpdated
                : l10n.holdingSaved(
                    _draft.name.trim().isEmpty ? symbol : _draft.name.trim(),
                  ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final l10n = context.l10n;
    final isBond = _draft.type == InstrumentType.bond;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: _isEdit ? l10n.holdingEdit : l10n.holdingNew,
            subtitle: widget.account.name,
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                if (!_isEdit) ...[
                  TextField(
                    controller: _search,
                    autofocus: !_manual,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.holdingSearchHint,
                      prefixIcon: const Icon(AppIcons.search),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  _SearchResults(query: _query, onPick: _pick),
                  if (!_manual)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setState(() => _manual = true),
                        icon: const Icon(AppIcons.editLine, size: 18),
                        label: Text(l10n.holdingManualEntry),
                      ),
                    ),
                ],
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: !_manual
                      ? const SizedBox(width: double.infinity)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),
                            TextField(
                              controller: _symbol,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                labelText: l10n.holdingSymbol,
                                helperText: l10n.holdingSymbolHint,
                                helperMaxLines: 2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: l10n.holdingName,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.holdingType,
                              style: context.text.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                for (final t in InstrumentType.values)
                                  ChoiceChip(
                                    avatar: AppIcon(t.icon, size: 18),
                                    label: Text(t.label),
                                    selected: _draft.type == t,
                                    onSelected: (_) => setState(() {
                                      Haptics.selection();
                                      _draft.type = t;
                                    }),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: DecimalField(
                                    label: l10n.portfolioQuantity,
                                    initial: _isEdit ? _draft.quantity : null,
                                    helper: isBond
                                        ? l10n.portfolioQuantityBondHint
                                        : null,
                                    onChanged: (v) => _draft.quantity = v ?? 0,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: _currency,
                                    maxLength: 3,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: InputDecoration(
                                      labelText: l10n.holdingCurrency,
                                      counterText: '',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            DecimalField(
                              label: l10n.portfolioAvgCost,
                              initial: _draft.avgCost,
                              prefixText: isBond
                                  ? null
                                  : (L10n.isEnglish ? '€' : '€ '),
                              suffixText: isBond ? '%' : null,
                              helper: isBond
                                  ? l10n.portfolioBondPriceHint
                                  : l10n.portfolioAvgCostHint,
                              onChanged: (v) => _draft.avgCost = v,
                            ),
                            const SizedBox(height: 10),
                            DecimalField(
                              label: l10n.holdingManualPrice,
                              initial: _draft.manualPrice,
                              prefixText: isBond
                                  ? null
                                  : (L10n.isEnglish ? '€' : '€ '),
                              suffixText: isBond ? '%' : null,
                              helper: l10n.holdingManualPriceHint,
                              onChanged: (v) => _draft.manualPrice = v,
                            ),
                            if (!_isEdit)
                              AppSwitchTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                value: _draft.deductCash,
                                onChanged: (v) =>
                                    setState(() => _draft.deductCash = v),
                                title: Text(l10n.holdingDeductCash),
                                subtitle: Text(l10n.holdingDeductCashHint),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          if (_manual)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : () => _save(data),
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.commonSave),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query, required this.onPick});

  final String query;
  final ValueChanged<InstrumentSuggestion> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (query.trim().length < 2) return const SizedBox.shrink();
    final l10n = context.l10n;
    final results = ref.watch(instrumentSearchProvider(query));
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: switch (results) {
        AsyncData(:final value) when value.isEmpty => Padding(
          padding: const EdgeInsets.all(8),
          child: Text(l10n.holdingSearchEmpty, style: context.text.bodySmall),
        ),
        AsyncData(:final value) => AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final s in value.take(8))
                ListTile(
                  dense: true,
                  leading: AppIcon(s.type.icon),
                  title: Text(
                    s.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    [s.symbol, ?s.exchange, s.type.label].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onPick(s),
                ),
            ],
          ),
        ),
        AsyncError() => Padding(
          padding: const EdgeInsets.all(8),
          child: Text(l10n.holdingSearchError, style: context.text.bodySmall),
        ),
        _ => Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            l10n.holdingSearchSearching,
            style: context.text.bodySmall,
          ),
        ),
      },
    );
  }
}

// ======================================================== acquisto / vendita
Future<void> showTradeSheet(
  BuildContext context, {
  required Holding holding,
  required bool sell,
}) => showAppSheet<void>(
  context,
  expand: true,
  builder: (_) => _TradeSheet(holding: holding, sell: sell),
);

class _TradeSheet extends ConsumerStatefulWidget {
  const _TradeSheet({required this.holding, required this.sell});

  final Holding holding;
  final bool sell;

  @override
  ConsumerState<_TradeSheet> createState() => _TradeSheetState();
}

class _TradeSheetState extends ConsumerState<_TradeSheet> {
  final _quantityController = TextEditingController();
  double? _quantity;
  double? _price;
  int _fees = 0;
  DateTime _date = Dates.today();
  String? _fundingAccountId;
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _init(FinanceData data) {
    if (_initialized) return;
    _initialized = true;
    final v = data.valuationOf(widget.holding);
    _price = v.unitPriceEur ?? widget.holding.avgCost;
  }

  int get _gross =>
      ((_quantity ?? 0) * (_price ?? 0) * widget.holding.type.priceFactor * 100)
          .round();

  int get _total => widget.sell ? _gross - _fees : _gross + _fees;

  Future<void> _save(FinanceData data) async {
    final l10n = context.l10n;
    if ((_quantity ?? 0) <= 0) {
      await Haptics.error();
      if (mounted) {
        showSnack(context, l10n.tradeErrorQuantity, icon: AppIcons.info);
      }
      return;
    }
    if ((_price ?? 0) <= 0) {
      await Haptics.error();
      if (mounted) {
        showSnack(context, l10n.tradeErrorPrice, icon: AppIcons.info);
      }
      return;
    }
    setState(() => _saving = true);
    final service = ref.read(portfolioServiceProvider);
    try {
      if (widget.sell) {
        await service.sell(
          data: data,
          holding: widget.holding,
          quantity: _quantity!,
          unitPrice: _price!,
          feesCents: _fees,
          date: _date,
        );
      } else {
        await service.buy(
          data: data,
          holding: widget.holding,
          quantity: _quantity!,
          unitPrice: _price!,
          feesCents: _fees,
          date: _date,
          fundingAccountId: _fundingAccountId,
        );
      }
      await Haptics.success();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final qty = context.amountsHidden
          ? Money.maskedShort
          : Money.quantity(_quantity!);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.sell
                ? l10n.tradeSavedSell(qty, widget.holding.shortLabel)
                : l10n.tradeSavedBuy(qty, widget.holding.shortLabel),
          ),
        ),
      );
    } on ArgumentError catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, '${e.message}', icon: AppIcons.info);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    _init(data);
    final l10n = context.l10n;
    final h = widget.holding;
    final isBond = h.type == InstrumentType.bond;
    final v = data.valuationOf(h);
    final realized = widget.sell && _quantity != null
        ? PortfolioMath.realizedGainCents(h, _quantity!, _total)
        : null;
    final fundingAccounts = data.writableAccounts
        .where((a) => a.id != h.accountId && !a.type.isLiability)
        .toList();

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: widget.sell
                ? l10n.tradeSellTitle(h.shortLabel)
                : l10n.tradeBuyTitle(h.shortLabel),
            subtitle: h.name,
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                DecimalField(
                  label: l10n.tradeQuantity,
                  controller: _quantityController,
                  autofocus: true,
                  helper: widget.sell
                      ? l10n.tradeAvailable(
                          context.amountsHidden
                              ? Money.maskedShort
                              : Money.quantity(h.quantity),
                        )
                      : (isBond ? l10n.portfolioQuantityBondHint : null),
                  onChanged: (q) => setState(() => _quantity = q),
                ),
                if (widget.sell)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () {
                        Haptics.selection();
                        setState(() {
                          _quantity = h.quantity;
                          _quantityController.text = Money.quantityInput(
                            h.quantity,
                          );
                        });
                      },
                      child: Text(l10n.tradeSellAll),
                    ),
                  ),
                const SizedBox(height: 10),
                DecimalField(
                  label: isBond ? l10n.portfolioPrice : l10n.tradePrice,
                  initial: _price,
                  suffixText: isBond ? '%' : null,
                  helper: v.isLive && v.unitPriceEur != null
                      ? l10n.tradeMarketPrice(
                          isBond
                              ? (context.amountsHidden
                                    ? Money.maskedShort
                                    : '${Money.decimal(v.unitPriceEur!, decimals: 2)}%')
                              : context.unitPrice(v.unitPriceEur!, 'EUR'),
                        )
                      : (isBond ? l10n.portfolioBondPriceHint : null),
                  onChanged: (p) => setState(() => _price = p),
                ),
                const SizedBox(height: 10),
                EuroField(
                  label: l10n.tradeFees,
                  onChanged: (c) => setState(() => _fees = c ?? 0),
                ),
                const SizedBox(height: 12),
                Text(l10n.commonDate, style: context.text.labelLarge),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.dateToday),
                      selected: Dates.isSameDay(_date, Dates.today()),
                      onSelected: (_) {
                        Haptics.selection();
                        setState(() => _date = Dates.today());
                      },
                    ),
                    ChoiceChip(
                      avatar: const AppIcon(AppIcons.duoCalendar, size: 18),
                      label: Text(
                        Dates.isSameDay(_date, Dates.today())
                            ? l10n.txOtherDate
                            : Dates.dayYear(_date),
                      ),
                      selected: !Dates.isSameDay(_date, Dates.today()),
                      onSelected: (_) async {
                        unawaited(Haptics.selection());
                        final picked = await pickDate(context, initial: _date);
                        if (picked != null) setState(() => _date = picked);
                      },
                    ),
                  ],
                ),
                if (!widget.sell && fundingAccounts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(l10n.tradeFunding, style: context.text.labelLarge),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        avatar: const Icon(AppIcons.portfolio, size: 18),
                        label: Text(l10n.tradeFundingCash),
                        selected: _fundingAccountId == null,
                        onSelected: (_) {
                          Haptics.selection();
                          setState(() => _fundingAccountId = null);
                        },
                      ),
                      for (final a in fundingAccounts)
                        ChoiceChip(
                          avatar: AppIcon(a.type.icon, size: 18),
                          label: Text(data.accountLabel(a.id)),
                          selected: _fundingAccountId == a.id,
                          onSelected: (_) {
                            Haptics.selection();
                            setState(() => _fundingAccountId = a.id);
                          },
                        ),
                    ],
                  ),
                  if (_fundingAccountId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l10n.tradeFundingTransferHint(
                          data.accountLabel(_fundingAccountId),
                        ),
                        style: context.text.bodySmall,
                      ),
                    ),
                ],
                const SizedBox(height: 14),
                MutedBox(
                  child: Column(
                    children: [
                      InfoRow(
                        label: widget.sell
                            ? l10n.tradeTotalSell
                            : l10n.tradeTotalBuy,
                        emphasize: true,
                        value: MoneyText(_total < 0 ? 0 : _total),
                      ),
                      if (realized != null)
                        InfoRow(
                          label: l10n.tradeRealizedLabel,
                          value: MoneyText(
                            realized,
                            showSign: true,
                            colored: true,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : () => _save(data),
                icon: Icon(widget.sell ? AppIcons.sell : AppIcons.buy),
                label: Text(widget.sell ? l10n.holdingSell : l10n.holdingBuy),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================= liquidità del conto
Future<void> showCashAdjustSheet(
  BuildContext context, {
  required Account account,
}) => showAppSheet<void>(
  context,
  builder: (_) => _CashAdjustSheet(account: account),
);

class _CashAdjustSheet extends ConsumerStatefulWidget {
  const _CashAdjustSheet({required this.account});

  final Account account;

  @override
  ConsumerState<_CashAdjustSheet> createState() => _CashAdjustSheetState();
}

class _CashAdjustSheetState extends ConsumerState<_CashAdjustSheet> {
  int? _cash;

  Future<void> _save(FinanceData data) async {
    final value = _cash;
    if (value == null) {
      Navigator.of(context).pop();
      return;
    }
    await ref
        .read(transactionServiceProvider)
        .adjustBalance(
          data: data,
          account: widget.account,
          newBalanceCents: value,
        );
    await Haptics.success();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(L10n.current.portfolioCashUpdated)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final l10n = context.l10n;
    final current = data.cashBalanceOf(widget.account.id);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: l10n.portfolioCashAdjust,
            subtitle: widget.account.name,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InfoRow(label: l10n.portfolioCash, value: MoneyText(current)),
                const SizedBox(height: 8),
                EuroField(
                  label: l10n.portfolioCash,
                  initialCents: current,
                  allowNegative: true,
                  autofocus: true,
                  helper: l10n.portfolioCashAdjustHint,
                  onChanged: (c) => _cash = c,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => _save(data),
                  child: Text(l10n.commonSave),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
