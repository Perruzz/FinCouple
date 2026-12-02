import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  group('Matrice privacy "Mio, Tuo, Nostro"', () {
    late Fixture f;
    late Account lucaPrivate;
    late Account lucaBalanceOnly;
    late Account lucaTransparent;
    late Account joint;

    setUp(() {
      f = Fixture();
      f.account('Conto Anna', owner: f.anna, opening: 100000);
      lucaPrivate = f.account(
        'Deposito',
        owner: f.luca,
        visibility: AccountVisibility.private,
        opening: 500000,
      );
      lucaBalanceOnly = f.account(
        'PAC',
        owner: f.luca,
        type: AccountType.investment,
        visibility: AccountVisibility.balanceOnly,
        opening: 300000,
      );
      lucaTransparent = f.account('Conto Luca', owner: f.luca, opening: 200000);
      joint = f.account('Casa', joint: true, opening: 80000);

      f.expense(lucaPrivate, 5000);
      f.expense(lucaBalanceOnly, 1000);
      f.expense(lucaTransparent, 2000);
      f.expense(lucaPrivate, 6000, shared: true);
      f.expense(joint, 9000, shared: true);
    });

    test('i conti privati del partner non sono visibili', () {
      final view = f.data(viewer: f.anna);
      expect(view.accounts.map((a) => a.name), isNot(contains('Deposito')));
      expect(view.accessFor(lucaPrivate), AccountAccess.hidden);
      expect(view.accessFor(lucaBalanceOnly), AccountAccess.balanceOnly);
      expect(view.accessFor(lucaTransparent), AccountAccess.full);
      expect(view.accountLabel(lucaPrivate.id), 'Conto privato di Luca');
    });

    test('solo saldo: totale visibile ma movimenti nascosti', () {
      final view = f.data(viewer: f.anna);
      expect(view.balanceOf(lucaBalanceOnly.id), 299000);
      final visibleAccounts = view.transactions.map((t) => t.accountId).toSet();
      expect(visibleAccounts.contains(lucaBalanceOnly.id), isFalse);
    });

    test('le spese di coppia restano visibili anche da un conto privato', () {
      final view = f.data(viewer: f.anna);
      final shared = view.transactions.where((t) => t.isShared).toList();
      expect(shared, hasLength(2));
      expect(
        view.transactions.where(
          (t) => t.accountId == lucaPrivate.id && !t.isShared,
        ),
        isEmpty,
      );
    });

    test('il proprietario vede tutto', () {
      final view = f.data(viewer: f.luca);
      expect(view.transactions, hasLength(5));
      expect(view.isPartialFor(f.luca), isFalse);
      expect(f.data(viewer: f.anna).isPartialFor(f.luca), isTrue);
    });

    test(
      'in cloud i conti "solo saldo" usano il saldo calcolato dal server',
      () {
        f.accounts[2] = lucaBalanceOnly.copyWith(balanceCacheCents: 312345);
        final view = f.data(viewer: f.anna, mode: DataMode.cloud);
        expect(view.balanceOf(lucaBalanceOnly.id), 312345);
      },
    );

    test('le idee regalo sono nascoste al destinatario', () {
      f.wishlist.add(
        WishlistItem(
          id: 'gift',
          coupleId: f.coupleId,
          addedBy: f.anna,
          listType: WishlistType.gift,
          title: 'Orologio',
          priority: 1,
          forPartnerId: f.luca,
          isDone: false,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      );
      expect(f.data(viewer: f.anna).wishlist, hasLength(1));
      expect(f.data(viewer: f.luca).wishlist, isEmpty);
    });

    test('gli obiettivi privati del partner sono nascosti', () {
      f.goal(
        'Sorpresa',
        50000,
        DateTime(2027, 6, 30),
        owner: f.luca,
        private: true,
      );
      f.goal('Auto', 1600000, DateTime(2027, 12, 31));
      expect(f.data(viewer: f.anna).goals.map((g) => g.name), ['Auto']);
      expect(f.data(viewer: f.luca).goals, hasLength(2));
    });
  });

  group('Saldi e salvadanai', () {
    test('trasferimenti, versamenti e rettifiche aggiornano i saldi', () {
      final f = Fixture();
      final anna = f.account('Conto Anna', owner: f.anna, opening: 100000);
      final pac = f.account(
        'PAC',
        owner: f.anna,
        type: AccountType.investment,
        opening: 0,
      );
      final goal = f.goal(
        'Viaggio',
        200000,
        DateTime(2027, 8, 31),
        initial: 10000,
      );
      f.move(TxKind.transfer, anna, 20000, to: pac);
      f.move(TxKind.adjustment, pac, 1500);
      f.move(TxKind.goalDeposit, anna, 30000, goalId: goal.id);
      f.move(TxKind.goalWithdrawal, anna, 5000, goalId: goal.id);
      final data = f.data();
      expect(data.balanceOf(anna.id), 100000 - 20000 - 30000 + 5000);
      expect(data.balanceOf(pac.id), 21500);
      expect(data.savedFor(goal), 10000 + 30000 - 5000);
    });

    test('stipendio versionato: un aumento non altera i mesi passati', () {
      final f = Fixture();
      final series = f.salary(f.anna, 180000);
      f.incomes[0] = series.copyWith(validTo: DateTime(2026, 9, 30));
      f.incomes.add(
        series
            .copyWith(
              validFrom: DateTime(2026, 10, 1),
              validTo: null,
              amountCents: 190000,
            )
            .copyWithId('v2'),
      );
      final data = f.data();
      expect(data.monthlyIncomeOf(f.anna, DateTime(2026, 9)), 180000);
      expect(data.monthlyIncomeOf(f.anna, DateTime(2026, 11)), 190000);
    });
  });
}

extension on Income {
  Income copyWithId(String id) => Income(
    id: id,
    coupleId: coupleId,
    partnerId: partnerId,
    seriesId: seriesId,
    label: label,
    kind: kind,
    amountCents: amountCents,
    payDay: payDay,
    accountId: accountId,
    hasThirteenth: hasThirteenth,
    thirteenthMonth: thirteenthMonth,
    hasFourteenth: hasFourteenth,
    fourteenthMonth: fourteenthMonth,
    amortizeExtras: amortizeExtras,
    autoPost: autoPost,
    validFrom: validFrom,
    validTo: validTo,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
