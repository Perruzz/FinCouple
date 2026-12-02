import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/features/calendar_forecast/domain/forecast_engine.dart';
import 'package:fincouple/features/couple_sync/domain/ledger_engine.dart';
import 'package:fincouple/features/goals_pac/domain/budget_engine.dart';
import 'package:fincouple/features/goals_pac/domain/goal_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fixtures.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));

  group('Reverse budgeting', () {
    test('entrate − fisse − obiettivi − programmate = budget libero', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Conto Anna', owner: f.anna, opening: 300000);
      final luca = f.account('Conto Luca', owner: f.luca, opening: 300000);
      final joint = f.account('Casa', joint: true, opening: 100000);
      f.salary(f.anna, 200000, account: anna);
      f.salary(f.luca, 200000, account: luca);
      f.rule('Affitto', joint, 100000, shared: true);
      f.rule('Palestra', anna, 5000);
      // Obiettivo di coppia: 12.000 € in 12 mesi (dic 2026 → nov 2027) = 1.000 €/mese.
      f.goal('Auto', 1200000, DateTime(2027, 11, 30));
      // Spesa certa a gennaio (2 mesi di accantonamento: 300 € / 2).
      f.planned('Bollo', DateTime(2027, 1, 20), amount: 30000, account: anna);
      // Spese variabili del mese.
      f.expense(anna, 12000, on: DateTime(2026, 12, 5));
      f.expense(joint, 8000, on: DateTime(2026, 12, 6), shared: true);

      final data = f.data(viewer: f.anna);
      final couple = BudgetEngine(data).compute(BudgetScope.couple);
      expect(couple.income, 400000);
      expect(couple.fixedCosts, 105000);
      expect(couple.goalsProvision, 100000);
      expect(couple.scheduledProvision, 15000);
      expect(couple.safeToSpendMonth, 400000 - 105000 - 100000 - 15000);
      expect(couple.spentVariable, 20000);
      expect(couple.remainingMonth, 180000 - 20000);
      expect(couple.daysLeft, 22);
      expect(couple.safeToSpendToday, 160000 ~/ 22);

      final me = BudgetEngine(data).compute(BudgetScope.me);
      // Anna: metà affitto (50/50), palestra, metà obiettivo, tutto il bollo.
      expect(me.fixedCosts, 50000 + 5000);
      expect(me.goalsProvision, 50000);
      expect(me.scheduledProvision, 15000);
      expect(me.spentVariable, 12000 + 4000);
    });

    test('capacità PAC al netto della spesa attesa e del cuscinetto', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Conto Anna', owner: f.anna, opening: 300000);
      f.salary(f.anna, 200000, account: anna);
      for (var m = 9; m <= 11; m++) {
        f.expense(anna, 60000, on: DateTime(2026, m, 15));
      }
      final b = BudgetEngine(f.data()).compute(BudgetScope.me);
      expect(b.expectedVariable, 60000);
      // (2.000 − 600) × 90% = 1.260 €
      expect(b.pacCapacity, 126000);
    });

    test('le spese programmate convertite non sono "variabili"', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Conto Anna', owner: f.anna, opening: 300000);
      f.expense(anna, 50000, on: DateTime(2026, 12, 3), scheduledId: 'sched-x');
      final b = BudgetEngine(f.data()).compute(BudgetScope.me);
      expect(b.spentVariable, 0);
      expect(b.scheduledProvision, 50000);
    });
  });

  group('Ledger "chi deve cosa"', () {
    test('spese condivise da conti personali e pareggi', () {
      final f = Fixture();
      final anna = f.account('Conto Anna', owner: f.anna);
      final luca = f.account('Conto Luca', owner: f.luca);
      final joint = f.account('Casa', joint: true);
      f.expense(
        anna,
        10000,
        shared: true,
        on: DateTime(2026, 12, 1),
      ); // Luca deve 50
      f.expense(
        luca,
        4000,
        shared: true,
        on: DateTime(2026, 12, 2),
      ); // Anna deve 20
      f.expense(
        joint,
        30000,
        shared: true,
        on: DateTime(2026, 12, 3),
      ); // nessun debito

      var ledger = LedgerEngine.compute(f.data());
      expect(ledger.balanceA, 3000);
      expect(ledger.debtor?.id, f.luca);
      expect(ledger.creditor?.id, f.anna);
      expect(ledger.amount, 3000);
      expect(ledger.sharedThisMonth, 44000);

      f.move(
        TxKind.settlement,
        luca,
        3000,
        to: anna,
        on: DateTime(2026, 12, 4),
        partner: f.luca,
      );
      ledger = LedgerEngine.compute(f.data());
      expect(ledger.isSettled, isTrue);
    });
  });

  group('Ricorrenze e previsioni', () {
    test('occorrenze mensili, trimestrali e settimanali', () {
      final f = Fixture();
      final acc = f.account('Conto', owner: f.anna);
      final monthly = f.rule(
        'Affitto',
        acc,
        1000,
        day: 31,
        start: DateTime(2026, 1, 31),
      );
      expect(
        monthly.occurrencesBetween(DateTime(2026, 2, 1), DateTime(2026, 4, 30)),
        [DateTime(2026, 2, 28), DateTime(2026, 3, 31), DateTime(2026, 4, 30)],
      );
      final quarterly = f.rule(
        'Assicurazione',
        acc,
        1000,
        day: 15,
        frequency: Frequency.quarterly,
        start: DateTime(2026, 1, 15),
      );
      expect(
        quarterly.occurrencesBetween(
          DateTime(2026, 11, 1),
          DateTime(2027, 2, 28),
        ),
        [DateTime(2027, 1, 15)],
      );
      final weekly = f.rule(
        'Spesa',
        acc,
        1000,
        frequency: Frequency.weekly,
        start: DateTime(2026, 12, 1),
      );
      expect(
        weekly.occurrencesBetween(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 20),
        ),
        [DateTime(2026, 12, 8), DateTime(2026, 12, 15)],
      );
      expect(quarterly.monthlyEquivalentCents, 333);
    });

    test('liquidità reale = saldo − spese imminenti (stima prudenziale)', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final joint = f.account('Casa', joint: true, opening: 120000);
      f.account('Conto Anna', owner: f.anna, opening: 50000);
      f.rule('Affitto', joint, 95000, day: 1, shared: true);
      f.planned(
        'Viaggio',
        DateTime(2026, 12, 20),
        min: 10000,
        max: 30000,
        account: joint,
        shared: true,
      );
      final indicators = ForecastEngine(f.data())
          .liquidityIndicators(horizonDays: 30);
      final jointIndicator = indicators.firstWhere(
        (i) => i.kind == LiquidityScopeKind.joint,
      );
      expect(jointIndicator.balance, 120000);
      expect(jointIndicator.upcoming, 95000 + 30000);
      expect(jointIndicator.upcomingOptimistic, 95000 + 10000);
      expect(jointIndicator.available, -5000);
      expect(jointIndicator.level, LiquidityLevel.danger);
    });

    test('la proiezione include stipendi e spese', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Conto Anna', owner: f.anna, opening: 100000);
      f.salary(f.anna, 200000, account: anna, payDay: 27);
      f.rule('Palestra', anna, 5000, day: 15);
      final points = ForecastEngine(f.data())
          .projection(LiquidityScopeKind.me, days: 30);
      expect(points.first.prudential, 100000);
      expect(
        points.firstWhere((p) => p.date == DateTime(2026, 12, 15)).prudential,
        95000,
      );
      expect(
        points.firstWhere((p) => p.date == DateTime(2026, 12, 27)).prudential,
        295000,
      );
    });
  });

  group('Obiettivi e simulatore What-If', () {
    test('quota necessaria, stato e anticipo', () {
      final f = Fixture(now: DateTime(2026, 12, 2));
      final car = f.goal(
        'Auto',
        1600000,
        DateTime(2027, 12, 31),
        initial: 620000,
      );
      final saved = f.data().savedFor(car);
      // 9.800 € in 13 mesi → 754 €/mese (arrotondato per eccesso)
      expect(GoalMath.requiredMonthly(car, saved, now: f.now), 75385);
      expect(GoalMath.health(car, saved, now: f.now), GoalHealth.onTrack);

      final result = WhatIfSimulator.simulate(
        goal: car,
        saved: saved,
        deltaMonthly: 15000,
        pacCapacity: 40000,
        now: f.now,
      );
      expect(result.baseMonths, 13);
      expect(result.newMonths, 11);
      expect(result.monthsGained, 2);
      expect(result.newPac, 25000);
      expect(result.meetsDeadline, isTrue);
    });

    test('obiettivo in ritardo con quota personalizzata bassa', () {
      final f = Fixture(now: DateTime(2026, 12, 2));
      final g = f.goal('Casa', 1000000, DateTime(2027, 6, 30), plan: 10000);
      expect(GoalMath.health(g, 0, now: f.now), GoalHealth.behind);
    });
  });
}
