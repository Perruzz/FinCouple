import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:fincouple/core/domain/ids.dart';
import 'package:fincouple/core/domain/macroarea.dart';
import 'package:fincouple/core/domain/portfolio.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/utils/dates.dart';
import 'package:fincouple/core/utils/money.dart';
import 'package:fincouple/core/utils/working_days.dart';
import 'package:fincouple/features/analytics/domain/analytics_engine.dart';
import 'package:fincouple/features/calendar_forecast/domain/forecast_engine.dart';
import 'package:fincouple/features/couple_sync/domain/ledger_engine.dart';
import 'package:fincouple/features/dashboard/domain/reminder_engine.dart';
import 'package:fincouple/features/goals_pac/domain/budget_engine.dart';
import 'package:fincouple/features/ocr_scanner/domain/receipt_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fixtures.dart';
import '../helpers/l10n.dart';

/// Test unitari completi per tutte le nuove funzionalità e correzioni v1.3.0.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('it_IT');
    await initializeDateFormatting('en_US');
  });
  setUp(() => useLanguage(L10n.italian));

  group('Soglie mensili, confronto MoM e Smart Insights', () {
    test('categoryBudgets rispetta privacy e calcola warning / superamento', () {
      final f = Fixture(now: DateTime(2026, 12, 15));
      final anna = f.account('Anna', owner: f.anna);
      final joint = f.account('Casa', joint: true);
      f.expense(
        joint,
        55000,
        on: DateTime(2026, 12, 5),
        shared: true,
        category: Macroarea.alimentari,
      );
      f.expense(
        joint,
        18000,
        on: DateTime(2026, 12, 8),
        shared: true,
        category: Macroarea.ristoranti,
      );
      f.expense(
        anna,
        9000,
        on: DateTime(2026, 12, 10),
        category: Macroarea.shopping,
      );

      final t0 = DateTime(2026, 12, 1);
      final budgets = [
        CategoryBudget(
          id: Ids.categoryBudget(f.couple.id, Macroarea.alimentari.name),
          coupleId: f.couple.id,
          category: Macroarea.alimentari.name,
          monthlyLimitCents: 50000,
          isPrivate: false,
          createdAt: t0,
          updatedAt: t0,
        ),
        CategoryBudget(
          id: Ids.categoryBudget(f.couple.id, Macroarea.ristoranti.name),
          coupleId: f.couple.id,
          category: Macroarea.ristoranti.name,
          monthlyLimitCents: 20000,
          isPrivate: false,
          createdAt: t0,
          updatedAt: t0,
        ),
        CategoryBudget(
          id: Ids.categoryBudget(
            f.couple.id,
            Macroarea.shopping.name,
            ownerId: f.anna,
          ),
          coupleId: f.couple.id,
          ownerId: f.anna,
          category: Macroarea.shopping.name,
          monthlyLimitCents: 10000,
          isPrivate: true,
          createdAt: t0,
          updatedAt: t0,
        ),
      ];

      final base = f.data(viewer: f.anna);
      final annaData = FinanceData(
        mode: base.mode,
        viewerId: f.anna,
        couple: base.couple,
        partners: base.partners,
        allAccounts: base.allAccounts,
        allTransactions: base.allTransactions,
        incomes: base.incomes,
        allRecurring: base.allRecurring,
        allScheduled: base.allScheduled,
        allGoals: base.allGoals,
        allReceipts: base.allReceipts,
        allWishlist: base.allWishlist,
        allCategoryBudgets: budgets,
        now: DateTime(2026, 12, 15),
      );
      final lucaData = FinanceData(
        mode: base.mode,
        viewerId: f.luca,
        couple: base.couple,
        partners: base.partners,
        allAccounts: base.allAccounts,
        allTransactions: base.allTransactions,
        incomes: base.incomes,
        allRecurring: base.allRecurring,
        allScheduled: base.allScheduled,
        allGoals: base.allGoals,
        allReceipts: base.allReceipts,
        allWishlist: base.allWishlist,
        allCategoryBudgets: budgets,
        now: DateTime(2026, 12, 15),
      );

      final coupleStatuses = AnalyticsEngine(
        annaData,
      ).categoryBudgets(DateTime(2026, 12), BudgetScope.couple);
      expect(coupleStatuses, hasLength(2));
      // Ordinati per ratio decrescente: alimentari (110%) poi ristoranti (90%).
      expect(coupleStatuses.first.macroarea, Macroarea.alimentari);
      expect(coupleStatuses.first.isExceeded, isTrue);
      expect(coupleStatuses.first.remainingCents, -5000);
      expect(coupleStatuses.last.macroarea, Macroarea.ristoranti);
      expect(coupleStatuses.last.isWarning, isTrue);

      // Anna vede la sua soglia privata; Luca no.
      expect(
        AnalyticsEngine(
          annaData,
        ).categoryBudgets(DateTime(2026, 12), BudgetScope.me),
        hasLength(1),
      );
      expect(
        AnalyticsEngine(
          lucaData,
        ).categoryBudgets(DateTime(2026, 12), BudgetScope.partner),
        isEmpty,
      );

      // ReminderEngine genera alert per soglie superate e vicine.
      final reminders = ReminderEngine(
        annaData,
        forecast: ForecastEngine(annaData),
        ledger: LedgerEngine.compute(annaData),
      ).current();
      final budgetAlerts = reminders
          .where((r) => r.kind == ReminderKind.budgetAlert)
          .toList();
      expect(budgetAlerts, hasLength(3));
      expect(
        budgetAlerts.where((r) => r.severity == ReminderSeverity.critical),
        hasLength(1),
      );
    });

    test('MonthlyComparison e SmartInsights rilevano picchi e variazione risparmio', () {
      final f = Fixture(now: DateTime(2026, 12, 20));
      final joint = f.account('Casa', joint: true);
      // 3 mesi precedenti con spese regolari e reddito 3.000 €.
      for (final m in [9, 10, 11]) {
        f.move(TxKind.income, joint, 300000, on: DateTime(2026, m, 27));
        f.expense(
          joint,
          40000,
          on: DateTime(2026, m, 10),
          shared: true,
          category: Macroarea.alimentari,
        );
      }
      // Dicembre: reddito 3.000 €, ma alimentari esplodono a 900 € (+125%).
      f.move(TxKind.income, joint, 300000, on: DateTime(2026, 12, 1));
      f.expense(
        joint,
        90000,
        on: DateTime(2026, 12, 10),
        shared: true,
        category: Macroarea.alimentari,
      );

      final engine = AnalyticsEngine(f.data());
      final comp = engine.comparison(DateTime(2026, 12), BudgetScope.couple);
      expect(comp.incomeDeltaRatio, 0);
      expect(comp.expensesDeltaRatio, closeTo(1.25, 0.001));
      expect(comp.savingsRateDeltaPp!, lessThan(-0.15));

      final insights = engine.insights(DateTime(2026, 12), BudgetScope.couple);
      expect(
        insights.any(
          (i) =>
              i.kind == InsightKind.categorySpike &&
              i.macroarea == Macroarea.alimentari,
        ),
        isTrue,
      );
      expect(
        insights.any((i) => i.kind == InsightKind.savingsRateDown),
        isTrue,
      );
    });

    test('RecurringSummary distingue fisse, abbonamenti e PAC automatici', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final joint = f.account('Casa', joint: true);
      final pac = f.account('PAC', owner: f.anna, type: AccountType.investment);
      f.salary(f.anna, 200000, account: joint);
      f.salary(f.luca, 200000, account: joint);
      f.rule('Affitto', joint, 100000, shared: true, category: Macroarea.casa);
      f.rule(
        'Netflix',
        joint,
        1599,
        shared: true,
        category: Macroarea.abbonamenti,
      );
      f.rule(
        'PAC ETF',
        joint,
        30000,
        kind: RecurringKind.transfer,
        to: pac,
      );

      final summary = AnalyticsEngine(f.data()).recurringSummary(
        BudgetScope.couple,
      );
      expect(summary.fixedMonthlyCents, 100000);
      expect(summary.subscriptionsMonthlyCents, 1599);
      expect(summary.autoInvestMonthlyCents, 30000);
      expect(summary.totalMonthlyCents, 131599);
      expect(summary.totalAnnualCents, 131599 * 12);
      expect(summary.activeCount, 3);
    });
  });

  group('Joint Account Monthly Funding', () {
    test('calcola fabbisogno mensile e residuo per partner dopo i bonifici', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Anna', owner: f.anna);
      final luca = f.account('Luca', owner: f.luca);
      final joint = f.account('Casa', joint: true);
      f.rule('Affitto', joint, 100000, shared: true);
      f.rule('Bollette', joint, 20000, shared: true);
      // Anna ha già versato 600 €, Luca 200 € su 600 € attesi ciascuno (50/50).
      f.move(
        TxKind.transfer,
        anna,
        60000,
        to: joint,
        on: DateTime(2026, 12, 2),
        partner: f.anna,
      );
      f.move(
        TxKind.transfer,
        luca,
        20000,
        to: joint,
        on: DateTime(2026, 12, 3),
        partner: f.luca,
      );

      final plan = LedgerEngine.jointFunding(f.data())!;
      expect(plan.monthlyNeeded, 120000);
      expect(plan.targetFor(f.anna), 60000);
      expect(plan.targetFor(f.luca), 60000);
      expect(plan.remainingFor(f.anna), 0);
      expect(plan.remainingFor(f.luca), 40000);
      expect(plan.totalRemaining, 40000);
      expect(plan.allCovered, isFalse);
    });

    test(
      'non conta due volte ricorrenze non fisse e include i mesi a zero spese nella media variabili',
      () {
        final f = Fixture(now: DateTime(2026, 12, 10));
        final joint = f.account('Casa', joint: true); // openingDate = 2026-01-01
        // Ricorrenza NON fissa da 50 €/mese sul cointestato + movimenti generati nei 3 mesi.
        final nonFixedRule = f.rule(
          'Pulizie',
          joint,
          5000,
          shared: true,
          fixed: false,
        );
        for (final m in [9, 10, 11]) {
          f.expense(
            joint,
            5000,
            on: DateTime(2026, m, 5),
            shared: true,
            fixed: false,
            recurringId: nonFixedRule.id,
          );
        }
        // Una sola spesa variabile da 300 € a novembre; settembre e ottobre = 0 €.
        // Su 3 mesi attivi (set, ott, nov) la media variabile è 300 / 3 = 100 €.
        f.expense(
          joint,
          30000,
          on: DateTime(2026, 11, 15),
          shared: true,
          fixed: false,
        );

        final plan = LedgerEngine.jointFunding(f.data())!;
        expect(plan.recurringPart, 5000);
        expect(plan.variablePart, 10000);
        expect(plan.monthlyNeeded, 15000);
      },
    );
  });

  group('PortfolioSummary: allocazione, esposizione valutaria e revertTrade', () {
    test('calcola slice di allocazione, valute e azzera PMC su revert totale', () {
      final t0 = DateTime(2026, 12, 1);
      final h1 = Holding(
        id: 'h1',
        coupleId: 'c',
        accountId: 'pac',
        symbol: 'VWCE.DE',
        name: 'VWCE',
        type: InstrumentType.etf,
        currency: 'EUR',
        quantity: 10,
        avgCost: 100,
        createdAt: t0,
        updatedAt: t0,
      );
      final h2 = Holding(
        id: 'h2',
        coupleId: 'c',
        accountId: 'pac',
        symbol: 'AAPL',
        name: 'Apple',
        type: InstrumentType.stock,
        currency: 'USD',
        quantity: 5,
        avgCost: 180,
        createdAt: t0,
        updatedAt: t0,
      );
      final quotes = {
        'VWCE.DE': MarketQuote(
          symbol: 'VWCE.DE',
          currency: 'EUR',
          price: 120,
          marketState: MarketState.open,
          fetchedAt: t0,
          source: 'test',
        ),
        'AAPL': MarketQuote(
          symbol: 'AAPL',
          currency: 'USD',
          price: 200,
          marketState: MarketState.open,
          fetchedAt: t0,
          source: 'test',
        ),
        'USDEUR=X': MarketQuote(
          symbol: 'USDEUR=X',
          currency: 'EUR',
          price: 0.9,
          marketState: MarketState.open,
          fetchedAt: t0,
          source: 'test',
        ),
      };

      // Liquidità 900 € + VWCE 1200 € + AAPL 900 € = 3000 €.
      final summary = PortfolioMath.summarize([h1, h2], quotes);
      expect(summary.valueCents, 210000);
      expect(summary.weightOf(summary.positions.first), closeTo(120000 / 210000, 0.001));
      final slices = summary.allocation(cashCents: 90000);
      expect(slices, hasLength(3));
      expect(
        slices.fold<double>(0, (s, a) => s + a.share),
        closeTo(1.0, 0.001),
      );
      expect(summary.currencyExposure.map((e) => e.currency), ['EUR', 'USD']);

      // Annullamento dell'unico acquisto: quantity torna 0 e avgCost viene azzerato.
      final buyTx = FinTransaction(
        id: 't-buy',
        coupleId: 'c',
        kind: TxKind.adjustment,
        amountCents: -100000,
        accountId: 'pac',
        partnerId: 'anna',
        occurredOn: t0,
        isShared: false,
        shareACents: 0,
        shareBCents: 0,
        isFixed: false,
        holdingId: 'h1',
        quantity: 10,
        createdAt: t0,
        updatedAt: t0,
      );
      final reverted = PortfolioMath.revertTrade(h1, buyTx);
      expect(reverted.quantity, 0);
      expect(reverted.avgCost, isNull);
    });
  });

  group('Correzioni motori, formattazione, calendario e OCR', () {
    test('BudgetEngine include spese fisse manuali senza doppio conteggio', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Anna', owner: f.anna);
      f.salary(f.anna, 200000, account: anna);
      f.expense(anna, 25000, on: DateTime(2026, 12, 4), fixed: true);
      f.expense(anna, 10000, on: DateTime(2026, 12, 5));

      final b = BudgetEngine(f.data()).compute(BudgetScope.me);
      expect(b.fixedCosts, 25000);
      expect(b.spentVariable, 10000);
    });

    test('ForecastEngine scala i giroconti ricorrenti da liquido a conto titoli', () {
      final f = Fixture(now: DateTime(2026, 12, 1));
      final anna = f.account('Anna', owner: f.anna, opening: 100000);
      final pac = f.account(
        'PAC',
        owner: f.anna,
        type: AccountType.investment,
        opening: 0,
      );
      f.rule(
        'PAC mensile',
        anna,
        30000,
        kind: RecurringKind.transfer,
        to: pac,
        day: 5,
      );
      final projection = ForecastEngine(
        f.data(),
      ).projection(LiquidityScopeKind.me, days: 10);
      expect(projection.first.prudential, 100000);
      expect(projection.last.prudential, 70000);
    });

    test('Money.parse arrotonda, Money.format evita -€ 0,00, Good Friday festivo', () {
      expect(Money.parse('12,345'), 1235);
      expect(Money.format(0), '€ 0,00');
      expect(Money.compact(-40), '€ 0');
      expect(Money.compact(99995000), '€ 1 Mln');
      // Pasqua 2026 = 5 aprile → Venerdì Santo = 3 aprile 2026.
      expect(WorkingDays.isHoliday(DateTime(2026, 4, 3)), isTrue);
      expect(
        Dates.monthsLeftUntil(DateTime(2027, 2, 15), from: DateTime(2026, 12, 1)),
        3,
      );
    });

    test('ReceiptParser: confini di parola, IVA inclusa, inglese e anti-barcode', () {
      final parsed = ReceiptParser.parse(
        'DOMENICA MERCATO ESPRESSO\n'
        'PANE AL FORNO 3,50\n'
        'TOTALE IVA INCLUSA 24,50\n'
        'APPLE PAY\n'
        '123456789012345678901234',
      );
      expect(parsed.totalCents, 2450);
      // "ESPRESSO" / "PANE AL FORNO" non devono ingannare i word boundary.
      expect(parsed.category, isNot(Macroarea.viaggi));

      final en = ReceiptParser.parse(
        'WHOLE FOODS MARKET\nDec 4, 2026\nTOTAL 18.90',
      );
      expect(en.totalCents, 1890);
      expect(en.date, DateTime(2026, 12, 4));
    });

    test('FinanceData nasconde al partner i versamenti su obiettivi privati', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final annaTra = f.account(
        'Anna',
        owner: f.anna,
        visibility: AccountVisibility.transparent,
      );
      final secretGoal = f.goal(
        'Sorpresa',
        50000,
        DateTime(2027, 6, 1),
        owner: f.anna,
        private: true,
      );
      f.move(
        TxKind.goalDeposit,
        annaTra,
        10000,
        goalId: secretGoal.id,
        on: DateTime(2026, 12, 5),
        partner: f.anna,
      );

      expect(f.data(viewer: f.anna).transactions, hasLength(1));
      expect(f.data(viewer: f.luca).transactions, isEmpty);
    });
  });
}
