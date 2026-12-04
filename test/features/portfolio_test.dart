import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/data/repositories/finance_repository.dart';
import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:fincouple/core/domain/portfolio.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/features/analytics/domain/analytics_engine.dart';
import 'package:fincouple/features/portfolio/application/portfolio_service.dart';
import 'package:fincouple/features/transactions/application/transaction_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fixtures.dart';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(
        AppDatabase(NativeDatabase.memory()),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Fotografia dei dati letti dal database (come fa l'app).
Future<FinanceData> _read(
  FinanceRepository repo,
  Fixture f, {
  DataMode mode = DataMode.local,
}) async => FinanceData(
  mode: mode,
  viewerId: f.anna,
  couple: f.couple,
  partners: f.partners,
  allAccounts: await repo.watchAccounts(f.coupleId).first,
  allTransactions: await repo.watchTransactions(f.coupleId).first,
  incomes: const [],
  allRecurring: const [],
  allScheduled: const [],
  allGoals: const [],
  allReceipts: const [],
  allWishlist: const [],
  allHoldings: await repo.watchHoldings(f.coupleId).first,
  quotes: f.quotes,
  now: f.now,
);

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('it_IT');
  });

  group('valorizzazione delle posizioni', () {
    test('ETF in euro: controvalore, plusvalenza e variazione di oggi', () {
      final f = Fixture();
      final acc = f.account(
        'Titoli',
        owner: f.anna,
        type: AccountType.investment,
      );
      final h = f.holding(acc, 'VWCE.DE', 12.4508, avgCost: 98.12);
      f.quote('VWCE.DE', 169.34, changePercent: -0.843);
      final v = PortfolioMath.value(h, f.quotes);
      expect(v.source, PriceSource.live);
      expect(v.valueCents, (12.4508 * 169.34 * 100).round());
      expect(v.costCents, (12.4508 * 98.12 * 100).round());
      expect(v.gainCents, v.valueCents - v.costCents!);
      expect(v.dayChangeCents, lessThan(0));
      expect(v.marketState, MarketState.open);
    });

    test('azione in dollari convertita in euro con il cambio in cache', () {
      final f = Fixture();
      final acc = f.account(
        'Titoli',
        owner: f.anna,
        type: AccountType.investment,
      );
      final h = f.holding(
        acc,
        'AAPL',
        4,
        avgCost: 162.30,
        type: InstrumentType.stock,
        currency: 'USD',
      );
      f.quote('AAPL', 346.85, currency: 'USD');
      // Senza cambio: si usa il prezzo di carico (mai i dollari come euro).
      final noFx = PortfolioMath.value(h, f.quotes);
      expect(noFx.fxMissing, isTrue);
      expect(noFx.source, PriceSource.cost);
      expect(noFx.valueCents, 64920);
      f.fx('USD', 0.9251);
      final v = PortfolioMath.value(h, f.quotes);
      expect(v.source, PriceSource.live);
      expect(v.nativePrice, 346.85);
      expect(v.unitPriceEur, closeTo(346.85 * 0.9251, 1e-9));
      expect(v.valueCents, (4 * 346.85 * 0.9251 * 100).round());
    });

    test('BTP: quantità nominale e prezzo in percentuale, prezzo manuale', () {
      final f = Fixture();
      final acc = f.account(
        'Titoli',
        owner: f.anna,
        type: AccountType.investment,
      );
      final btp = f.holding(
        acc,
        '',
        10000,
        avgCost: 97.80,
        manualPrice: 98.45,
        type: InstrumentType.bond,
      );
      final v = PortfolioMath.value(btp, f.quotes);
      expect(v.source, PriceSource.manual);
      expect(v.valueCents, 984500);
      expect(v.costCents, 978000);
      expect(v.gainCents, 6500);
    });

    test('riepilogo: totali, plusvalenza solo sulle posizioni con PMC', () {
      final f = Fixture();
      final acc = f.account(
        'Titoli',
        owner: f.anna,
        type: AccountType.investment,
      );
      f.holding(acc, 'VWCE.DE', 10, avgCost: 100);
      f.holding(acc, 'BTC-EUR', 0.01, type: InstrumentType.crypto);
      f.quote('VWCE.DE', 110, changePercent: 1, state: MarketState.closed);
      f.quote('BTC-EUR', 50000, changePercent: -2);
      final s = PortfolioMath.summarize(f.holdings, f.quotes);
      expect(s.valueCents, 110000 + 50000);
      expect(s.costCents, 100000);
      expect(s.gainCents, 10000);
      expect(s.gainRatio, closeTo(0.1, 1e-9));
      // Le crypto scambiano sempre: il portafoglio risulta "aperto".
      expect(s.marketState, MarketState.open);
      expect(s.positions.first.holding.symbol, 'VWCE.DE');
    });
  });

  group('compravendite e prezzo medio di carico', () {
    Holding base() => Holding(
      id: 'h',
      coupleId: 'c',
      accountId: 'a',
      symbol: 'VWCE.DE',
      name: 'VWCE',
      type: InstrumentType.etf,
      currency: 'EUR',
      quantity: 10,
      avgCost: 100,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    test('acquisto: media ponderata con le commissioni', () {
      final h = PortfolioMath.applyBuy(base(), 5, 60295);
      expect(h.quantity, 15);
      // (10 × 100 + 602,95) / 15
      expect(h.avgCost, closeTo(106.8633, 1e-4));
    });

    test('vendita: il PMC non cambia, la quantità sì', () {
      final h = PortfolioMath.applySell(base(), 2.5);
      expect(h.quantity, 7.5);
      expect(h.avgCost, 100);
      expect(PortfolioMath.realizedGainCents(base(), 2.5, 30000), 5000);
    });

    test('annullare e riapplicare un acquisto riporta la posizione', () {
      final trade = FinTransaction(
        id: 't',
        coupleId: 'c',
        kind: TxKind.adjustment,
        amountCents: -60295,
        accountId: 'a',
        partnerId: 'p',
        occurredOn: DateTime(2026, 12),
        isShared: false,
        shareACents: 0,
        shareBCents: 0,
        isFixed: false,
        holdingId: 'h',
        quantity: 5,
        createdAt: DateTime(2026, 12),
        updatedAt: DateTime(2026, 12),
      );
      final bought = PortfolioMath.applyBuy(base(), 5, 60295);
      final reverted = PortfolioMath.revertTrade(bought, trade);
      expect(reverted.quantity, 10);
      expect(reverted.avgCost, closeTo(100, 1e-9));
      final again = PortfolioMath.reapplyTrade(reverted, trade);
      expect(again.quantity, 15);
      expect(again.avgCost, closeTo(bought.avgCost!, 1e-9));
    });

    test('quote frazionarie senza derive in virgola mobile', () {
      var h = base().copyWith(quantity: 0.1, avgCost: 10);
      for (var i = 0; i < 9; i++) {
        h = PortfolioMath.applyBuy(h, 0.1, 100);
      }
      expect(h.quantity, 1.0);
    });
  });

  group('saldo del conto e privacy', () {
    Fixture setup() {
      final f = Fixture();
      final luca = f.account(
        'PAC Luca',
        owner: f.luca,
        type: AccountType.investment,
        visibility: AccountVisibility.balanceOnly,
        opening: 5000,
      );
      f.holding(luca, 'VWCE.DE', 10, avgCost: 100);
      f.quote('VWCE.DE', 120);
      return f;
    }

    test('saldo = liquidità + controvalore dei titoli', () {
      final f = setup();
      final data = f.data(viewer: f.luca);
      final acc = data.accounts.single;
      expect(data.cashBalanceOf(acc.id), 5000);
      expect(data.holdingsValueOf(acc.id), 120000);
      expect(data.balanceOf(acc.id), 125000);
      expect(data.holdingsOf(acc.id), hasLength(1));
    });

    test('"Solo saldo": il partner vede il totale ma non le posizioni', () {
      final f = setup();
      final data = f.data(viewer: f.anna);
      final acc = data.accounts.single;
      expect(data.accessFor(acc), AccountAccess.balanceOnly);
      expect(data.balanceOf(acc.id), 125000);
      expect(data.holdingsOf(acc.id), isEmpty);
      expect(data.holdings, isEmpty);
      expect(data.portfolioOf(acc.id).isEmpty, isTrue);
    });

    test('"Privato": niente conto, niente titoli, niente totale', () {
      final f = Fixture();
      final hidden = f.account(
        'Segreto',
        owner: f.luca,
        type: AccountType.investment,
        visibility: AccountVisibility.private,
      );
      f.holding(hidden, 'VWCE.DE', 10);
      f.quote('VWCE.DE', 120);
      final data = f.data(viewer: f.anna);
      expect(data.accounts, isEmpty);
      expect(data.holdingsValueOf(hidden.id), 0);
      expect(data.holdings, isEmpty);
    });

    test('cloud, "Solo saldo": vale il saldo pubblicato dal proprietario', () {
      final f = setup();
      f.accounts[0] = f.accounts[0].copyWith(balanceCacheCents: 130000);
      final data = f.data(viewer: f.anna, mode: DataMode.cloud);
      expect(data.balanceOf(f.accounts[0].id), 130000);
    });

    test('storico: quote possedute a fine mese al prezzo attuale', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final acc = f.account(
        'Titoli',
        owner: f.anna,
        type: AccountType.investment,
      );
      final h = f.holding(acc, 'VWCE.DE', 12, created: DateTime(2026, 1, 5));
      f.quote('VWCE.DE', 100);
      // Acquisto di 2 quote a novembre: a ottobre se ne avevano 10.
      f.transactions.add(
        FinTransaction(
          id: 'buy',
          coupleId: f.coupleId,
          kind: TxKind.adjustment,
          amountCents: -20000,
          accountId: acc.id,
          partnerId: f.anna,
          occurredOn: DateTime(2026, 11, 28),
          isShared: false,
          shareACents: 0,
          shareBCents: 0,
          isFixed: false,
          holdingId: h.id,
          quantity: 2,
          createdAt: DateTime(2026, 11, 28),
          updatedAt: DateTime(2026, 11, 28),
        ),
      );
      final data = f.data();
      expect(data.balanceAt(acc, DateTime(2026, 10, 31)), 100000);
      expect(data.balanceAt(acc, DateTime(2026, 11, 30)), -20000 + 120000);
      // Prima della posizione (registrata a gennaio) i titoli non contano.
      expect(data.balanceAt(acc, DateTime(2026, 1, 1)), 0);
    });
  });

  group('PortfolioService sul database', () {
    test(
      'nuovo strumento: il costo esce dalla liquidità, il totale resta',
      () async {
        final c = await _container();
        final repo = c.read(financeRepositoryProvider);
        final f = Fixture();
        final acc = f.account(
          'Titoli',
          owner: f.anna,
          type: AccountType.investment,
          opening: 300000,
        );
        await repo.saveAccount(acc);
        f.quote('VWCE.DE', 120);
        final before = await _read(repo, f);
        final holding = await c
            .read(portfolioServiceProvider)
            .addHolding(
              data: before,
              account: acc,
              draft: HoldingDraft(
                symbol: 'vwce.de',
                quantity: 10,
                avgCost: 100,
              ),
            );
        expect(holding.symbol, 'VWCE.DE');
        expect(holding.quantity, 10);
        expect(holding.avgCost, closeTo(100, 1e-9));
        final after = await _read(repo, f);
        expect(after.cashBalanceOf(acc.id), 300000 - 100000);
        expect(after.holdingsValueOf(acc.id), 120000);
        final trade = after.transactions.single;
        expect(trade.isBuy, isTrue);
        expect(trade.amountCents, -100000);

        // Senza scalare la liquidità la posizione si aggiunge al totale.
        final added = await c
            .read(portfolioServiceProvider)
            .addHolding(
              data: after,
              account: acc,
              draft: HoldingDraft(
                symbol: 'AAPL',
                quantity: 1,
                avgCost: 300,
                deductCash: false,
              ),
            );
        expect(added.quantity, 1);
        expect((await _read(repo, f)).transactions, hasLength(1));
      },
    );

    test(
      'acquisto con giroconto, vendita ed eliminazione con annulla',
      () async {
        final c = await _container();
        final repo = c.read(financeRepositoryProvider);
        final service = c.read(portfolioServiceProvider);
        final f = Fixture();
        final main = f.account('Conto', owner: f.anna, opening: 500000);
        final pac = f.account(
          'Titoli',
          owner: f.anna,
          type: AccountType.investment,
        );
        await repo.saveAccount(main);
        await repo.saveAccount(pac);
        f.quote('VWCE.DE', 100);
        final h = await service.addHolding(
          data: await _read(repo, f),
          account: pac,
          draft: HoldingDraft(
            symbol: 'VWCE.DE',
            quantity: 1,
            avgCost: 100,
            deductCash: false,
          ),
        );

        // PAC: 2 quote a € 100 + € 1 di commissioni, fondi dal conto corrente.
        await service.buy(
          data: await _read(repo, f),
          holding: h,
          quantity: 2,
          unitPrice: 100,
          feesCents: 100,
          fundingAccountId: main.id,
        );
        var data = await _read(repo, f);
        expect(data.cashBalanceOf(main.id), 500000 - 20100);
        expect(data.cashBalanceOf(pac.id), 0);
        var position = data.holdingsOf(pac.id).single;
        expect(position.quantity, 3);
        expect(position.avgCost, closeTo((100 + 201) / 3, 1e-9));
        // Il giroconto non è né entrata né uscita.
        final report = AnalyticsEngine(data).monthly(f.now, BudgetScope.couple);
        expect(report.income, 0);
        expect(report.expenses, 0);

        // Vendita di 1 quota a € 120 con € 1 di commissioni.
        await service.sell(
          data: data,
          holding: position,
          quantity: 1,
          unitPrice: 120,
          feesCents: 100,
        );
        data = await _read(repo, f);
        position = data.holdingsOf(pac.id).single;
        expect(position.quantity, 2);
        expect(data.cashBalanceOf(pac.id), 11900);
        final sale = data.transactions.firstWhere((t) => t.isSell);
        await expectLater(
          service.sell(
            data: data,
            holding: position,
            quantity: 5,
            unitPrice: 1,
          ),
          throwsArgumentError,
        );

        // Eliminare la vendita riporta la quota; "Annulla" la rivende.
        final txService = c.read(transactionServiceProvider);
        await txService.delete(sale, data: data);
        data = await _read(repo, f);
        expect(data.holdingsOf(pac.id).single.quantity, 3);
        expect(data.cashBalanceOf(pac.id), 0);
        await txService.restore(sale, data: data);
        data = await _read(repo, f);
        expect(data.holdingsOf(pac.id).single.quantity, 2);
      },
    );
  });
}
