import 'dart:convert';
import 'dart:io';

import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/macroarea.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/utils/dates.dart';
import 'package:fincouple/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _placeholders(String message) =>
    RegExp(r'\{(\w+)[},]').allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  setUpAll(() async {
    await initializeDateFormatting('it_IT');
    await initializeDateFormatting('en_US');
  });

  tearDown(() => L10n.apply(L10n.italian));

  group('file ARB', () {
    final it = _arb('it');
    final en = _arb('en');
    final keys = it.keys.where((k) => !k.startsWith('@')).toSet();

    test('italiano e inglese hanno le stesse chiavi', () {
      final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
      expect(enKeys.difference(keys), isEmpty, reason: 'chiavi solo in EN');
      expect(keys.difference(enKeys), isEmpty, reason: 'chiavi solo in IT');
      expect(keys.length, greaterThan(1000));
    });

    test('i segnaposto multipli sono dichiarati nell\'ordine del testo', () {
      // gen-l10n ordina alfabeticamente i segnaposto non dichiarati: senza
      // metadati "Marco deve a Giulia" diventerebbe "Giulia deve a Marco".
      for (final key in keys) {
        final names = <String>[];
        for (final m in RegExp(r'\{(\w+)[},]').allMatches(it[key] as String)) {
          if (!names.contains(m.group(1))) names.add(m.group(1)!);
        }
        if (names.length < 2) continue;
        final meta = it['@$key'] as Map<String, dynamic>?;
        final declared = (meta?['placeholders'] as Map<String, dynamic>?)?.keys
            .toList();
        expect(declared, names, reason: key);
      }
    });

    test('ogni traduzione è valorizzata e ha gli stessi segnaposto', () {
      for (final key in keys) {
        final itText = it[key] as String;
        final enText = en[key] as String;
        expect(enText.trim(), isNotEmpty, reason: key);
        expect(_placeholders(enText), _placeholders(itText), reason: key);
      }
    });
  });

  test('i parametri finiscono al posto giusto in entrambe le lingue', () {
    L10n.apply(L10n.italian);
    expect(L10n.current.ledgerOwes('Marco', 'Giulia'), 'Marco deve a Giulia');
    expect(
      L10n.current.goalByWhen('Ottobre 2027', 'tra 11 mesi'),
      'Entro Ottobre 2027 · tra 11 mesi',
    );
    expect(
      L10n.current.reminderSettlementTitle('Marco', '€ 50,00', 'Giulia'),
      'Marco deve € 50,00 a Giulia',
    );
    L10n.apply(L10n.english);
    expect(L10n.current.ledgerOwes('Marco', 'Giulia'), 'Marco owes Giulia');
    expect(
      L10n.current.reminderSettlementTitle('Marco', '€50.00', 'Giulia'),
      'Marco owes Giulia €50.00',
    );
    expect(
      L10n.current.homeRemaining(29, '€661', '€720'),
      '€661 left of €720 · 29 days',
    );
  });

  group('scelta della lingua', () {
    test('Sistema segue il telefono, con fallback sull\'italiano', () {
      expect(
        L10n.resolve(AppLanguage.system, const Locale('en', 'US')),
        L10n.english,
      );
      expect(
        L10n.resolve(AppLanguage.system, const Locale('en', 'GB')),
        L10n.english,
      );
      expect(
        L10n.resolve(AppLanguage.system, const Locale('it', 'CH')),
        L10n.italian,
      );
      // Lingue non supportate: l'app resta in italiano.
      expect(
        L10n.resolve(AppLanguage.system, const Locale('fr', 'FR')),
        L10n.italian,
      );
      expect(
        L10n.resolve(AppLanguage.system, const Locale('de')),
        L10n.italian,
      );
    });

    test('Italiano e Inglese ignorano la lingua del telefono', () {
      expect(
        L10n.resolve(AppLanguage.italian, const Locale('en', 'US')),
        L10n.italian,
      );
      expect(
        L10n.resolve(AppLanguage.english, const Locale('it', 'IT')),
        L10n.english,
      );
    });

    test('valori salvati sconosciuti tornano a Sistema', () {
      expect(AppLanguage.fromStorage(null), AppLanguage.system);
      expect(AppLanguage.fromStorage('xx'), AppLanguage.system);
      expect(AppLanguage.fromStorage('en'), AppLanguage.english);
      expect(AppLanguage.fromStorage('it'), AppLanguage.italian);
    });
  });

  group('formati nella lingua attiva', () {
    test('importi in euro', () {
      L10n.apply(L10n.italian);
      expect(Money.format(125050), '€ 1.250,50');
      expect(Money.format(-125050), '− € 1.250,50');
      expect(Money.format(4520, showSign: true), '+ € 45,20');
      expect(Money.compact(320000000), '€ 3,2 Mln');
      expect(Money.percent(0.425, decimals: 1), '42,5%');

      L10n.apply(L10n.english);
      expect(Money.format(125050), '€1,250.50');
      expect(Money.format(-125050), '−€1,250.50');
      expect(Money.format(4520, showSign: true), '+€45.20');
      expect(Money.formatRounded(125050), '€1,251');
      expect(Money.compact(125000), '€1.3k');
      expect(Money.compact(320000000), '€3.2M');
      expect(Money.percent(0.425, decimals: 1), '42.5%');
      expect(Money.masked, isNot(contains(RegExp(r'\d'))));
    });

    test('lettura degli importi digitati secondo la lingua', () {
      L10n.apply(L10n.italian);
      expect(Money.parse('1.250,50'), 125050);
      expect(Money.parse('1.250'), 125000);
      expect(Money.parse('12,5'), 1250);
      expect(Money.parse('12.50'), 1250);

      L10n.apply(L10n.english);
      expect(Money.parse('1,250.50'), 125050);
      expect(Money.parse('1,250'), 125000);
      expect(Money.parse('12.5'), 1250);
      expect(Money.parse('12,50'), 1250);
      // Un italiano che digita in inglese: separatori comunque riconosciuti.
      expect(Money.parse('1.250,50'), 125050);
      // Gli scontrini (OCR) seguono sempre le regole italiane.
      expect(Money.parse('1.250', english: false), 125000);
    });

    test('date e testi relativi', () {
      final day = DateTime(2026, 12, 3);
      L10n.apply(L10n.italian);
      expect(Dates.dayYear(day), '3 dic 2026');
      expect(Dates.month(day), 'Dicembre 2026');
      expect(Dates.relative(day, now: day), 'Oggi');
      expect(Dates.countdown(DateTime(2026, 12, 4), now: day), 'domani');
      expect(Dates.countdown(DateTime(2026, 12, 13), now: day), 'tra 10 giorni');

      L10n.apply(L10n.english);
      expect(Dates.dayYear(day), 'Dec 3, 2026');
      expect(Dates.month(day), 'December 2026');
      expect(Dates.full(day), 'Thursday, December 3');
      expect(Dates.relative(day, now: day), 'Today');
      expect(
        Dates.relative(DateTime(2026, 12, 2), now: day),
        'Yesterday',
      );
      expect(Dates.countdown(DateTime(2026, 12, 13), now: day), 'in 10 days');
      expect(Dates.countdown(DateTime(2026, 12, 4), now: day), 'tomorrow');
    });

    test('date relative a metà frase: minuscole solo per le parole', () {
      final day = DateTime(2026, 12, 3);
      L10n.apply(L10n.italian);
      expect(
        L10n.current.recurringNext(Dates.relativeInline(day, now: day)),
        'prossima: oggi',
      );
      expect(
        Dates.relativeInline(DateTime(2026, 12, 5), now: day),
        'tra 2 giorni',
      );
      expect(Dates.relativeInline(DateTime(2026, 12, 2), now: day), 'ieri');
      expect(Dates.relativeInline(DateTime(2026, 12, 12), now: day), '12 dic');

      L10n.apply(L10n.english);
      expect(
        L10n.current.recurringNext(Dates.relativeInline(day, now: day)),
        'next: today',
      );
      expect(
        Dates.relativeInline(DateTime(2026, 12, 4), now: day),
        'tomorrow',
      );
      // Le date restano con la maiuscola del mese.
      expect(Dates.relativeInline(DateTime(2026, 12, 12), now: day), 'Dec 12');
    });

    test('etichette di enum, macroaree e sottocategorie', () {
      L10n.apply(L10n.italian);
      expect(TxKind.expense.label, 'Spesa');
      expect(AccountVisibility.balanceOnly.label, 'Solo saldo');
      expect(Macroarea.alimentari.label, 'Alimentari & Supermercato');
      expect(Macroarea.subcategoryLabel('Supermercato'), 'Supermercato');

      L10n.apply(L10n.english);
      expect(TxKind.expense.label, 'Expense');
      expect(AccountVisibility.balanceOnly.label, 'Balance only');
      expect(Macroarea.alimentari.label, 'Groceries & Supermarket');
      expect(Macroarea.alimentari.shortLabel, 'Groceries');
      // Le sottocategorie restano salvate in italiano e si traducono a video.
      expect(Macroarea.subcategoryLabel('Supermercato'), 'Supermarket');
      expect(Macroarea.subcategoryLabel('Affitto / Mutuo'), 'Rent / Mortgage');
      // Quelle personalizzate restano come scritte dall'utente.
      expect(Macroarea.subcategoryLabel('Cena da Mario'), 'Cena da Mario');
      for (final m in Macroarea.values) {
        for (final sub in m.subcategories) {
          expect(
            Macroarea.subcategoryLabel(sub),
            isNot(isEmpty),
            reason: sub,
          );
        }
      }
    });
  });
}
