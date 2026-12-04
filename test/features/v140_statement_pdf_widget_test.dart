import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:excel/excel.dart' as xl;
import 'package:fincouple/app.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:fincouple/core/domain/ids.dart';
import 'package:fincouple/core/domain/macroarea.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/core/router/app_router.dart';
import 'package:fincouple/core/services/home_widget_service.dart';
import 'package:fincouple/core/theme/pastel_palette.dart';
import 'package:fincouple/features/analytics/data/export_service.dart';
import 'package:fincouple/features/couple_sync/domain/ledger_engine.dart';
import 'package:fincouple/features/goals_pac/domain/budget_engine.dart';
import 'package:fincouple/features/onboarding/application/onboarding_service.dart';
import 'package:fincouple/features/statement_import/application/statement_import_service.dart';
import 'package:fincouple/features/statement_import/domain/statement_parser.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fixtures.dart';
import '../helpers/l10n.dart';
import '../helpers/market_fakes.dart';
import '../helpers/update_fakes.dart';

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('it_IT');
    await initializeDateFormatting('en_US');
  });
  setUp(() => useLanguage(L10n.italian));

  group('StatementParser — CSV ed Excel bancari', () {
    test('riconosce CSV bancario italiano con righe preliminari, punto/virgola e categorie', () {
      const csv = '''
Intesa Sanpaolo - Estratto conto
Saldo al 04/12/2026;3.210,45

Data contabile;Descrizione;Importo
01/12/2026;PAGAMENTO POS ESSELUNGA MILANO;-64,20
02/12/2026;ADDEBITO SDD ENEL ENERGIA LUCE;-1.089,50
03/12/2026;ADDEBITO SDD SPOTIFY DUO;-14,99
04/12/2026;BONIFICO SEPA STIPENDIO DICEMBRE;+2.150,00
''';

      final res = StatementParser.parseCsvText(csv);
      expect(res.rows, hasLength(4));
      expect(res.rows[0].date, DateTime(2026, 12, 1));
      expect(res.rows[0].title, 'Esselunga Milano');
      expect(res.rows[0].amountCents, 6420);
      expect(res.rows[0].kind, TxKind.expense);
      expect(res.rows[0].category, Macroarea.alimentari);

      expect(res.rows[1].amountCents, 108950);
      expect(res.rows[1].category, Macroarea.casa);

      expect(res.rows[2].amountCents, 1499);
      expect(res.rows[2].category, Macroarea.abbonamenti);

      expect(res.rows[3].kind, TxKind.income);
      expect(res.rows[3].amountCents, 215000);
      expect(res.rows[3].category, isNull);
    });

    test('supporta formato internazionale Revolut con stato REVERTED/PENDING filtrato', () {
      const csv = '''
Started Date,Description,Amount,State
2026-12-01 09:15:00,Deliveroo Order,-28.50,COMPLETED
2026-12-02 10:00:00,Failed Charge,-99.00,REVERTED
2026-12-03 18:40:00,Pending Auth,-12.00,PENDING
2026-12-04 12:00:00,Salary Refund,150.00,COMPLETED
''';

      final res = StatementParser.parseCsvText(csv);
      expect(res.rows, hasLength(2));
      expect(res.skippedRows, 2);
      expect(res.rows[0].date, DateTime(2026, 12, 1));
      expect(res.rows[0].amountCents, 2850);
      expect(res.rows[0].category, Macroarea.ristoranti);
      expect(res.rows[1].kind, TxKind.income);
      expect(res.rows[1].amountCents, 15000);
    });

    test('supporta doppia colonna Dare/Avere e formato contabile negativo', () {
      const csv = '''
Data,Causale,Uscite,Entrate
15/11/2026,ENILIVE SELF,52.30,
16/11/2026,Rimborso assicurazione,,180.00
''';
      final res = StatementParser.parseCsvText(csv);
      expect(res.rows, hasLength(2));
      expect(res.rows[0].kind, TxKind.expense);
      expect(res.rows[0].amountCents, 5230);
      expect(res.rows[0].category, Macroarea.trasporti);
      expect(res.rows[1].kind, TxKind.income);
      expect(res.rows[1].amountCents, 18000);
      expect(StatementParser.parseSignedAmountCents('(45,90)'), -4590);
      expect(StatementParser.parseSignedAmountCents('€ 1,250.50'), 125050);
    });

    test('decodifica file Excel (.xlsx) con DateCellValue e DoubleCellValue', () {
      final book = xl.Excel.createExcel();
      final sheet = book[book.getDefaultSheet()!];
      sheet.appendRow([
        xl.TextCellValue('Data'),
        xl.TextCellValue('Descrizione'),
        xl.TextCellValue('Importo'),
      ]);
      sheet.appendRow([
        const xl.DateCellValue(year: 2026, month: 12, day: 2),
        xl.TextCellValue('PAGAMENTO POS CONAD'),
        const xl.DoubleCellValue(-41.75),
      ]);
      sheet.appendRow([
        const xl.DateCellValue(year: 2026, month: 12, day: 3),
        xl.TextCellValue('Bonifico affitto ricevuto'),
        const xl.DoubleCellValue(600.0),
      ]);
      final bytes = Uint8List.fromList(book.encode()!);

      final res = StatementParser.parseFile(
        StatementFile(name: 'movimenti.xlsx', bytes: bytes),
      );
      expect(res.detectedFormat, 'Excel (.xlsx)');
      expect(res.rows, hasLength(2));
      expect(res.rows[0].date, DateTime(2026, 12, 2));
      expect(res.rows[0].amountCents, 4175);
      expect(res.rows[0].category, Macroarea.alimentari);
      expect(res.rows[1].kind, TxKind.income);
      expect(res.rows[1].amountCents, 60000);
    });

    test('rileva duplicati nello storico conto, su altri conti e nello stesso file', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Anna', owner: f.anna);
      final joint = f.account('Casa', joint: true);
      f.expense(anna, 6420, on: DateTime(2026, 12, 2));
      f.expense(joint, 3500, on: DateTime(2026, 12, 4), shared: true);

      const csv = '''
Data;Descrizione;Importo
03/12/2026;PAGAMENTO POS ESSELUNGA;-64,20
05/12/2026;PIZZERIA DA LUIGI;-35,00
06/12/2026;AMAZON IT;-19,99
06/12/2026;AMAZON IT;-19,99
''';
      final res = StatementParser.parseCsvText(
        csv,
        data: f.data(),
        targetAccount: anna,
      );
      expect(res.rows, hasLength(4));
      // 1 giorno di scarto sullo stesso conto e stesso importo → duplicato probabile deselezionato.
      expect(res.rows[0].duplicateStatus, DuplicateStatus.likelyDuplicate);
      expect(res.rows[0].selected, isFalse);
      // Stesso importo su altro conto visibile → possibile duplicato (resta selezionato con avviso).
      expect(res.rows[1].duplicateStatus, DuplicateStatus.possibleDuplicate);
      expect(res.rows[1].selected, isTrue);
      // Riga nuova → selezionata.
      expect(res.rows[2].duplicateStatus, DuplicateStatus.none);
      expect(res.rows[2].selected, isTrue);
      // Riga identica nello stesso file → duplicato nel file deselezionato.
      expect(res.rows[3].duplicateStatus, DuplicateStatus.duplicateInFile);
      expect(res.rows[3].selected, isFalse);
    });

    test('StatementImportService salva solo le righe selezionate in Drift con quote condivise', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final f = Fixture(now: DateTime(2026, 12, 10));
      final joint = f.account('Casa', joint: true);
      f.expense(joint, 5000, on: DateTime(2026, 12, 1), shared: true);

      const csv = '''
Data;Descrizione;Importo
01/12/2026;DUP;-50,00
05/12/2026;ESSELUNGA;-80,00
06/12/2026;RIMBORSO;+20,00
''';
      final data = f.data();
      final parsed = StatementParser.parseCsvBytes(
        Uint8List.fromList(utf8.encode(csv)),
        data: data,
        targetAccount: joint,
      );
      expect(parsed.selectedCount, 2);

      final count = await container
          .read(statementImportServiceProvider)
          .importRows(data: data, account: joint, rows: parsed.rows);
      expect(count, 2);

      final saved = await db.select(db.transactions).get();
      expect(saved, hasLength(2));
      final exp = saved.firstWhere((t) => t.kind == TxKind.expense);
      expect(exp.amountCents, 8000);
      expect(exp.isShared, isTrue);
      expect(exp.shareACents + exp.shareBCents, 8000);
      expect(exp.category, Macroarea.alimentari.name);
    });
  });

  group('Report PDF Mensile di Coppia (100% locale)', () {
    test('genera PDF valido con soglie, pareggio, patrimonio netto e Conto Titoli', () async {
      final f = Fixture(now: DateTime(2026, 12, 15));
      final anna = f.account('Anna', owner: f.anna, opening: 300000);
      final luca = f.account('Luca', owner: f.luca, opening: 250000);
      final joint = f.account('Casa', joint: true, opening: 150000);
      final pac = f.account(
        'Conto Titoli',
        owner: f.anna,
        type: AccountType.investment,
        opening: 50000,
      );
      f.salary(f.anna, 240000, account: anna);
      f.salary(f.luca, 220000, account: luca);
      f.move(TxKind.income, anna, 240000, on: DateTime(2026, 12, 1));
      f.expense(
        anna,
        12000,
        on: DateTime(2026, 12, 4),
        shared: true,
        category: Macroarea.alimentari,
      );
      f.expense(
        joint,
        90000,
        on: DateTime(2026, 12, 5),
        shared: true,
        fixed: true,
        category: Macroarea.casa,
      );
      f.holding(pac, 'VWCE.DE', 10, avgCost: 100);
      f.quote('VWCE.DE', 120);
      f.goal('Vacanza', 300000, DateTime(2027, 8, 1), initial: 120000);

      final base = f.data();
      final t0 = DateTime(2026, 12, 1);
      final richData = FinanceData(
        mode: base.mode,
        viewerId: base.viewerId,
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
        allHoldings: base.allHoldings,
        allCategoryBudgets: [
          CategoryBudget(
            id: Ids.categoryBudget(f.couple.id, Macroarea.alimentari.name),
            coupleId: f.couple.id,
            category: Macroarea.alimentari.name,
            monthlyLimitCents: 10000,
            isPrivate: false,
            createdAt: t0,
            updatedAt: t0,
          ),
        ],
        quotes: base.quotes,
        now: base.now,
      );

      final svcIt = ExportService(
        richData,
        period: ExportPeriod.selectedMonth,
        scope: BudgetScope.couple,
        focusMonth: DateTime(2026, 12),
      );
      final pdfIt = await svcIt.buildPdf();
      expect(pdfIt.length, greaterThan(1500));
      expect(utf8.decode(pdfIt.take(5).toList()), '%PDF-');

      useLanguage(L10n.english);
      final svcEn = ExportService(
        richData,
        period: ExportPeriod.selectedMonth,
        scope: BudgetScope.couple,
        focusMonth: DateTime(2026, 12),
      );
      final pdfEn = await svcEn.buildPdf();
      expect(pdfEn.length, greaterThan(1500));
      expect(utf8.decode(pdfEn.take(5).toList()), '%PDF-');
    });
  });

  group('HomeWidgetSnapshot e HomeWidgetService', () {
    const channel = MethodChannel('com.fincouple.app/widget');

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      HomeWidgetService.instance.reset();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      HomeWidgetService.instance.reset();
    });

    test('rispetta Privacy Occhio e hideWidgetAmounts mascherando ogni cifra', () {
      final f = Fixture(now: DateTime(2026, 12, 10));
      final anna = f.account('Anna', owner: f.anna, opening: 200000);
      final joint = f.account('Casa', joint: true, opening: 120000);
      f.salary(f.anna, 240000, account: anna);
      f.expense(anna, 10000, on: DateTime(2026, 12, 5), shared: true);
      final data = f.data();
      final budget = BudgetEngine(data).compute(BudgetScope.me);
      final ledger = LedgerEngine.compute(data);

      const visibleSettings = AppSettings(
        palette: PastelPalette.matchaSage,
        themeMode: ThemeMode.system,
        privacyMode: false,
        hideWidgetAmounts: false,
        biometricLock: false,
        liquidityHorizonDays: 30,
        notificationsEnabled: true,
        hapticsEnabled: true,
      );
      final visible = HomeWidgetSnapshot.fromData(
        data,
        budget: budget,
        ledger: ledger,
        settings: visibleSettings,
        l10n: L10n.current,
      );
      expect(visible.privacyMasked, isFalse);
      expect(visible.jointLabel, joint.name);
      expect(visible.coupleStatusLabel, contains('Luca'));
      expect(visible.safeTodayText, contains('€'));

      final masked = HomeWidgetSnapshot.fromData(
        data,
        budget: budget,
        ledger: ledger,
        settings: visibleSettings.copyWith(hideWidgetAmounts: true),
        l10n: L10n.current,
      );
      expect(masked.privacyMasked, isTrue);
      expect(masked.safeTodayText, isNot(contains(RegExp(r'\d'))));
      expect(masked.safeMonthText, isNot(contains(RegExp(r'\d'))));
      expect(masked.coupleStatusAmount, isNot(contains(RegExp(r'\d'))));
      expect(masked.jointAmount, isNot(contains(RegExp(r'\d'))));
    });

    test('deduplica dopo successo, ritenta su errore e legge azione iniziale', () async {
      var updates = 0;
      var failNext = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'updateSnapshot') {
              updates++;
              if (failNext) {
                throw PlatformException(code: 'ERR', message: 'not ready');
              }
              return null;
            }
            if (call.method == 'consumeInitialAction') return 'quick_add';
            if (call.method == 'clearSnapshot') return null;
            return null;
          });

      const snap = HomeWidgetSnapshot(
        safeTodayText: '€ 40',
        safeMonthText: '€ 600',
        safeRatio: 0.75,
        statusTone: 'ok',
        coupleStatusLabel: 'Coppia in pari',
        coupleStatusAmount: '€ 0,00',
        jointLabel: 'Casa',
        jointAmount: '€ 1.200',
        paletteName: 'matchaSage',
        privacyMasked: false,
        titleToday: 'Puoi spendere oggi',
        titleMonth: 'Nel mese',
        quickAddLabel: 'Spesa',
        updatedAt: '4 dic',
      );

      // Fallisce: non memorizza _lastPayload.
      expect(await HomeWidgetService.instance.pushSnapshot(snap), isFalse);
      expect(HomeWidgetService.instance.lastPayload, isNull);
      expect(updates, 1);

      // Ritenta e riesce → memorizza e deduplica la chiamata successiva.
      failNext = false;
      expect(await HomeWidgetService.instance.pushSnapshot(snap), isTrue);
      expect(HomeWidgetService.instance.lastPayload, isNotNull);
      expect(updates, 2);

      expect(await HomeWidgetService.instance.pushSnapshot(snap), isTrue);
      expect(updates, 2);

      // Azione iniziale dal tap sul widget.
      expect(await HomeWidgetService.instance.consumeInitialAction(), 'quick_add');

      // Clear azzera la cache.
      await HomeWidgetService.instance.clear();
      expect(HomeWidgetService.instance.lastPayload, isNull);
    });
  });

  group('Widget test UI — flusso importazione guidata estratto conto', () {
    testWidgets('carica estratto demo, rileva duplicati e importa i nuovi movimenti', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({L10n.preferenceKey: 'it'});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          ...marketOverrides(FakeMarket()),
          ...updateOverrides(prefs, FakeGitHub()),
        ],
      );

      Future<void> settle() async {
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.runAsync(
        () => container.read(onboardingServiceProvider).startDemo(),
      );
      final beforeCount = (await tester.runAsync(
        () => db.select(db.transactions).get(),
      ))!.length;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const FinCoupleApp(),
        ),
      );
      await settle();
      unawaited(container.read(appRouterProvider).push('/import'));
      await settle();

      expect(find.text('Importa estratto conto'), findsOneWidget);
      expect(find.text('Prova con estratto di esempio'), findsOneWidget);

      await tester.tap(find.text('Prova con estratto di esempio'));
      await settle();

      // I 6 nuovi movimenti sono selezionati; i 2 duplicati presenti sul conto
      // vengono filtrati e marcati "Già presente" e saltati di default.
      expect(find.text('Importa 6 movimenti'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -240));
      await settle();
      expect(find.text('Duplicati (2)'), findsOneWidget);
      await tester.tap(find.text('Duplicati (2)'));
      await settle();
      expect(find.text('Già presente'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('Importa 6 movimenti'));
      await settle();

      final afterCount = (await tester.runAsync(
        () => db.select(db.transactions).get(),
      ))!.length;
      expect(afterCount, beforeCount + 6);

      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
