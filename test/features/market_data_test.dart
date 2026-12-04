import 'dart:convert';

import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/features/portfolio/data/market_price_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/market_fakes.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(marketFixture(name)) as Map<String, dynamic>;

DateTime _utc(int seconds) =>
    DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

void main() {
  group('parser Yahoo Finance (risposte reali)', () {
    // Seduta XETRA di VWCE: regular 1796371200–1796401800.
    test('ETF in euro: prezzo, chiusura precedente, variazione e borsa', () {
      final q = MarketPriceService.parseChart(
        _json('chart_vwce_de.json'),
        fetchedAt: _utc(1796380000),
      )!;
      expect(q.symbol, 'VWCE.DE');
      expect(q.currency, 'EUR');
      expect(q.price, 169.34);
      expect(q.previousClose, 170.78);
      expect(q.dayChangePercent, closeTo(-0.843, 0.001));
      expect(q.exchange, 'XETRA');
      expect(q.instrumentType, 'ETF');
      expect(q.marketState, MarketState.open);
      expect(q.name, contains('Vanguard FTSE All-World'));
    });

    test('stato del mercato dagli orari della seduta', () {
      final json = _json('chart_vwce_de.json');
      MarketState at(int seconds) => MarketPriceService.parseChart(
        json,
        fetchedAt: _utc(seconds),
      )!.marketState;
      expect(at(1796364000 + 60), MarketState.preMarket);
      expect(at(1796401800 + 60), MarketState.afterHours);
      expect(at(1796412600 + 3600), MarketState.closed);
      expect(at(1796300000), MarketState.closed);
    });

    test('azione in dollari e crypto aperta 24/7', () {
      final aapl = MarketPriceService.parseChart(
        _json('chart_aapl.json'),
        fetchedAt: _utc(1796380000),
      )!;
      expect(aapl.currency, 'USD');
      expect(aapl.price, 346.85);
      expect(aapl.dayChangePercent, closeTo(-1.168, 0.001));

      final btc = MarketPriceService.parseChart(
        _json('chart_btc_eur.json'),
        fetchedAt: _utc(1700000000),
      )!;
      expect(btc.marketState, MarketState.open);
      expect(btc.instrumentType, 'CRYPTOCURRENCY');
    });

    test('quotazioni in pence (GBp) normalizzate in sterline', () {
      final q = MarketPriceService.parseChart(
        _json('chart_isf_l.json'),
        fetchedAt: _utc(1796380000),
      )!;
      expect(q.currency, 'GBP');
      expect(q.price, closeTo(10.718, 0.0001));
      expect(q.previousClose, closeTo(10.672, 0.0001));
      expect(MarketPriceService.normalizeCurrency('ZAc'), ('ZAR', 100));
      expect(MarketPriceService.normalizeCurrency('usd'), ('USD', 1));
    });

    test('risposte senza prezzo o malformate: nessuna quotazione', () {
      final now = DateTime(2026, 12, 4);
      expect(MarketPriceService.parseChart({}, fetchedAt: now), isNull);
      expect(
        MarketPriceService.parseChart({
          'chart': {
            'result': null,
            'error': {'code': 'Not Found'},
          },
        }, fetchedAt: now),
        isNull,
      );
      expect(
        MarketPriceService.parseChart({
          'chart': {
            'result': [
              {
                'meta': {'symbol': 'X', 'regularMarketPrice': 0},
              },
            ],
          },
        }, fetchedAt: now),
        isNull,
      );
    });

    test('ricerca: ETF trovati per nome o ISIN, niente indici o valute', () {
      final results = MarketPriceService.parseSearch(_json('search_vwce.json'));
      expect(results.first.symbol, 'VWCE.DE');
      expect(results.first.type, InstrumentType.etf);
      expect(results.first.exchange, 'XETRA');
      expect(results.map((r) => r.symbol), contains('VWCE.MI'));
      final filtered = MarketPriceService.parseSearch({
        'quotes': [
          {'symbol': '^GSPC', 'quoteType': 'INDEX'},
          {'symbol': 'EURUSD=X', 'quoteType': 'CURRENCY'},
          {'symbol': 'AAPL', 'quoteType': 'EQUITY', 'shortname': 'Apple'},
        ],
      });
      expect(filtered.single.symbol, 'AAPL');
      expect(filtered.single.type, InstrumentType.stock);
    });
  });

  group('fallback BCE e CoinGecko', () {
    test('tassi BCE: euro per un\'unità di valuta', () {
      final rates = MarketPriceService.parseEcbRates(
        marketFixture('ecb_daily.xml'),
      );
      expect(rates['USD'], closeTo(1 / 1.0827, 1e-9));
      expect(rates['GBP'], closeTo(1 / 0.834, 1e-9));
      expect(rates.containsKey('EUR'), isFalse);
    });

    test('CoinGecko: prezzo e variazione 24h', () {
      final q = MarketPriceService.parseCoinGecko(
        _json('coingecko_simple.json'),
        coinId: 'bitcoin',
        symbol: 'btc-eur',
        vsCurrency: 'EUR',
        fetchedAt: DateTime(2026, 12, 4),
      )!;
      expect(q.symbol, 'BTC-EUR');
      expect(q.price, 47078);
      expect(q.dayChangePercent, closeTo(-8.314, 0.001));
      expect(q.source, 'coingecko');
    });
  });

  group('MarketPriceService', () {
    test('quotazioni e cambi dalle fonti, User-Agent dell\'app', () async {
      final market = FakeMarket();
      final service = MarketPriceService(client: market.client);
      final q = await service.fetchQuote('vwce.de');
      expect(q.symbol, 'VWCE.DE');
      final fx = await service.fetchFxRates(['USD', 'EUR']);
      expect(fx.keys, ['USD']);
      expect(fx['USD']!.symbol, MarketQuote.fxSymbol('USD'));
      expect(fx['USD']!.price, closeTo(0.9251, 1e-9));
      expect(market.requests.every((u) => u.scheme == 'https'), isTrue);
    });

    test(
      'Yahoo non disponibile: cambi dalla BCE, crypto da CoinGecko',
      () async {
        final market = FakeMarket(yahooDown: true);
        final service = MarketPriceService(client: market.client);
        final fx = await service.fetchFxRates(['USD']);
        expect(fx['USD']!.source, 'ecb');
        expect(fx['USD']!.price, closeTo(1 / 1.0827, 1e-9));
        final btc = await service.fetchQuote(
          'BTC-EUR',
          type: InstrumentType.crypto,
        );
        expect(btc.source, 'coingecko');
        // Errore di rete: si prova anche l'host gemello query2.
        expect(market.requestsTo('query2.finance.yahoo.com'), greaterThan(0));
        await expectLater(
          service.fetchQuote('VWCE.DE'),
          throwsA(isA<MarketDataException>()),
        );
      },
    );

    test(
      'HTTP 429: nessun nuovo tentativo, errore "troppe richieste"',
      () async {
        final market = FakeMarket(rateLimited: true);
        final service = MarketPriceService(client: market.client);
        await expectLater(
          service.fetchQuote('VWCE.DE'),
          throwsA(
            isA<MarketDataException>().having(
              (e) => e.rateLimited,
              'rate',
              true,
            ),
          ),
        );
        expect(market.requests, hasLength(1));
      },
    );

    test('offline: ricerca in errore, nessuna eccezione non gestita', () async {
      final service = MarketPriceService(
        client: FakeMarket(offline: true).client,
      );
      await expectLater(
        service.search('VWCE'),
        throwsA(isA<MarketDataException>()),
      );
      expect(await service.search('V'), isEmpty);
    });
  });
}
