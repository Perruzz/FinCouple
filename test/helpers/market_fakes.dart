import 'dart:io';

import 'package:fincouple/features/portfolio/application/market_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Risposta reale salvata in `test/fixtures/market` (Yahoo, BCE, CoinGecko).
String marketFixture(String name) =>
    File('test/fixtures/market/$name').readAsStringSync();

/// Fonti di mercato finte: rispondono con le fixture reali e contano le
/// richieste. Con [offline] o [rateLimited] simulano rete assente e HTTP 429.
class FakeMarket {
  FakeMarket({
    this.offline = false,
    this.rateLimited = false,
    this.yahooDown = false,
  });

  bool offline;
  bool rateLimited;

  /// Yahoo risponde 503 (si passa ai fallback BCE / CoinGecko).
  bool yahooDown;
  final requests = <Uri>[];

  static const _charts = {
    'VWCE.DE': 'chart_vwce_de.json',
    'AAPL': 'chart_aapl.json',
    'BTC-EUR': 'chart_btc_eur.json',
    'USDEUR=X': 'chart_usdeur.json',
    'ISF.L': 'chart_isf_l.json',
  };

  late final http.Client client = MockClient((request) async {
    requests.add(request.url);
    if (offline) throw http.ClientException('offline', request.url);
    if (rateLimited) return http.Response('Too Many Requests', 429);
    final url = request.url;
    if (url.host.endsWith('finance.yahoo.com') && yahooDown) {
      return http.Response('Service Unavailable', 503);
    }
    if (url.host.endsWith('finance.yahoo.com')) {
      if (url.path.startsWith('/v1/finance/search')) {
        return _json(marketFixture('search_vwce.json'));
      }
      if (url.path.startsWith('/v8/finance/chart/')) {
        final symbol = Uri.decodeComponent(url.pathSegments.last);
        final file = _charts[symbol];
        if (file == null) {
          return http.Response('{"chart":{"result":null,"error":{}}}', 404);
        }
        return _json(marketFixture(file));
      }
    }
    if (url.host == 'www.ecb.europa.eu') {
      return http.Response(marketFixture('ecb_daily.xml'), 200);
    }
    if (url.host == 'api.coingecko.com') {
      return _json(marketFixture('coingecko_simple.json'));
    }
    return http.Response('not found', 404);
  });

  static http.Response _json(String body) => http.Response(
    body,
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  /// Richieste verso un host (es. `finance.yahoo.com`).
  int requestsTo(String host) =>
      requests.where((u) => u.host.contains(host)).length;
}

/// Override per avviare l'app nei test senza chiamate di rete reali.
List<Override> marketOverrides(FakeMarket market) => [
  marketHttpClientProvider.overrideWithValue(market.client),
];
