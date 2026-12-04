import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/portfolio.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';

part 'portfolio_service.g.dart';

/// Dati del form "Nuovo strumento".
class HoldingDraft {
  HoldingDraft({
    this.symbol = '',
    this.name = '',
    this.type = InstrumentType.etf,
    this.currency = 'EUR',
    this.exchange,
    this.quantity = 0,
    this.avgCost,
    this.manualPrice,
    this.deductCash = true,
  });

  String symbol;
  String name;
  InstrumentType type;
  String currency;
  String? exchange;
  double quantity;
  double? avgCost;
  double? manualPrice;

  /// Registra l'acquisto come uscita di liquidità dal conto.
  bool deductCash;

  String? validate() {
    final l10n = L10n.current;
    if (symbol.trim().isEmpty && name.trim().isEmpty) {
      return l10n.holdingErrorName;
    }
    if (quantity <= PortfolioMath.epsilon) return l10n.holdingErrorQuantity;
    if (!RegExp(r'^[A-Za-z]{3}$').hasMatch(currency.trim())) {
      return l10n.holdingErrorCurrency;
    }
    return null;
  }
}

@Riverpod(keepAlive: true)
PortfolioService portfolioService(Ref ref) => PortfolioService(ref);

/// Casi d'uso del Conto Titoli: posizioni, acquisti e vendite.
///
/// Ogni compravendita aggiorna la posizione e registra la variazione di
/// liquidità del conto come rettifica collegata alla posizione: il valore
/// totale del conto (liquidità + titoli) non cambia al momento
/// dell'operazione e le statistiche di entrate/uscite restano pulite.
class PortfolioService {
  PortfolioService(this._ref);

  final Ref _ref;

  FinanceRepository get _repo => _ref.read(financeRepositoryProvider);

  /// Aggiunge uno strumento al conto. Con [HoldingDraft.deductCash] e un
  /// prezzo noto (PMC, manuale o di mercato) la posizione nasce da un
  /// acquisto che scala il costo dalla liquidità.
  Future<Holding> addHolding({
    required FinanceData data,
    required Account account,
    required HoldingDraft draft,
    MarketQuote? quote,
  }) async {
    final error = draft.validate();
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now();
    final symbol = draft.symbol.trim().toUpperCase();
    final name = draft.name.trim().isEmpty ? symbol : draft.name.trim();
    final base = Holding(
      id: Ids.newId(),
      coupleId: data.couple.id,
      accountId: account.id,
      symbol: symbol,
      name: name,
      type: draft.type,
      currency: draft.currency.trim().toUpperCase(),
      exchange: draft.exchange?.trim().isEmpty ?? true
          ? null
          : draft.exchange!.trim(),
      quantity: 0,
      avgCost: draft.avgCost,
      manualPrice: draft.manualPrice,
      createdAt: now,
      updatedAt: now,
    );
    final quantity = PortfolioMath.roundQuantity(draft.quantity);
    final unitPrice =
        draft.avgCost ??
        draft.manualPrice ??
        (quote == null
            ? null
            : quote.price *
                  (PortfolioMath.fxToEur(quote.currency, data.quotes) ?? 0));
    final cost = unitPrice == null || unitPrice <= 0
        ? 0
        : (quantity * unitPrice * draft.type.priceFactor * 100).round();

    if (!draft.deductCash || cost <= 0) {
      final holding = base.copyWith(quantity: quantity);
      await _repo.saveHolding(holding);
      return holding;
    }
    final holding = draft.avgCost != null
        ? base.copyWith(quantity: quantity, avgCost: draft.avgCost)
        : PortfolioMath.applyBuy(
            base.copyWith(avgCost: null),
            quantity,
            cost,
            now: now,
          );
    await _repo.inTransaction(() async {
      await _repo.saveHolding(holding);
      await _repo.saveTransaction(
        _trade(
          data: data,
          account: account,
          holding: holding,
          cashEffect: -cost,
          quantity: quantity,
          date: Dates.dateOnly(now),
        ),
      );
    });
    return holding;
  }

  Future<void> updateHolding(Holding holding) => _repo.saveHolding(holding);

  Future<void> deleteHolding(Holding holding) => _repo.deleteHolding(holding);

  Future<void> restoreHolding(Holding holding) =>
      _repo.saveHolding(holding.copyWith(deletedAt: null));

