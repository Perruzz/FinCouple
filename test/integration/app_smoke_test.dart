import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/app.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/core/providers/data_providers.dart';
import 'package:fincouple/core/router/app_router.dart';
import 'package:fincouple/core/theme/app_icons.dart';
import 'package:fincouple/core/widgets/amount_keypad.dart';
import 'package:fincouple/features/onboarding/application/onboarding_service.dart';
import 'package:fincouple/features/portfolio/application/market_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';
import '../helpers/market_fakes.dart';
import '../helpers/update_fakes.dart';

/// Smoke test end-to-end: avvia la demo e apre tutte le schermate principali
/// su uno schermo da smartphone, fallendo su eccezioni o overflow di layout.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('it_IT');
    await initializeDateFormatting('en_US');
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  // Ogni test parte in italiano (la lingua è globale nell'isolate dei test).
  setUp(() => useLanguage(L10n.italian));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('demo: dashboard e schermate principali senza errori', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(languagePrefs());
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final alerts = <String>[];
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        ...marketOverrides(FakeMarket()),
        ...updateOverrides(
          prefs,
          FakeGitHub(latestTag: 'v9.9.9'),
          alerts: alerts,
        ),
      ],
    );

    await tester.runAsync(
      () => container.read(onboardingServiceProvider).startDemo(),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FinCoupleApp(),
      ),
    );
    await settle(tester);

    expect(container.read(financeDataProvider).hasValue, isTrue);
    expect(find.textContaining('Giulia'), findsWidgets);
    // Gerarchia della Home: prima le azioni in sospeso (lo stipendio di
    // Giulia del 27 novembre da confermare), poi budget e liquidità.
    // Controllo aggiornamenti all'avvio: banner in Home e una sola notifica.
    expect(find.text('FinCouple v9.9.9 è disponibile'), findsOneWidget);
    expect(alerts, ['v9.9.9']);
    expect(find.text('Giorno di stipendio!'), findsOneWidget);
    final home = find.byType(CustomScrollView).first;
    await tester.dragUntilVisible(
      find.text('Liquidità reale'),
      home,
      const Offset(0, -250),
    );
    await settle(tester);
    expect(find.text('Budget libero', skipOffstage: false), findsOneWidget);
    expect(find.text('Liquidità reale'), findsOneWidget);
    // Panoramica conti con il badge privacy sempre visibile.
    await tester.dragUntilVisible(
      find.text('I vostri conti'),
      home,
      const Offset(0, -250),
    );
    await settle(tester);
    expect(find.text('Trasparente', skipOffstage: false), findsWidgets);
    expect(find.text('Solo saldo', skipOffstage: false), findsWidgets);


    final router = container.read(appRouterProvider);
    final data = container.read(financeDataOrNullProvider)!;
    final goal = data.goals.first;
    final tx = data.transactions.first;
    final scheduled = data.scheduled.first;
    final brokerage = data.accounts.firstWhere((a) => a.type.isInvestment);
    final routes = [
      '/accounts/${brokerage.id}',
      '/accounts/${data.jointAccounts.first.id}',
      '/transactions',
      '/transactions/${tx.id}',
      '/calendar',
      '/calendar/scheduled/${scheduled.id}',
      '/goals',
      '/goals/${goal.id}',
      '/goals/simulator',
      '/couple',
      '/couple/invite',
      '/analytics',
      '/net-worth',
      '/receipts',
      '/settings',
      '/settings/profile',
      '/settings/accounts',
      '/settings/incomes',
      '/settings/recurring',
      '/settings/split',
      '/settings/theme',
      '/settings/security',
      '/settings/cloud',
      '/settings/data',
      '/home',
    ];
    for (final route in routes) {
      router.go(route);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: route);
    }

    // Vista dell'altro partner: i dati privati spariscono senza errori.
    await container
        .read(sessionControllerProvider.notifier)
        .switchViewer(data.other!.id);
    await settle(tester);
    expect(find.textContaining('Marco'), findsWidgets);

    // Smonta l'app e libera i timer residui (animazioni, debounce, stream).
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('primo avvio: onboarding e scelta modalità', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(languagePrefs());
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(
          AppDatabase(NativeDatabase.memory()),
        ),
        ...marketOverrides(FakeMarket()),
        ...updateOverrides(prefs, FakeGitHub()),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FinCoupleApp(),
      ),
    );
    await settle(tester);
    expect(find.text('Mio, Tuo, Nostro'), findsOneWidget);

    await tester.tap(find.text('Salta'));
    await settle(tester);
    expect(find.text('Come volete iniziare?'), findsOneWidget);
    expect(find.text('Esplora la demo'), findsOneWidget);

    await tester.tap(find.text('Solo su questo telefono'));
    await settle(tester);
    expect(find.text('Chi siete?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('inserimento rapido di una spesa dal tastierino', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(languagePrefs());
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(
          AppDatabase(NativeDatabase.memory()),
        ),
        ...marketOverrides(FakeMarket()),
        ...updateOverrides(prefs, FakeGitHub()),
      ],
    );
    await tester.runAsync(
      () => container.read(onboardingServiceProvider).startDemo(),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FinCoupleApp(),
      ),
    );
    await settle(tester);

    final before = container
        .read(financeDataOrNullProvider)!
        .transactions
        .length;
    await tester.tap(find.text('Spesa veloce'));
    await settle(tester);
    expect(find.text('Nuovo movimento'), findsOneWidget);

    for (final key in ['1', '2', ',', '5']) {
      await tester.tap(find.text(key).last);
      await tester.pump();
    }
    expect(find.text('12,5'), findsOneWidget);
    await tester.tap(find.text('Alimentari'));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(AmountKeypad),
        matching: find.byIcon(AppIcons.check),
      ),
    );
    await settle(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await settle(tester);

    final data = container.read(financeDataOrNullProvider)!;
    expect(data.transactions.length, before + 1);
    expect(
      data.transactions.any(
        (t) => t.amountCents == 1250 && t.occurredOn == data.today,
      ),
      isTrue,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('stipendio confermato in un tocco e portafoglio titoli', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(languagePrefs());
    final prefs = await SharedPreferences.getInstance();
    final market = FakeMarket();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(
          AppDatabase(NativeDatabase.memory()),
        ),
        ...marketOverrides(market),
        ...updateOverrides(prefs, FakeGitHub()),
      ],
    );
    await tester.runAsync(
      () => container.read(onboardingServiceProvider).startDemo(),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FinCoupleApp(),
      ),
    );
    await settle(tester);

    // Card prioritaria: stipendio di Giulia del 27 novembre da confermare.
    expect(find.text('Giorno di stipendio!'), findsOneWidget);
    await tester.tap(find.textContaining('Conferma € 2.050,00'));
    // Le scritture sul database (reale, in memoria) chiedono tempo vero.
    for (var i = 0; i < 3; i++) {
      await settle(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
    }
    await settle(tester);
    expect(find.text('Giorno di stipendio!'), findsNothing);
    expect(
      find.text('Stipendio confermato: Budget libero e Capacità PAC aggiornati'),
      findsOneWidget,
    );
    var data = container.read(financeDataOrNullProvider)!;
    final confirmation = data.confirmations.single;
    expect(confirmation.amountCents, 205000);
    expect(confirmation.month, DateTime(data.today.year, data.today.month - 1));

    // Conto Titoli: posizioni con quotazioni (aggiornate dalle fonti finte).
    await tester.runAsync(
      () => container
          .read(marketQuotesControllerProvider.notifier)
          .refresh(force: true),
    );
    await settle(tester);
    expect(market.requestsTo('finance.yahoo.com'), greaterThan(0));
    data = container.read(financeDataOrNullProvider)!;
    final pac = data.accounts.firstWhere((a) => a.type.isInvestment);
    expect(data.portfolioOf(pac.id).positions, hasLength(3));
    expect(data.holdingsValueOf(pac.id), greaterThan(0));
    expect(
      data.balanceOf(pac.id),
      data.cashBalanceOf(pac.id) + data.holdingsValueOf(pac.id),
    );
    container.read(appRouterProvider).go('/accounts/${pac.id}');
    await settle(tester);
    expect(find.text('Portafoglio titoli'), findsOneWidget);
    expect(find.text('Apple Inc.'), findsOneWidget);
    await tester.ensureVisible(find.text('Apple Inc.'));
    await settle(tester);
    await tester.tap(find.text('Apple Inc.'));
    await settle(tester);
    expect(find.text('Acquista'), findsOneWidget);
    expect(find.text('Vendi'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 3));
  });
}
