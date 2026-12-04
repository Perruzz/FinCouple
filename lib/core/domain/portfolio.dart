import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../utils/dates.dart';
import 'entities/entities.dart';
import 'enums.dart';

/// Origine del prezzo usato per valorizzare una posizione.
enum PriceSource {
  /// Quotazione di mercato (in cache) convertita in euro.
  live,

  /// Prezzo inserito a mano (strumenti senza quotazione online).
  manual,

  /// Nessun prezzo disponibile: si usa il prezzo medio di carico.
  cost,

  /// Nessun dato: la posizione vale zero finché non arriva un prezzo.
  none,
}

/// Valutazione di una posizione al prezzo più recente disponibile.
class HoldingValuation {
  const HoldingValuation({
    required this.holding,
    required this.valueCents,
    required this.source,
    this.quote,
    this.nativePrice,
    this.unitPriceEur,
    this.costCents,
    this.dayChangePercent,
    this.fxMissing = false,
  });

  final Holding holding;
  final MarketQuote? quote;

  /// Prezzo nella valuta di quotazione (es. dollari per AAPL).
  final double? nativePrice;

  /// Prezzo per quota in euro (per le obbligazioni: % del nominale).
  final double? unitPriceEur;

  /// Controvalore attuale in centesimi di euro.
  final int valueCents;

  /// Costo di carico (null se il PMC non è noto).
  final int? costCents;
  final PriceSource source;

  /// Variazione di oggi in punti percentuali (solo con quotazione live).
  final double? dayChangePercent;

  /// Quotazione presente ma senza tasso di cambio verso l'euro.
  final bool fxMissing;

  bool get isLive => source == PriceSource.live;

  /// Plus/minusvalenza latente in centesimi.
  int? get gainCents => costCents == null ? null : valueCents - costCents!;

  /// Plus/minusvalenza in rapporto al costo (0,12 = +12%).
  double? get gainRatio =>
      costCents == null || costCents == 0 ? null : gainCents! / costCents!;

  /// Variazione di oggi in euro, ricavata dalla variazione percentuale.
  int get dayChangeCents {
    final pct = dayChangePercent;
    if (pct == null || pct <= -100) return 0;
    final previous = valueCents / (1 + pct / 100);
    return (valueCents - previous).round();
  }

  MarketState get marketState {
    if (!isLive) return MarketState.unknown;
    if (holding.type.tradesAroundTheClock) return MarketState.open;
    return quote?.marketState ?? MarketState.unknown;
  }
}

/// Quota di una classe di strumento nell'allocazione del Conto Titoli.
class AssetAllocationSlice {
  const AssetAllocationSlice({
    required this.type,
    required this.valueCents,
    required this.share,
  });

  /// `null` indica la liquidità non investita sul conto.
  final InstrumentType? type;
  final int valueCents;
  final double share;

  bool get isCash => type == null;
}

/// Esposizione valutaria delle posizioni (es. EUR 68%, USD 32%).
class CurrencyExposure {
  const CurrencyExposure({
    required this.currency,
    required this.valueCents,
    required this.share,
  });

  final String currency;
  final int valueCents;
  final double share;
}

/// Riepilogo del portafoglio di un Conto Titoli.
class PortfolioSummary {
  const PortfolioSummary({
    required this.positions,
    required this.valueCents,
    required this.costCents,
    required this.costCoveredValueCents,
    required this.dayChangeCents,
    required this.liveValueCents,
    required this.marketState,
    this.lastUpdate,
  });

  static const empty = PortfolioSummary(
    positions: [],
    valueCents: 0,
    costCents: 0,
    costCoveredValueCents: 0,
    dayChangeCents: 0,
    liveValueCents: 0,
    marketState: MarketState.unknown,
  );

  /// Posizioni dalla più grande alla più piccola.
  final List<HoldingValuation> positions;

  /// Controvalore complessivo delle posizioni.
  final int valueCents;

  /// Costo di carico delle posizioni con PMC noto.
  final int costCents;

  /// Controvalore delle sole posizioni con PMC noto (per la plusvalenza).
  final int costCoveredValueCents;
  final int dayChangeCents;

  /// Controvalore delle posizioni con quotazione live (base per [dayChangeRatio]).
  final int liveValueCents;

  /// Aperto se almeno una borsa del portafoglio è aperta.
  final MarketState marketState;

  /// Quotazione meno recente tra quelle usate (null senza dati live).
  final DateTime? lastUpdate;

  bool get isEmpty => positions.isEmpty;
  bool get hasLivePrices => positions.any((p) => p.isLive);
  bool get hasCost => costCents > 0;

  int get gainCents => costCoveredValueCents - costCents;
  double? get gainRatio => costCents == 0 ? null : gainCents / costCents;

  double? get dayChangeRatio {
    final previous = liveValueCents - dayChangeCents;
    return previous <= 0 || !hasLivePrices ? null : dayChangeCents / previous;
  }