  /// Acquisto di [quantity] quote a [unitPrice] euro (per le obbligazioni:
  /// % del nominale) più [feesCents]. Con [fundingAccountId] diverso dal
  /// Conto Titoli viene registrato anche il giroconto che porta i fondi.
  Future<FinTransaction> buy({
    required FinanceData data,
    required Holding holding,
    required double quantity,
    required double unitPrice,
    int feesCents = 0,
    DateTime? date,
    String? fundingAccountId,
  }) async {
    final qty = PortfolioMath.roundQuantity(quantity);
    if (qty <= PortfolioMath.epsilon) {
      throw ArgumentError(L10n.current.tradeErrorQuantity);
    }
    if (unitPrice <= 0 || feesCents < 0) {
      throw ArgumentError(L10n.current.tradeErrorPrice);
    }
    final total =
        (qty * unitPrice * holding.type.priceFactor * 100).round() + feesCents;
    if (total <= 0) {
      throw ArgumentError(L10n.current.tradeErrorPrice);
    }
    final account = data.accountById[holding.accountId];
    if (account == null) throw StateError(L10n.current.errorAccountNotFound);
    final day = Dates.dateOnly(date ?? DateTime.now());
    final trade = _trade(
      data: data,
      account: account,
      holding: holding,
      cashEffect: -total,
      quantity: qty,
      date: day,
    );
    final updated = PortfolioMath.applyBuy(holding, qty, total);
    await _repo.inTransaction(() async {
      if (fundingAccountId != null && fundingAccountId != holding.accountId) {
        final from = data.accountById[fundingAccountId];
        final now = DateTime.now();
        await _repo.saveTransaction(
          FinTransaction(
            id: Ids.newId(),
            coupleId: data.couple.id,
            kind: TxKind.transfer,
            amountCents: total,
            accountId: fundingAccountId,
            toAccountId: holding.accountId,
            partnerId: from?.ownerId ?? account.ownerId ?? data.me.id,
            occurredOn: day,
            merchant: L10n.current.tradeTransferMerchant(holding.shortLabel),
            isShared: false,
            shareACents: 0,
            shareBCents: 0,
            isFixed: false,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      await _repo.saveTransaction(trade);
      await _repo.saveHolding(updated);
    });
    return trade;
  }

  /// Vendita di [quantity] quote a [unitPrice] euro meno [feesCents]:
  /// l'incasso netto entra nella liquidità del conto, il PMC non cambia.
  Future<FinTransaction> sell({
    required FinanceData data,
    required Holding holding,
    required double quantity,
    required double unitPrice,
    int feesCents = 0,
    DateTime? date,
  }) async {
    final qty = PortfolioMath.roundQuantity(quantity);
    if (qty <= PortfolioMath.epsilon) {
      throw ArgumentError(L10n.current.tradeErrorQuantity);
    }
    if (qty > holding.quantity + PortfolioMath.epsilon) {
      throw ArgumentError(
        L10n.current.tradeErrorTooMany(Money.quantity(holding.quantity)),
      );
    }
    if (unitPrice <= 0 || feesCents < 0) {
      throw ArgumentError(L10n.current.tradeErrorPrice);
    }
    // Vendita totale: si azzera la quantità esatta (niente residui decimali).
    final sellQty = (holding.quantity - qty).abs() <= PortfolioMath.epsilon
        ? holding.quantity
        : qty;
    final proceeds =
        (sellQty * unitPrice * holding.type.priceFactor * 100).round() -
        feesCents;
    if (proceeds < 0) throw ArgumentError(L10n.current.tradeErrorPrice);
    final account = data.accountById[holding.accountId];
    if (account == null) throw StateError(L10n.current.errorAccountNotFound);
    final trade = _trade(
      data: data,
      account: account,
      holding: holding,
      cashEffect: proceeds,
      quantity: -sellQty,
      date: Dates.dateOnly(date ?? DateTime.now()),
    );
    final updated = PortfolioMath.applySell(holding, sellQty);
    await _repo.inTransaction(() async {
      await _repo.saveTransaction(trade);
      await _repo.saveHolding(updated);
    });
    return trade;
  }

  FinTransaction _trade({
    required FinanceData data,
    required Account account,
    required Holding holding,
    required int cashEffect,
    required double quantity,
    required DateTime date,
  }) {
    final now = DateTime.now();
    final l10n = L10n.current;
    return FinTransaction(
      id: Ids.newId(),
      coupleId: data.couple.id,
      kind: TxKind.adjustment,
      amountCents: cashEffect,
      accountId: account.id,
      partnerId: account.ownerId ?? data.me.id,
      occurredOn: date,
      merchant: quantity > 0
          ? l10n.tradeBuyMerchant(holding.shortLabel)
          : l10n.tradeSellMerchant(holding.shortLabel),
      isShared: false,
      shareACents: 0,
      shareBCents: 0,
      isFixed: false,
      holdingId: holding.id,
      quantity: quantity,
      createdAt: now,
      updatedAt: now,
    );
  }
}
