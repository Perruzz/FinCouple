import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/macroarea.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/features/analytics/domain/analytics_engine.dart';
import 'package:fincouple/features/transactions/domain/transaction_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fixtures.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));
  setUp(() => L10n.apply(L10n.italian));

  late Fixture f;
  late Account anna;
  late Account luca;
  late Account joint;
  late Account pac;

  setUp(() {
    f = Fixture(now: DateTime(2026, 12, 10));
    anna = f.account('Conto Anna', owner: f.anna);
    luca = f.account('Conto Luca', owner: f.luca);
    joint = f.account('Casa', joint: true);
    pac = f.account('Titoli', owner: f.anna, type: AccountType.investment);
    f.expense(anna, 1250, category: Macroarea.alimentari);
    f.expense(luca, 4000, category: Macroarea.ristoranti);
    f.expense(
      joint,
      8000,
      shared: true,
      partner: f.luca,
      category: Macroarea.casa,
    );
    f.move(TxKind.transfer, anna, 20000, to: pac);
    f.move(TxKind.income, anna, 200000);
    f.move(TxKind.settlement, luca, 1500, to: anna);
    f.expense(
      anna,
      999,
      on: DateTime(2026, 11, 3),
      category: Macroarea.alimentari,
    );
    final h = f.holding(pac, 'VWCE.DE', 1.75);
    f.transactions.add(
      FinTransaction(
        id: 'trade',
        coupleId: f.coupleId,
        kind: TxKind.adjustment,
        amountCents: -19900,
        accountId: pac.id,
        partnerId: f.anna,
        occurredOn: f.now,
        merchant: 'Acquisto VWCE.DE',
        isShared: false,
        shareACents: 0,
        shareBCents: 0,
        isFixed: false,
        holdingId: h.id,
        quantity: 1.75,
        createdAt: f.now,
        updatedAt: f.now,
      ),
    );
  });

  List<int> amounts(TransactionFilter filter) =>
      filter.apply(f.data()).map((t) => t.amountCents).toList()..sort();

  test('tipo: personale, di coppia, giroconti, entrate, titoli', () {
    expect(amounts(const TransactionFilter(type: TxTypeFilter.personal)), [
      999,
      1250,
      4000,
    ]);
    expect(amounts(const TransactionFilter(type: TxTypeFilter.couple)), [
      1500,
      8000,
    ]);
    expect(amounts(const TransactionFilter(type: TxTypeFilter.transfer)), [
      20000,
    ]);
    expect(amounts(const TransactionFilter(type: TxTypeFilter.income)), [
      200000,
    ]);
    expect(amounts(const TransactionFilter(type: TxTypeFilter.investment)), [
      -19900,
    ]);
  });

  test('persona: chi ha pagato o il titolare del conto', () {
    expect(amounts(const TransactionFilter(person: TxPersonFilter.partner)), [
      1500,
      4000,
      8000,
    ]);
    expect(
      amounts(
        const TransactionFilter(
          person: TxPersonFilter.me,
          type: TxTypeFilter.personal,
        ),
      ),
      [999, 1250],
    );
  });

  test('filtri combinabili con macroarea, conto e mese', () {
    expect(
      amounts(
        TransactionFilter(
          macroarea: Macroarea.alimentari,
          month: DateTime(2026, 12),
        ),
      ),
      [1250],
    );
    expect(amounts(TransactionFilter(accountId: pac.id)), [-19900, 20000]);
    const filter = TransactionFilter(
      person: TxPersonFilter.me,
      type: TxTypeFilter.transfer,
    );
    expect(filter.activeCount, 2);
    expect(filter.cleared().hasFilters, isFalse);
  });

  test('ricerca istantanea: esercente, conto, strumento e importo', () {
    expect(amounts(const TransactionFilter(query: 'negozio')), hasLength(4));
    expect(amounts(const TransactionFilter(query: 'casa')), [8000]);
    expect(amounts(const TransactionFilter(query: 'vwce')), [-19900]);
    expect(amounts(const TransactionFilter(query: '12,5')), [1250]);
    expect(
      amounts(const TransactionFilter(query: '2.000')),
      containsAll([200000]),
    );
  });

  test('giroconti e compravendite non falsano entrate e uscite', () {
    final report = AnalyticsEngine(f.data())
        .monthly(DateTime(2026, 12), BudgetScope.couple);
    expect(report.income, 200000);
    expect(report.expenses, 1250 + 4000 + 8000);
    // Il giroconto verso il Conto Titoli conta come risparmio investito.
    expect(report.invested, 20000);
  });
}
