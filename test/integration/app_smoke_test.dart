import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/app.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/core/providers/data_providers.dart';
import 'package:fincouple/core/router/app_router.dart';
import 'package:fincouple/core/theme/app_icons.dart';
import 'package:fincouple/features/onboarding/application/onboarding_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';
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
    expect(find.text('Budget libero'), findsOneWidget);
    expect(find.text('Liquidità reale'), findsOneWidget);

    // Controllo aggiornamenti all'avvio: banner in Home e una sola notifica.
    expect(find.text('FinCouple v9.9.9 è disponibile'), findsOneWidget);
    expect(alerts, ['v9.9.9']);

    final router = container.read(appRouterProvider);
    final data = container.read(financeDataOrNullProvider)!;
    final goal = data.goals.first;
    final tx = data.transactions.first;
    final scheduled = data.scheduled.first;
    final routes = [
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
    await tester.tap(find.byIcon(AppIcons.check));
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
}
