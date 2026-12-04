import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/portfolio.dart';
import '../../../core/l10n/l10n.dart';

/// Strumento trovato con la ricerca (autocomplete del ticker).
class InstrumentSuggestion {
  const InstrumentSuggestion({
    required this.symbol,
    required this.name,
    required this.type,
    this.exchange,
  });

  final String symbol;
  final String name;
  final InstrumentType type;
  final String? exchange;
}

/// Errore delle fonti di mercato. [rateLimited] = la fonte chiede di
/// rallentare (HTTP 429): si aspetta qualche minuto e si usa la cache.
class MarketDataException implements Exception {
  const MarketDataException(this.message, {this.rateLimited = false});

  final String message;
  final bool rateLimited;

  @override
  String toString() => 'MarketDataException($message)';
}

/// Quotazioni da fonti pubbliche gratuite, senza API key.
///
/// * **Yahoo Finance** (`/v8/finance/chart`): prezzo, chiusura precedente,
///   variazione del giorno, valuta e orari della seduta (mercato aperto o
///   chiuso); `/v1/finance/search` per l'autocomplete dei ticker. In caso di
///   errore di rete si riprova sull'host gemello `query2`; un 429 (troppe
///   richieste) invece non viene ripetuto.
/// * **CoinGecko**: fallback per le criptovalute.
/// * **BCE** (tassi di riferimento giornalieri): fallback per i cambi.
///
/// Il servizio non salva nulla: i risultati finiscono nella cache locale
/// (tabella `market_quotes`) tramite il controller.
class MarketPriceService {
  MarketPriceService({
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _clock = clock ?? DateTime.now;

  final http.Client _client;
  final Duration timeout;
  final DateTime Function() _clock;

  static const userAgent = 'FinCouple/1.3';
  static const _yahooHosts = [
    'query1.finance.yahoo.com',
    'query2.finance.yahoo.com',
  ];

  /// Ticker CoinGecko delle criptovalute più comuni (fallback).
  static const _coinGeckoIds = {
    'BTC': 'bitcoin',
    'ETH': 'ethereum',
    'SOL': 'solana',
    'ADA': 'cardano',
    'XRP': 'ripple',
    'DOT': 'polkadot',
    'DOGE': 'dogecoin',
    'LTC': 'litecoin',
    'BNB': 'binancecoin',
    'AVAX': 'avalanche-2',
    'LINK': 'chainlink',
    'USDT': 'tether',
    'USDC': 'usd-coin',
    'POL': 'polygon-ecosystem-token',
    'MATIC': 'polygon-ecosystem-token',
    'ATOM': 'cosmos',
    'UNI': 'uniswap',
    'XLM': 'stellar',
    'NEAR': 'near',
    'SUI': 'sui',
    'TON': 'the-open-network',
    'ARB': 'arbitrum',
    'OP': 'optimism',
  };

  // ============================================================== richieste
  /// Autocomplete: ETF, azioni, fondi e crypto che corrispondono a [query]
  /// (nome, ticker o ISIN).
  Future<List<InstrumentSuggestion>> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final json = await _yahooJson('/v1/finance/search', {
      'q': q,
      'quotesCount': '12',
      'newsCount': '0',
      'listsCount': '0',
    });
    return parseSearch(json);
  }

  /// Ultima quotazione di [symbol]. Per le crypto, se Yahoo non risponde
  /// (incluso HTTP 429), prova il provider indipendente CoinGecko.
  Future<MarketQuote> fetchQuote(String symbol, {InstrumentType? type}) async {
    final key = PortfolioMath.quoteKey(symbol);
    try {
      final json = await _yahooJson(
        '/v8/finance/chart/${Uri.encodeComponent(key)}',
        const {'range': '1d', 'interval': '1d'},
      );
      final quote = parseChart(json, fetchedAt: _clock(), requested: key);
      if (quote == null) {
        throw MarketDataException(L10n.current.marketErrorNoPrice(key));
      }
      return quote;
    } on MarketDataException {
      final isCrypto =
          type == InstrumentType.crypto || _cryptoParts(key) != null;
      if (!isCrypto) rethrow;
      final fallback = await _coinGecko(
        key,
        allowBare: type == InstrumentType.crypto,
      );
      if (fallback == null) rethrow;
      return fallback;
    }
  }

  /// Euro per un'unità di ciascuna valuta (es. `USD` → 0,92). Prima Yahoo
  /// (`USDEUR=X`), poi i tassi di riferimento BCE per quelle mancanti.
  /// Con [skipYahoo] interroga direttamente la BCE (es. durante un 429 di Yahoo).
  Future<Map<String, MarketQuote>> fetchFxRates(
    Iterable<String> currencies, {
    bool skipYahoo = false,
  }) async {
    final wanted = {
      for (final c in currencies)
        if (c.trim().isNotEmpty && c.trim().toUpperCase() != 'EUR')
          c.trim().toUpperCase(),
    };
    final result = <String, MarketQuote>{};
    if (wanted.isEmpty) return result;
    var rateLimited = skipYahoo;
    for (final currency in wanted) {
      if (rateLimited) break;
      try {
        final json = await _yahooJson(
          '/v8/finance/chart/${currency}EUR=X',
          const {'range': '1d', 'interval': '1d'},
        );
        final q = parseChart(json, fetchedAt: _clock());
        if (q != null && q.price > 0) {
          result[currency] = _fxQuote(currency, q.price, 'yahoo', q.quoteTime);
        }
      } on MarketDataException catch (e) {
        rateLimited = e.rateLimited;
      }
    }
    final missing = wanted.difference(result.keys.toSet());
    if (missing.isNotEmpty) {
      try {
        final response = await _get(
          Uri.https(
            'www.ecb.europa.eu',
            '/stats/eurofxref/eurofxref-daily.xml',
          ),
        );
        final rates = parseEcbRates(response.body);
        for (final currency in missing) {
          final rate = rates[currency];
          if (rate != null) {
            result[currency] = _fxQuote(currency, rate, 'ecb', null);
          }
        }
      } on MarketDataException {
        // Nessun tasso disponibile: il valore resta quello in cache.
      }
    }
    return result;
  }

  MarketQuote _fxQuote(
    String currency,
    double eurPerUnit,
    String source,
    DateTime? time,
  ) => MarketQuote(
    symbol: MarketQuote.fxSymbol(currency),
    name: '$currency/EUR',
    currency: 'EUR',
    price: eurPerUnit,
    marketState: MarketState.unknown,
    quoteTime: time,
    fetchedAt: _clock(),
    source: source,
  );

  Future<MarketQuote?> _coinGecko(
    String symbol, {
    bool allowBare = false,
  }) async {
    final parts = _cryptoParts(symbol, allowBare: allowBare);
    if (parts == null) return null;
    final (base, vs) = parts;
    final id = _coinGeckoIds[base];
    if (id == null) return null;
    try {
      final response = await _get(
        Uri.https('api.coingecko.com', '/api/v3/simple/price', {
          'ids': id,
          'vs_currencies': vs.toLowerCase(),
          'include_24hr_change': 'true',
          'include_last_updated_at': 'true',
        }),
      );
      return parseCoinGecko(
        jsonDecode(response.body) as Map<String, dynamic>,
        coinId: id,
        symbol: symbol,
        vsCurrency: vs,
        fetchedAt: _clock(),
      );
    } on Object {
      return null;
    }
  }

  /// `BTC-EUR` → (`BTC`, `EUR`); con [allowBare] accetta anche `BTC` → (`BTC`, `EUR`).
  static (String, String)? _cryptoParts(
    String symbol, {
    bool allowBare = false,
  }) {
    final m = RegExp(r'^([A-Z0-9]{2,10})-(EUR|USD)$').firstMatch(symbol);
    if (m != null && _coinGeckoIds.containsKey(m.group(1))) {
      return (m.group(1)!, m.group(2)!);
    }
    if (allowBare && _coinGeckoIds.containsKey(symbol)) {
      return (symbol, 'EUR');
    }
    return null;
  }

  Future<Map<String, dynamic>> _yahooJson(
    String path,
    Map<String, String> query,
  ) async {
    MarketDataException? lastError;
    for (final host in _yahooHosts) {
      try {
        final response = await _get(Uri.https(host, path, query));
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        throw MarketDataException(L10n.current.marketErrorInvalidResponse);
      } on MarketDataException catch (e) {
        // Troppe richieste: non si insiste sull'altro host.
        if (e.rateLimited) rethrow;
        lastError = e;
      } on FormatException {
        lastError = MarketDataException(L10n.current.marketErrorInvalidResponse);
      }
    }
    throw lastError ?? MarketDataException(L10n.current.marketErrorUnreachable);
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'User-Agent': userAgent,
              'Accept': 'application/json, text/xml;q=0.9, */*;q=0.5',
            },
          )
          .timeout(timeout);
      if (response.statusCode == 429) {
        throw MarketDataException(
          L10n.current.marketErrorRateLimit,
          rateLimited: true,
        );
      }
      if (response.statusCode != 200) {
        throw MarketDataException('HTTP ${response.statusCode}');
      }
      return response;
    } on MarketDataException {
      rethrow;
    } on TimeoutException {
      throw MarketDataException(L10n.current.marketErrorTimeout);
    } on Object {
      throw MarketDataException(L10n.current.marketErrorOffline);
    }
  }

  void close() => _client.close();

  // ================================================================ parser
  /// Valuta di quotazione normalizzata: i prezzi in centesimi (pence `GBp`,
  /// `GBX`, `ZAc`, `ILA`) vanno divisi per 100.
  static (String, double) normalizeCurrency(String? raw) {
    final c = (raw ?? '').trim();
    if (c.isEmpty) return ('EUR', 1);
    return switch (c) {
      'GBp' || 'GBX' => ('GBP', 100),
      'ZAc' => ('ZAR', 100),
      'ILA' => ('ILS', 100),
      _ => (c.toUpperCase(), 1),
    };
  }

  /// Quotazione dal JSON di `/v8/finance/chart` (null se manca il prezzo).
  static MarketQuote? parseChart(
    Map<String, dynamic> json, {
    required DateTime fetchedAt,
    String? requested,
  }) {
    final chart = json['chart'];
    if (chart is! Map) return null;
    final results = chart['result'];
    if (results is! List || results.isEmpty) return null;
    final first = results.first;
    if (first is! Map) return null;
    final meta = first['meta'];
    if (meta is! Map) return null;
    final rawPrice = meta['regularMarketPrice'];
    if (rawPrice is! num || rawPrice <= 0) return null;
    final (currency, divisor) = normalizeCurrency(meta['currency'] as String?);
    final previous = meta['chartPreviousClose'] ?? meta['previousClose'];
    final change = meta['regularMarketChangePercent'];
    final time = meta['regularMarketTime'];
    final instrumentType = meta['instrumentType'] as String?;
    return MarketQuote(
      symbol: PortfolioMath.quoteKey(
        (meta['symbol'] as String?) ?? requested ?? '',
      ),
      name: (meta['longName'] ?? meta['shortName']) as String?,
      currency: currency,
      price: rawPrice / divisor,
      previousClose: previous is num && previous > 0
          ? previous / divisor
          : null,
      changePercent: change is num ? change.toDouble() : null,
      marketState: marketStateFrom(meta, fetchedAt),
      exchange: (meta['fullExchangeName'] ?? meta['exchangeName']) as String?,
      instrumentType: instrumentType,
      quoteTime: time is num
          ? DateTime.fromMillisecondsSinceEpoch(time.toInt() * 1000)
          : null,
      fetchedAt: fetchedAt,
      source: 'yahoo',
    );
  }

  /// Stato della seduta dagli orari di `currentTradingPeriod`. Le crypto
  /// scambiano sempre; una seduta senza scambi da oltre 20 minuti (festivo
  /// di borsa) è considerata chiusa.
  static MarketState marketStateFrom(Map<dynamic, dynamic> meta, DateTime now) {
    final type = (meta['instrumentType'] as String?)?.toUpperCase();
    if (type == 'CRYPTOCURRENCY') return MarketState.open;
    final periods = meta['currentTradingPeriod'];
    if (periods is! Map) return MarketState.unknown;
    final seconds = now.millisecondsSinceEpoch ~/ 1000;

    (int, int)? range(String key) {
      final p = periods[key];
      if (p is! Map) return null;
      final start = p['start'];
      final end = p['end'];
      if (start is! num || end is! num || end <= start) return null;
      return (start.toInt(), end.toInt());
    }

    bool within((int, int)? r) =>
        r != null && seconds >= r.$1 && seconds < r.$2;

    final regular = range('regular');
    if (within(regular)) {
      final lastTrade = meta['regularMarketTime'];
      final traded = lastTrade is num && lastTrade >= regular!.$1;
      final justOpened = seconds - regular!.$1 < 20 * 60;
      return traded || justOpened ? MarketState.open : MarketState.closed;
    }
    if (within(range('pre'))) return MarketState.preMarket;
    if (within(range('post'))) return MarketState.afterHours;
    return MarketState.closed;
  }

  /// Risultati della ricerca Yahoo: solo strumenti investibili.
  static List<InstrumentSuggestion> parseSearch(Map<String, dynamic> json) {
    final quotes = json['quotes'];
    if (quotes is! List) return const [];
    const excluded = {'OPTION', 'FUTURE', 'INDEX', 'CURRENCY'};
    final result = <InstrumentSuggestion>[];
    for (final q in quotes) {
      if (q is! Map) continue;
      final symbol = q['symbol'];
      final quoteType = (q['quoteType'] as String?)?.toUpperCase();
      if (symbol is! String || symbol.isEmpty || excluded.contains(quoteType)) {
        continue;
      }
      result.add(
        InstrumentSuggestion(
          symbol: symbol,
          name:
              ((q['longname'] ?? q['shortname']) as String?)?.trim() ?? symbol,
          type: InstrumentType.fromYahoo(quoteType),
          exchange: (q['exchDisp'] ?? q['exchange']) as String?,
        ),
      );
    }
    return result;
  }

  /// Tassi di riferimento BCE (`1 EUR = rate valuta`) convertiti in euro per
  /// un'unità di valuta.
  static Map<String, double> parseEcbRates(String xml) {
    final result = <String, double>{};
    final pattern = RegExp(
      '''currency=['"]([A-Z]{3})['"]\\s+rate=['"]([0-9.]+)['"]''',
    );
    for (final m in pattern.allMatches(xml)) {
      final rate = double.tryParse(m.group(2)!);
      if (rate != null && rate > 0) result[m.group(1)!] = 1 / rate;
    }
    return result;
  }

  /// Quotazione crypto dalla risposta di CoinGecko `/simple/price`.
  static MarketQuote? parseCoinGecko(
    Map<String, dynamic> json, {
    required String coinId,
    required String symbol,
    required String vsCurrency,
    required DateTime fetchedAt,
  }) {
    final coin = json[coinId];
    if (coin is! Map) return null;
    final vs = vsCurrency.toLowerCase();
    final price = coin[vs];
    if (price is! num || price <= 0) return null;
    final change = coin['${vs}_24h_change'];
    final updated = coin['last_updated_at'];
    return MarketQuote(
      symbol: PortfolioMath.quoteKey(symbol),
      currency: vsCurrency.toUpperCase(),
      price: price.toDouble(),
      changePercent: change is num ? change.toDouble() : null,
      marketState: MarketState.open,
      instrumentType: 'CRYPTOCURRENCY',
      quoteTime: updated is num
          ? DateTime.fromMillisecondsSinceEpoch(updated.toInt() * 1000)
          : null,
      fetchedAt: fetchedAt,
      source: 'coingecko',
    );
  }
}
