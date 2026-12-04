import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/portfolio.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../data/market_price_service.dart';

part 'market_providers.g.dart';

/// Client HTTP delle quotazioni (nei test viene sostituito da un finto).
@Riverpod(keepAlive: true)
http.Client marketHttpClient(Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
}

@Riverpod(keepAlive: true)
MarketPriceService marketPriceService(Ref ref) =>
    MarketPriceService(client: ref.watch(marketHttpClientProvider));

/// Esito dell'ultimo aggiornamento delle quotazioni.
enum MarketRefreshIssue { none, offline, rateLimited }

@immutable
class MarketRefreshState {
  const MarketRefreshState({
    this.refreshing = false,
    this.lastRefresh,
    this.issue = MarketRefreshIssue.none,
    this.cooldownUntil,
  });

  final bool refreshing;
  final DateTime? lastRefresh;
  final MarketRefreshIssue issue;

  /// Dopo un 429 si aspetta fino a quest'ora prima di riprovare.
  final DateTime? cooldownUntil;

  MarketRefreshState copyWith({
    bool? refreshing,
    DateTime? lastRefresh,
    MarketRefreshIssue? issue,
    Object? cooldownUntil = _keep,
  }) => MarketRefreshState(
    refreshing: refreshing ?? this.refreshing,
    lastRefresh: lastRefresh ?? this.lastRefresh,
    issue: issue ?? this.issue,
    cooldownUntil: identical(cooldownUntil, _keep)
        ? this.cooldownUntil
        : cooldownUntil as DateTime?,
  );

  static const _keep = Object();
}

/// Aggiorna la cache delle quotazioni: all'apertura dell'app e del Conto
/// Titoli, con il pull-to-refresh e con un polling leggero mentre il
/// portafoglio è aperto. I prezzi restano in cache quando si è offline.
@Riverpod(keepAlive: true)
class MarketQuotesController extends _$MarketQuotesController {
  /// Intervallo minimo tra due aggiornamenti automatici.
  static const minInterval = Duration(seconds: 45);

  /// Pausa dopo un "troppe richieste" (HTTP 429).
  static const cooldown = Duration(minutes: 5);

  /// Oltre questa età le quotazioni vengono riaggiornate all'avvio.
  static const staleAfter = Duration(minutes: 15);

  static const _parallelRequests = 4;

  @override
  MarketRefreshState build() => const MarketRefreshState();

  /// Vero se ci sono strumenti quotati visibili con prezzi assenti o vecchi.
  bool needsRefresh({DateTime? now}) {
    final data = ref.read(financeDataOrNullProvider);
    if (data == null) return false;
    final symbols = _symbols(data.holdings);
    if (symbols.isEmpty) return false;
    final at = now ?? DateTime.now();
    return symbols.keys.any((s) {
      final q = data.quotes[s];
      return q == null || q.isOlderThan(staleAfter, now: at);
    });
  }

  /// Aggiorna le quotazioni degli strumenti visibili presenti sul telefono.
  /// Restituisce false se non è stato possibile scaricare nulla.
  Future<bool> refresh({bool force = false}) async {
    final data = ref.read(financeDataOrNullProvider);
    if (data == null || state.refreshing) return false;
    final now = DateTime.now();
    final symbols = _symbols(data.holdings);
    if (symbols.isEmpty) return true;
    final cooldownUntil = state.cooldownUntil;
    if (cooldownUntil != null && now.isBefore(cooldownUntil)) return false;
    final last = state.lastRefresh;
    if (!force && last != null && now.difference(last) < minInterval) {
      return true;
    }

    state = state.copyWith(refreshing: true);
    final service = ref.read(marketPriceServiceProvider);
    final fetched = <MarketQuote>[];
    var failures = 0;
    var rateLimited = false;
    final queue = symbols.entries.toList();

    Future<void> worker() async {
      while (queue.isNotEmpty && !rateLimited) {
        final entry = queue.removeLast();
        try {
          fetched.add(await service.fetchQuote(entry.key, type: entry.value));
        } on MarketDataException catch (e) {
          failures++;
          if (e.rateLimited) rateLimited = true;
        }
      }
    }

    try {
      await Future.wait([for (var i = 0; i < _parallelRequests; i++) worker()]);
      final currencies = <String>{
        for (final q in fetched) q.currency,
        for (final h in data.holdings)
          if (h.deletedAt == null && h.hasTicker) h.currency.toUpperCase(),
      }..remove('EUR');
      // Anche in caso di 429 su Yahoo, i cambi BCE restano interrogabili.
      final fx = currencies.isEmpty
          ? const <String, MarketQuote>{}
          : await service.fetchFxRates(currencies, skipYahoo: rateLimited);
      await ref.read(financeRepositoryProvider).saveQuotes([
        ...fetched,
        ...fx.values,
      ]);
    } finally {
      final ok = fetched.isNotEmpty || failures == 0;
      state = MarketRefreshState(
        lastRefresh: ok ? DateTime.now() : state.lastRefresh,
        issue: rateLimited
            ? MarketRefreshIssue.rateLimited
            : (fetched.isEmpty && failures > 0
                  ? MarketRefreshIssue.offline
                  : MarketRefreshIssue.none),
        cooldownUntil: rateLimited ? DateTime.now().add(cooldown) : null,
      );
    }
    return fetched.isNotEmpty;
  }

  /// Aggiorna solo se i prezzi in cache sono vecchi (avvio e ripresa app).
  Future<void> refreshIfStale() async {
    if (needsRefresh()) await refresh();
  }

  static Map<String, InstrumentType> _symbols(Iterable<Holding> holdings) => {
    for (final h in holdings)
      if (h.deletedAt == null && h.hasTicker && h.quantity > PortfolioMath.epsilon)
        PortfolioMath.quoteKey(h.symbol): h.type,
  };
}

/// Ricerca degli strumenti per l'autocomplete (vuota sotto i 2 caratteri).
@riverpod
Future<List<InstrumentSuggestion>> instrumentSearch(
  Ref ref,
  String query,
) async {
  final q = query.trim();
  if (q.length < 2) return const [];
  // Piccola attesa: le lettere digitate in rapida successione annullano la
  // ricerca precedente (il provider viene ricreato) senza chiamate inutili.
  var disposed = false;
  ref.onDispose(() => disposed = true);
  await Future<void>.delayed(const Duration(milliseconds: 350));
  if (disposed) return const [];
  return ref.read(marketPriceServiceProvider).search(q);
}
