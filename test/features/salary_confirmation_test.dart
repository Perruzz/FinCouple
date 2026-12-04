import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/data/repositories/finance_repository.dart';
import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:fincouple/core/domain/ids.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/core/utils/working_days.dart';
import 'package:fincouple/features/calendar_forecast/domain/forecast_engine.dart';
import 'package:fincouple/features/couple_sync/domain/ledger_engine.dart';
import 'package:fincouple/features/dashboard/domain/reminder_engine.dart';
import 'package:fincouple/features/goals_pac/domain/budget_engine.dart';
import 'package:fincouple/features/salary/application/salary_service.dart';
import 'package:fincouple/features/salary/domain/salary_engine.dart';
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

/// Dati letti dal database, come li vede l'app.
Future<FinanceData> _read(FinanceRepository repo, Fixture f) async =>
    FinanceData(
      mode: DataMode.local,
      viewerId: f.anna,
      couple: f.couple,
      partners: f.partners,
      allAccounts: await repo.watchAccounts(f.coupleId).first,
      allTransactions: await repo.watchTransactions(f.coupleId).first,
      incomes: await repo.watchIncomes(f.coupleId).first,
      allRecurring: const [],
      allScheduled: const [],
      allGoals: const [],
      allReceipts: const [],
      allWishlist: const [],
      confirmations: await repo.watchConfirmations(f.coupleId).first,
      now: f.now,
    );

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('it_IT');
  });
  setUp(() => L10n.apply(L10n.italian));

  group('giorni lavorativi (anticipo dello stipendio)', () {
    test('weekend e festività nazionali, Pasquetta compresa', () {
      expect(WorkingDays.easterSunday(2026), DateTime(2026, 4, 5));
      expect(WorkingDays.easterSunday(2027), DateTime(2027, 3, 28));
      expect(WorkingDays.isHoliday(DateTime(2026, 4, 6)), isTrue);
      expect(WorkingDays.isHoliday(DateTime(2026, 12, 8)), isTrue);
      expect(WorkingDays.isWorkingDay(DateTime(2026, 11, 27)), isTrue);
      expect(WorkingDays.isWorkingDay(DateTime(2026, 6, 2)), isFalse);
    });

    test('il 27 di sabato o domenica si anticipa al venerdì (o prima)', () {
      expect(
        WorkingDays.onOrBefore(DateTime(2026, 2, 28)),
        DateTime(2026, 2, 27),
      );
      // 27/12/2026 domenica, 26 Santo Stefano, 25 Natale → giovedì 24.
      expect(
        WorkingDays.onOrBefore(DateTime(2026, 12, 27)),
        DateTime(2026, 12, 24),
      );
      expect(
        WorkingDays.onOrBefore(DateTime(2026, 11, 27)),
        DateTime(2026, 11, 27),
      );
    });
  });

  group('card "Giorno di stipendio"', () {
    Fixture setup(DateTime now) {
      final f = Fixture(now: now);
      final anna = f.account('Conto Anna', owner: f.anna);
      final luca = f.account('Conto Luca', owner: f.luca);
      f.salary(f.anna, 200000, account: anna, thirteenth: true);
      f.salary(f.luca, 180000, payDay: 10, account: luca);
      return f;
    }

    test('dal giorno dell\'accredito anticipato, 13ª compresa a dicembre', () {
      final f = setup(DateTime(2026, 12, 24));
      final pending = SalaryEngine(f.data()).pending();
      final dec = pending.single;
      expect(dec.partner.id, f.anna);
      expect(dec.payDate, DateTime(2026, 12, 27));
      expect(dec.creditDate, DateTime(2026, 12, 24));
      expect(dec.isAnticipated, isTrue);
      expect(dec.expectedCents, 400000);
      expect(dec.extras.single.key, '13ª mensilità');
      expect(dec.merchant, 'Stipendio + 13ª mensilità');
    });

    test('prima dell\'accredito e oltre la finestra: nessuna card', () {
      expect(
        SalaryEngine(setup(DateTime(2026, 12, 23)).data()).pending(),
        isEmpty,
      );
      // Stipendio di Luca del 10/12: in sospeso fino al 22/12.
      expect(
        SalaryEngine(setup(DateTime(2026, 12, 22)).data())
            .pending()
            .map((o) => o.partner.displayName),
        ['Luca'],
      );
      // 9/1/2027: dicembre di Anna scaduto (27/12 + 12 giorni); resta lo
      // stipendio di Luca del 10/1 (domenica), accreditato venerdì 8.
      final january = SalaryEngine(setup(DateTime(2027, 1, 9)).data())
          .pending();
      expect(january.single.partner.displayName, 'Luca');
      expect(january.single.creditDate, DateTime(2027, 1, 8));
      // Nei giorni successivi resta finché non viene confermato.
      expect(
        SalaryEngine(setup(DateTime(2027, 1, 6)).data()).pending().single.month,
        DateTime(2026, 12),
      );
    });

    test('confermato o rimandato a domani: la card sparisce', () {
      final f = setup(DateTime(2026, 12, 24));
      final occurrence = SalaryEngine(f.data()).pending().single;
      expect(
        SalaryEngine(f.data(), snoozed: {occurrence.key}).pending(),
        isEmpty,
      );
      expect(
        SalaryEngine(
          f.data(),
          snoozed: {occurrence.key},
        ).pending(includeSnoozed: true),
        hasLength(1),
      );
      f.confirmations.add(
        IncomeConfirmation(
          id: 'c',
          coupleId: f.coupleId,
          partnerId: f.anna,
          seriesId: occurrence.seriesId,
          incomeId: occurrence.income.id,
          month: occurrence.month,
          payDate: occurrence.creditDate,
          expectedCents: 400000,
          amountCents: 410000,
          accountId: occurrence.income.accountId,
          confirmedAt: f.now,
          createdAt: f.now,
          updatedAt: f.now,
        ),
      );
      expect(SalaryEngine(f.data()).pending(), isEmpty);
    });

    test('in cloud ogni telefono conferma solo il proprio stipendio', () {
      final f = setup(DateTime(2026, 12, 10));
      expect(
        SalaryEngine(f.data(viewer: f.anna)).pending().map((o) => o.partner.id),
        [f.luca],
      );
      expect(
        SalaryEngine(f.data(viewer: f.anna, mode: DataMode.cloud)).pending(),
        isEmpty,
      );
      expect(
        SalaryEngine(f.data(viewer: f.luca, mode: DataMode.cloud))
            .pending()
            .single
            .partner
            .id,
        f.luca,
      );
    });

    test(
      'notifica nel giorno di accredito, mai "in ritardo" con l\'app aperta',
      () {
        final f = setup(DateTime(2026, 12, 20));
        final data = f.data();
        final notifications = ReminderEngine(
          data,
          forecast: ForecastEngine(data),
          ledger: LedgerEngine.compute(data),
        ).upcomingNotifications();
        final salary = notifications.where((n) => n.key.startsWith('salary-'));
        final december = salary.firstWhere(
          (n) => n.date == DateTime(2026, 12, 24),
        );
        expect(december.title, 'Giorno di stipendio!');
        expect(december.body, contains('€ 4.000,00'));
        expect(december.allowLate, isFalse);
      },
    );
  });

  group('conferma dello stipendio reale', () {
    test('aggiorna l\'accredito, il Budget libero e la Capacità PAC', () async {
      final c = await _container();
      final repo = c.read(financeRepositoryProvider);
      final f = Fixture(now: DateTime(2026, 12, 24));
      final acc = f.account('Conto Anna', owner: f.anna, opening: 100000);
      final income = f.salary(f.anna, 200000, account: acc, thirteenth: true);
      await repo.saveAccount(acc);
      await repo.saveIncome(income);
      // Registrazione automatica: stipendio + 13ª, il 24 (27 è domenica).
      final posted = await repo.postDueOccurrences(
        rules: const [],
        incomes: [income],
        coupleId: f.coupleId,
        fallbackPartnerId: f.anna,
        accounts: {acc.id: acc},
        shareA: (a, m, r) => a ~/ 2,
        now: f.now,
      );
      expect(posted, greaterThanOrEqualTo(2));
      var data = await _read(repo, f);
      final mainId = Ids.incomeOccurrence(
        income.seriesId,
        DateTime(2026, 12, 27),
      );
      expect(data.transactionById(mainId)!.occurredOn, DateTime(2026, 12, 24));
      final budgetBefore = BudgetEngine(data).compute(BudgetScope.me);
      final balanceBefore = data.balanceOf(acc.id);

      // Straordinari: € 230 in più del previsto.
      final occurrence = SalaryEngine(data).pending().single;
      final result = await c
          .read(salaryServiceProvider)
          .confirm(occurrence, data: data, amountCents: 423000);
      expect(result.removedExtras, hasLength(1));
      data = await _read(repo, f);
      final tx = data.transactionById(mainId)!;
      expect(tx.amountCents, 423000);
      expect(tx.merchant, 'Stipendio + 13ª mensilità');
      expect(data.balanceOf(acc.id), balanceBefore + 23000);
      final confirmation = data.confirmationFor(income.seriesId, f.now)!;
      expect(confirmation.expectedCents, 400000);
      expect(confirmation.deltaCents, 23000);
      expect(SalaryEngine(data).pending(), isEmpty);

      final budgetAfter = BudgetEngine(data).compute(BudgetScope.me);
      expect(budgetAfter.income, budgetBefore.income + 23000);
      expect(
        budgetAfter.safeToSpendMonth,
        budgetBefore.safeToSpendMonth + 23000,
      );
      expect(budgetAfter.pacCapacity, greaterThan(budgetBefore.pacCapacity));
      expect(budgetAfter.incomeLines.single.detail, contains('Confermato'));
      // La ripartizione proporzionale non cambia per un bonus.
      expect(
        data.monthlyIncomeOf(f.anna, f.now, useConfirmed: false),
        budgetBefore.income,
      );

      // La registrazione automatica non ricrea la 13ª già confermata.
      final again = await repo.postDueOccurrences(
        rules: const [],
        incomes: [income],
        coupleId: f.coupleId,
        fallbackPartnerId: f.anna,
        accounts: {acc.id: acc},
        shareA: (a, m, r) => a ~/ 2,
        confirmedKeys: data.confirmedIncomeKeys,
        now: f.now,
      );
      expect(again, 0);

      // "Annulla": tutto torna come prima della conferma.
      await c.read(salaryServiceProvider).undo(result);
      data = await _read(repo, f);
      expect(data.confirmationFor(income.seriesId, f.now), isNull);
      expect(data.transactionById(mainId)!.amountCents, 200000);
      expect(data.balanceOf(acc.id), balanceBefore);
      expect(
        BudgetEngine(data).compute(BudgetScope.me).income,
        budgetBefore.income,
      );
    });

    test('stipendio non arrivato: entrata del mese a zero', () async {
      final c = await _container();
      final repo = c.read(financeRepositoryProvider);
      final f = Fixture(now: DateTime(2026, 11, 27));
      final acc = f.account('Conto Anna', owner: f.anna);
      final income = f.salary(f.anna, 200000, account: acc);
      await repo.saveAccount(acc);
      await repo.saveIncome(income);
      var data = await _read(repo, f);
      final occurrence = SalaryEngine(data).pending().single;
      expect(occurrence.postedMain, isNull);
      await c
          .read(salaryServiceProvider)
          .confirm(occurrence, data: data, amountCents: 0);
      data = await _read(repo, f);
      expect(data.transactions, isEmpty);
      expect(data.monthlyIncomeOf(f.anna, f.now), 0);
      expect(BudgetEngine(data).compute(BudgetScope.me).income, 0);
      expect(
        BudgetEngine(data).compute(BudgetScope.me).incomeLines.single.detail,
        'Non arrivato questo mese',
      );
    });
  });
}