  /// Peso di una posizione sul controvalore complessivo dei titoli (0–1).
  double weightOf(HoldingValuation p) =>
      valueCents <= 0 ? 0 : (p.valueCents / valueCents).clamp(0.0, 1.0);

  /// Ripartizione per classe di strumento (e liquidità opzionale), ordinata
  /// dal peso maggiore al minore.
  List<AssetAllocationSlice> allocation({int cashCents = 0}) {
    final positiveCash = cashCents > 0 ? cashCents : 0;
    final total = valueCents + positiveCash;
    if (total <= 0) return const [];
    final byType = <InstrumentType, int>{};
    for (final p in positions) {
      if (p.valueCents <= 0) continue;
      byType.update(
        p.holding.type,
        (v) => v + p.valueCents,
        ifAbsent: () => p.valueCents,
      );
    }
    final slices = <AssetAllocationSlice>[
      for (final e in byType.entries)
        AssetAllocationSlice(
          type: e.key,
          valueCents: e.value,
          share: e.value / total,
        ),
      if (positiveCash > 0)
        AssetAllocationSlice(
          type: null,
          valueCents: positiveCash,
          share: positiveCash / total,
        ),
    ]..sort((a, b) => b.valueCents.compareTo(a.valueCents));
    return slices;
  }

  /// Esposizione valutaria delle posizioni (basata sulla valuta di quotazione).
  List<CurrencyExposure> get currencyExposure {
    if (valueCents <= 0) return const [];
    final byCurrency = <String, int>{};
    for (final p in positions) {
      if (p.valueCents <= 0) continue;
      final code = (p.quote?.currency ?? p.holding.currency)
          .trim()
          .toUpperCase();
      final key = code.isEmpty ? 'EUR' : code;
      byCurrency.update(
        key,
        (v) => v + p.valueCents,
        ifAbsent: () => p.valueCents,
      );
    }
    return [
      for (final e in byCurrency.entries)
        CurrencyExposure(
          currency: e.key,
          valueCents: e.value,
          share: e.value / valueCents,
        ),
    ]..sort((a, b) => b.valueCents.compareTo(a.valueCents));
  }
}

/// Calcoli sulle posizioni: valorizzazione, PMC e compravendite.
abstract final class PortfolioMath {
  /// Sotto questa soglia una quantità è considerata zero.
  static const epsilon = 1e-9;

  /// Quantità arrotondate a 8 decimali (evita derive in virgola mobile).
  static double roundQuantity(double q) => (q * 1e8).roundToDouble() / 1e8;

  /// Chiave della cache per il ticker [symbol].
  static String quoteKey(String symbol) => symbol.trim().toUpperCase();

  /// Euro per un'unità di [currency] (1 per l'euro, null se sconosciuto).
  static double? fxToEur(String currency, Map<String, MarketQuote> quotes) {
    final c = currency.trim().toUpperCase();
    if (c.isEmpty || c == 'EUR') return 1;
    return quotes[MarketQuote.fxSymbol(c)]?.price;
  }

  static HoldingValuation value(Holding h, Map<String, MarketQuote> quotes) {
    final factor = h.type.priceFactor;
    final quote = h.hasTicker ? quotes[quoteKey(h.symbol)] : null;
    double? native;
    double? eur;
    var source = PriceSource.none;
    var fxMissing = false;
    if (quote != null && quote.price > 0) {
      final fx = fxToEur(quote.currency, quotes);
      if (fx != null) {
        native = quote.price;
        eur = quote.price * fx;
        source = PriceSource.live;
      } else {
        fxMissing = true;
      }
    }
    if (eur == null && (h.manualPrice ?? 0) > 0) {
      eur = h.manualPrice;
      source = PriceSource.manual;
    }
    if (eur == null && (h.avgCost ?? 0) > 0) {
      eur = h.avgCost;
      source = PriceSource.cost;
    }
    final valueCents = eur == null
        ? 0
        : (h.quantity * eur * factor * 100).round();
    return HoldingValuation(
      holding: h,
      quote: quote,
      nativePrice: native,
      unitPriceEur: eur,
      valueCents: valueCents,
      costCents: h.costBasisCents,
      source: source,
      dayChangePercent: source == PriceSource.live
          ? quote?.dayChangePercent
          : null,
      fxMissing: fxMissing,
    );
  }

