import '../enums.dart';

/// Quotazione di mercato salvata nella cache locale del telefono.
///
/// Non viene sincronizzata: ogni telefono interroga le fonti pubbliche
/// (Yahoo Finance, BCE, CoinGecko) per gli strumenti che può vedere. I tassi
/// di cambio usano lo stesso formato con simbolo `FX:<valuta>` e prezzo in
/// euro per un'unità della valuta (es. `FX:USD` = 0,9251).
class MarketQuote {
  const MarketQuote({
    required this.symbol,
    this.name,
    required this.currency,
    required this.price,
    this.previousClose,
    this.changePercent,
    required this.marketState,
    this.exchange,
    this.instrumentType,
    this.quoteTime,
    required this.fetchedAt,
    required this.source,
  });

  /// Prefisso dei tassi di cambio salvati in cache.
  static const fxPrefix = 'FX:';

  static String fxSymbol(String currency) =>
      '$fxPrefix${currency.toUpperCase()}';

  final String symbol;
  final String? name;

  /// Valuta del prezzo (già normalizzata: i pence `GBp` diventano `GBP`).
  final String currency;
  final double price;
  final double? previousClose;

  /// Variazione giornaliera in punti percentuali (es. -1,17).
  final double? changePercent;
  final MarketState marketState;
  final String? exchange;

  /// Tipologia riportata dalla fonte (es. `ETF`, `EQUITY`).
  final String? instrumentType;

  /// Orario dell'ultimo prezzo di mercato.
  final DateTime? quoteTime;

  /// Momento in cui il telefono ha scaricato la quotazione.
  final DateTime fetchedAt;

  /// Fonte del dato (`yahoo`, `coingecko`, `ecb`, `demo`).
  final String source;

  bool get isFx => symbol.startsWith(fxPrefix);

  /// Variazione percentuale (calcolata dalla chiusura precedente se la
  /// fonte non la fornisce).
  double? get dayChangePercent {
    if (changePercent != null) return changePercent;
    final prev = previousClose;
    if (prev == null || prev == 0) return null;
    return (price - prev) / prev * 100;
  }

  /// Vero se il dato è più vecchio di [maxAge] rispetto a [now].
  bool isOlderThan(Duration maxAge, {DateTime? now}) =>
      (now ?? DateTime.now()).difference(fetchedAt) > maxAge;

  MarketQuote copyWith({MarketState? marketState, DateTime? fetchedAt}) =>
      MarketQuote(
        symbol: symbol,
        name: name,
        currency: currency,
        price: price,
        previousClose: previousClose,
        changePercent: changePercent,
        marketState: marketState ?? this.marketState,
        exchange: exchange,
        instrumentType: instrumentType,
        quoteTime: quoteTime,
        fetchedAt: fetchedAt ?? this.fetchedAt,
        source: source,
      );
}
