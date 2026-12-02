import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/split_calculator.dart';
import 'package:fincouple/core/utils/dates.dart';
import 'package:fincouple/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));

  group('Money.format', () {
    test('formatta in euro con separatori italiani', () {
      expect(Money.format(125050), '€ 1.250,50');
      expect(Money.format(5), '€ 0,05');
      expect(Money.format(-4520), '− € 45,20');
      expect(Money.format(4520, showSign: true), '+ € 45,20');
      expect(Money.formatRounded(1234567), '€ 12.346');
    });

    test('formato compatto per i grafici', () {
      expect(Money.compact(125000), '€ 1,3k');
      expect(Money.compact(350000000), '€ 3,5 Mln');
      expect(Money.compact(9900), '€ 99');
    });
  });

  group('Money.parse', () {
    test('accetta i formati comuni', () {
      expect(Money.parse('1.250,50'), 125050);
      expect(Money.parse('1250,5'), 125050);
      expect(Money.parse('1250.50'), 125050);
      expect(Money.parse('€ 12'), 1200);
      expect(Money.parse('12,'), 1200);
      expect(Money.parse('1.250'), 125000);
      expect(Money.parse('-4.800'), -480000);
      expect(Money.parse('0,99'), 99);
    });

    test('rifiuta input non validi', () {
      expect(Money.parse(''), isNull);
      expect(Money.parse('abc'), isNull);
      expect(Money.parse(null), isNull);
    });
  });

  group('Dates', () {
    test('limita il giorno all\'ultimo del mese', () {
      expect(Dates.clampedDay(2027, 2, 31), DateTime(2027, 2, 28));
      expect(Dates.addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(Dates.clampedDay(2026, 13, 5), DateTime(2027, 1, 5));
    });

    test('mesi residui per un obiettivo', () {
      final now = DateTime(2026, 12, 2);
      expect(Dates.monthsLeftUntil(DateTime(2027, 12, 31), from: now), 13);
      expect(Dates.monthsLeftUntil(DateTime(2027, 12, 1), from: now), 12);
      expect(Dates.monthsLeftUntil(DateTime(2026, 11, 1), from: now), 1);
    });

    test('etichette relative in italiano', () {
      final now = DateTime(2026, 12, 10);
      expect(Dates.relative(DateTime(2026, 12, 10), now: now), 'Oggi');
      expect(Dates.relative(DateTime(2026, 12, 9), now: now), 'Ieri');
      expect(Dates.relative(DateTime(2026, 12, 13), now: now), 'Tra 3 giorni');
    });
  });

  group('SplitCalculator', () {
    test('ripartizione proporzionale agli stipendi', () {
      final ratio = SplitCalculator.proportionalRatioABp(185000, 220000);
      expect(ratio, 4568);
      final split = SplitCalculator.split(10000, ratio);
      expect(split.a + split.b, 10000);
      expect(split.a, 4568);
    });

    test('regole 50/50, tutto a carico e importi esatti', () {
      expect(
        SplitCalculator.split(1001, 5000).a +
            SplitCalculator.split(1001, 5000).b,
        1001,
      );
      expect(
        SplitCalculator.ratioABp(
          SplitMode.fullA,
          proportionalBp: 4000,
          coupleCustomBp: 6000,
        ),
        10000,
      );
      expect(
        SplitCalculator.ratioABp(
          SplitMode.fullB,
          proportionalBp: 4000,
          coupleCustomBp: 6000,
        ),
        0,
      );
      expect(
        SplitCalculator.ratioABp(
          SplitMode.custom,
          proportionalBp: 4000,
          coupleCustomBp: 6000,
        ),
        6000,
      );
      expect(SplitCalculator.exact(5000, 7000).a, 5000);
      expect(SplitCalculator.ratioLabel(6000), '60 / 40');
    });
  });

  group('Enum ⇄ PostgreSQL', () {
    test('conversione camelCase ⇄ snake_case', () {
      expect(enumToDb(AccountType.creditCard), 'credit_card');
      expect(enumToDb(TxKind.goalDeposit), 'goal_deposit');
      expect(
        enumFromDb(AccountVisibility.values, 'balance_only'),
        AccountVisibility.balanceOnly,
      );
      expect(enumFromDb(SplitMode.values, 'full_b'), SplitMode.fullB);
    });

    test('round-trip JSON di un movimento', () {
      final tx = FinTransaction(
        id: 'tx-1',
        coupleId: 'c',
        kind: TxKind.expense,
        amountCents: 4520,
        accountId: 'acc',
        partnerId: 'p',
        occurredOn: DateTime(2026, 12, 2),
        category: 'alimentari',
        merchant: 'Esselunga',
        isShared: true,
        splitMode: SplitMode.proportional,
        shareACents: 2065,
        shareBCents: 2455,
        isFixed: false,
        createdAt: DateTime.utc(2026, 12, 2, 10),
        updatedAt: DateTime.utc(2026, 12, 2, 10),
      );
      final json = tx.toJson();
      expect(json['occurred_on'], '2026-12-02');
      expect(json['split_mode'], 'proportional');
      final back = FinTransaction.fromJson(json);
      expect(back.occurredOn, DateTime(2026, 12, 2));
      expect(back.shareACents + back.shareBCents, back.amountCents);
      expect(back.splitMode, SplitMode.proportional);
      expect(back.merchant, 'Esselunga');
    });
  });
}