  static PortfolioSummary summarize(
    Iterable<Holding> holdings,
    Map<String, MarketQuote> quotes,
  ) {
    final positions =
        holdings
            .where((h) => h.deletedAt == null && h.quantity > epsilon)
            .map((h) => PortfolioMath.value(h, quotes))
            .toList()
          ..sort((a, b) => b.valueCents.compareTo(a.valueCents));
    if (positions.isEmpty) return PortfolioSummary.empty;
    var total = 0;
    var cost = 0;
    var covered = 0;
    var dayChange = 0;
    var liveValue = 0;
    DateTime? lastUpdate;
    for (final p in positions) {
      total += p.valueCents;
      dayChange += p.dayChangeCents;
      if (p.isLive) liveValue += p.valueCents;
      if (p.costCents != null) {
        cost += p.costCents!;
        covered += p.valueCents;
      }
      final fetched = p.isLive ? p.quote?.fetchedAt : null;
      if (fetched != null &&
          (lastUpdate == null || fetched.isBefore(lastUpdate))) {
        lastUpdate = fetched;
      }
    }
    final states = positions.map((p) => p.marketState).toSet();
    final state = states.contains(MarketState.open)
        ? MarketState.open
        : states.contains(MarketState.preMarket)
        ? MarketState.preMarket
        : states.contains(MarketState.afterHours)
        ? MarketState.afterHours
        : states.contains(MarketState.closed)
        ? MarketState.closed
        : MarketState.unknown;
    return PortfolioSummary(
      positions: positions,
      valueCents: total,
      costCents: cost,
      costCoveredValueCents: covered,
      dayChangeCents: dayChange,
      liveValueCents: liveValue,
      marketState: state,
      lastUpdate: lastUpdate,
    );
  }

  // ------------------------------------------------------------ compravendite
  /// Posizione dopo un acquisto di [quantity] quote pagate [totalCostCents]
  /// (commissioni incluse): il PMC diventa la media ponderata dei costi.
  static Holding applyBuy(
    Holding h,
    double quantity,
    int totalCostCents, {
    DateTime? now,
  }) {
    final factor = h.type.priceFactor;
    final newQty = roundQuantity(h.quantity + quantity);
    final oldCost = h.avgCost != null
        ? h.quantity * h.avgCost! * factor
        : (h.quantity <= epsilon ? 0.0 : null);
    final newAvg = oldCost == null || newQty <= epsilon
        ? h.avgCost
        : (oldCost + totalCostCents / 100) / (newQty * factor);
    return h.copyWith(
      quantity: newQty,
      avgCost: newAvg,
      updatedAt: now ?? DateTime.now(),
    );
  }

  /// Posizione dopo la vendita di [quantity] quote: il PMC non cambia.
  static Holding applySell(Holding h, double quantity, {DateTime? now}) =>
      h.copyWith(
        quantity: math.max(0, roundQuantity(h.quantity - quantity)),
        updatedAt: now ?? DateTime.now(),
      );

  /// Annulla l'effetto di una compravendita eliminata dai movimenti.
  static Holding revertTrade(Holding h, FinTransaction trade, {DateTime? now}) {
    final qty = trade.quantity ?? 0;
    if (trade.isBuy) {
      final factor = h.type.priceFactor;
      final newQty = math.max(0.0, roundQuantity(h.quantity - qty));
      double? newAvg;
      if (h.avgCost != null && newQty > epsilon) {
        final previousCost =
            h.quantity * h.avgCost! * factor - (-trade.amountCents) / 100;
        newAvg = previousCost > 0 ? previousCost / (newQty * factor) : null;
      }
      return h.copyWith(
        quantity: newQty,
        avgCost: newQty <= epsilon ? null : newAvg,
        updatedAt: now ?? DateTime.now(),
      );
    }
    if (trade.isSell) {
      return h.copyWith(
        quantity: roundQuantity(h.quantity - qty),
        updatedAt: now ?? DateTime.now(),
      );
    }
    return h;
  }

  /// Riapplica una compravendita ripristinata ("Annulla" dopo l'eliminazione).
  static Holding reapplyTrade(
    Holding h,
    FinTransaction trade, {
    DateTime? now,
  }) {
    final qty = trade.quantity ?? 0;
    if (trade.isBuy) return applyBuy(h, qty, -trade.amountCents, now: now);
    if (trade.isSell) return applySell(h, -qty, now: now);
    return h;
  }

  /// Plusvalenza realizzata da una vendita di [quantity] quote incassando
  /// [proceedsCents] (null se il PMC non è noto).
  static int? realizedGainCents(Holding h, double quantity, int proceedsCents) {
    final avg = h.avgCost;
    if (avg == null) return null;
    return proceedsCents - (quantity * avg * h.type.priceFactor * 100).round();
  }

  /// Quote possedute alla fine del giorno [day]: quantità attuale meno le
  /// compravendite successive. Le posizioni registrate dopo quella data (e
  /// senza operazioni precedenti) non contano.
  static double quantityAt(
    Holding h,
    DateTime day,
    Iterable<FinTransaction> trades,
  ) {
    final cutoff = Dates.dateOnly(day);
    final relevant = trades.where((t) => t.holdingId == h.id && t.isTrade);
    final firstTrade = relevant.map((t) => Dates.dateOnly(t.occurredOn)).minOrNull;
    final created = Dates.dateOnly(h.createdAt);
    final start = firstTrade != null && firstTrade.isBefore(created)
        ? firstTrade
        : created;
    if (start.isAfter(cutoff)) return 0;
    var qty = h.quantity;
    for (final t in relevant) {
      if (Dates.dateOnly(t.occurredOn).isAfter(cutoff)) qty -= t.quantity!;
    }
    return math.max(0, roundQuantity(qty));
  }
}
