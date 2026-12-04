import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/data/repositories/finance_repository.dart';
import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/ids.dart';
import 'package:fincouple/core/domain/macroarea.dart';
import 'package:fincouple/core/domain/split_calculator.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/features/goals_pac/domain/budget_engine.dart';
import 'package:fincouple/features/transactions/application/transaction_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  group('stipendi a zero: nessuna divisione per zero', () {
    test('ripartizione proporzionale', () {
      expect(SplitCalculator.proportionalRatioABp(0, 0), 5000);
      expect(SplitCalculator.proportionalRatioABp(0, 200000), 0);
      expect(SplitCalculator.proportionalRatioABp(200000, 0), 10000);
      expect(SplitCalculator.split(1001, 0).b, 1001);
    });

    test('budget e capacità PAC senza entrate', () {
      final f = Fixture();
      final joint = f.account('Casa', joint: true, opening: 50000);
      f
        ..rule('Affitto', joint, 90000, shared: true)
        ..expense(joint, 4000, on: f.now, shared: true);
      final data = f.data();
      for (final scope in BudgetScope.values) {
        final b = BudgetEngine(data).compute(scope);
        expect(b.income, 0);
        expect(b.safeToSpendToday, 0);
        expect(b.pacCapacity, 0);
        expect(b.plannedSavingsRate, 0);
        expect(b.spentRatio.isFinite, isTrue);
      }
      expect(data.proportionalRatioABp, 5000);
    });
  });

  group('scadenze a fine mese (28/30/31)', () {
    test('una ricorrenza il 31 cade sull\'ultimo giorno del mese', () {
      final f = Fixture();
      final acc = f.account('Conto', owner: f.anna);
      final rule = f.rule(
        'Mutuo',
        acc,
        50000,
        day: 31,
        start: DateTime(2026, 1, 31),
      );
      expect(rule.occurrencesBetween(DateTime(2026), DateTime(2026, 5, 31)), [
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
        DateTime(2026, 4, 30),
        DateTime(2026, 5, 31),
      ]);
    });

    test('lo stipendio del 31 cade a fine febbraio, anticipato se nel weekend', () async {
      final c = await _container();
      final repo = c.read(financeRepositoryProvider);
      final f = Fixture();
      final acc = f.account('Conto', owner: f.anna);
      final salary = f.salary(f.anna, 200000, payDay: 31, account: acc);
      final posted = await repo.postDueOccurrences(
        rules: const [],
        incomes: [salary.copyWith(validFrom: DateTime(2026, 1, 1))],
        coupleId: f.coupleId,
        fallbackPartnerId: f.anna,
        accounts: {acc.id: acc},
        shareA: (amount, mode, ratio) => amount ~/ 2,
        now: DateTime(2026, 3, 1),
      );
      expect(posted, greaterThanOrEqualTo(2));
      final txs = await repo.watchTransactions(f.coupleId).first;
      final dates = txs.map((t) => t.occurredOn).toSet();
      // 31/01/2026 e 28/02/2026 sono sabati: accredito il venerdì prima.
      expect(dates, containsAll([DateTime(2026, 1, 30), DateTime(2026, 2, 27)]));
      // L'id resta quello del giorno di paga (niente doppioni con le
      // registrazioni fatte dalle versioni precedenti dell'app).
      expect(
        txs.map((t) => t.id),
        containsAll([
          Ids.incomeOccurrence(salary.seriesId, DateTime(2026, 1, 31)),
          Ids.incomeOccurrence(salary.seriesId, DateTime(2026, 2, 28)),
        ]),
      );
      // Rieseguire la registrazione non crea duplicati (id deterministici).
      final again = await repo.postDueOccurrences(
        rules: const [],
        incomes: [salary.copyWith(validFrom: DateTime(2026, 1, 1))],
        coupleId: f.coupleId,
        fallbackPartnerId: f.anna,
        accounts: {acc.id: acc},
        shareA: (amount, mode, ratio) => amount ~/ 2,
        now: DateTime(2026, 3, 1),
      );
      expect(again, 0);
    });
  });

  group('modifica di una spesa condivisa: quote congelate', () {
    FinTransaction shared(SplitMode mode, int amount, int shareA) {
      final f = Fixture();
      final acc = f.account('Conto', owner: f.anna);
      return f
          .expense(acc, amount, shared: true, shareA: shareA)
          .copyWith(splitMode: mode);
    }

    test('nota o data cambiate: stesse quote di allora', () {
      final draft = TransactionDraft.fromTransaction(
        shared(SplitMode.proportional, 10000, 4568),
      )..note = 'Corretta la nota';
      expect(draft.frozenShareA(), 4568);
    });

    test('importo cambiato: stessa percentuale di allora', () {
      final draft = TransactionDraft.fromTransaction(
        shared(SplitMode.proportional, 10000, 4568),
      )..amountCents = 20000;
      expect(draft.frozenShareA(), 9136);
    });

    test('regola cambiata dall\'utente: nuovo calcolo', () {
      final draft = TransactionDraft.fromTransaction(
        shared(SplitMode.proportional, 10000, 4568),
      )..splitMode = SplitMode.equal;
      expect(draft.frozenShareA(), isNull);
    });

    test('percentuale personalizzata precompilata con quella di allora', () {
      final draft = TransactionDraft.fromTransaction(
        shared(SplitMode.custom, 10000, 7000),
      );
      expect(draft.customRatioBp, 7000);
      expect(draft.frozenShareA(), 7000);
      draft.customRatioBp = 5000;
      expect(draft.frozenShareA(), isNull);
    });
  });

  group('eliminazioni coerenti', () {
    test('eliminare la spesa reale riporta la programmata in previsione', () async {
      final c = await _container();
      final repo = c.read(financeRepositoryProvider);
      final service = c.read(transactionServiceProvider);
      final f = Fixture();
      final acc = f.account('Conto', owner: f.anna);
      final s = f.planned(
        'Revisione auto',
        DateTime(2026, 12, 20),
        min: 8000,
        max: 12000,
        account: acc,
      );
      await repo.saveBundle(EntityBundle(accounts: [acc], scheduled: [s]));
      final data = f.data();

      final tx = await service.convertScheduled(
        s,
        TransactionDraft(
          amountCents: 9500,
          accountId: acc.id,
          category: Macroarea.trasporti,
          date: f.now,
        ),
        data,
      );
      expect((await repo.getScheduled(s.id))!.status, ScheduledStatus.converted);

      await service.delete(tx, data: data);
      final reverted = (await repo.getScheduled(s.id))!;
      expect(reverted.status, ScheduledStatus.planned);
      expect(reverted.convertedTransactionId, isNull);

      // "Annulla" nello snackbar: torna tutto come prima.
      await service.restore(tx, data: data);
      final again = (await repo.getScheduled(s.id))!;
      expect(again.status, ScheduledStatus.converted);
      expect(again.convertedTransactionId, tx.id);
    });

    test('eliminare il versamento che completa un obiettivo lo riapre', () async {
      final c = await _container();
      final repo = c.read(financeRepositoryProvider);
      final service = c.read(transactionServiceProvider);
      final f = Fixture();
      final acc = f.account('Conto', owner: f.anna, opening: 100000);
      final goal = f.goal(
        'Bici',
        10000,
        DateTime(2027, 6, 30),
        owner: f.anna,
        initial: 9000,
      );
      await repo.saveBundle(EntityBundle(accounts: [acc], goals: [goal]));
      final before = f.data();

      final deposit = await service.moveGoalMoney(
        data: before,
        goal: goal,
        amountCents: 1000,
        accountId: acc.id,
      );
      expect((await repo.getGoal(goal.id))!.isCompleted, isTrue);

      await service.delete(deposit, data: before);
      expect((await repo.getGoal(goal.id))!.isCompleted, isFalse);

      await service.restore(deposit, data: before);
      expect((await repo.getGoal(goal.id))!.isCompleted, isTrue);
    });

    test('un conto con movimenti non si elimina: va archiviato', () async {
      final c = await _container();
      final repo = c.read(financeRepositoryProvider);
      final f = Fixture();
      final acc = f.account('Conto', owner: f.anna);
      final empty = f.account('Creato per errore', owner: f.anna);
      final tx = f.expense(acc, 1200, on: f.now);
      await repo.saveBundle(
        EntityBundle(accounts: [acc, empty], transactions: [tx]),
      );

      expect(await repo.isAccountInUse(acc.id), isTrue);
      expect(() => repo.deleteAccount(acc), throwsStateError);

      expect(await repo.isAccountInUse(empty.id), isFalse);
      await repo.deleteAccount(empty);
      final visible = await repo.watchAccounts(f.coupleId).first;
      expect(visible.map((a) => a.id), [acc.id]);
    });
  });
}
