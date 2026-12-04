import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/app.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/core/providers/data_providers.dart';
import 'package:fincouple/core/router/app_router.dart';
import 'package:fincouple/features/dashboard/presentation/home_screen.dart';
import 'package:fincouple/features/onboarding/application/onboarding_service.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';
import '../helpers/market_fakes.dart';
import '../helpers/update_fakes.dart';

/// Lingua, tema e Privacy Occhio sull'app completa in modalità demo.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('it_IT');
    await initializeDateFormatting('en_US');
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  setUp(() => useLanguage(L10n.italian));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Avvia la demo con le preferenze indicate e monta l'app.
  Future<ProviderContainer> startDemo(
    WidgetTester tester,
    Map<String, Object> prefsValues, {
    Size logicalSize = const Size(393, 852),
  }) async {
    tester.view.physicalSize = logicalSize * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(prefsValues);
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
    // La demo nasce nella lingua scelta (come all'avvio dell'app).
    useLanguage(
      L10n.resolve(
        AppLanguage.fromStorage(prefsValues[L10n.preferenceKey] as String?),
      ),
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
    return container;
  }

  Future<void> shutDown(WidgetTester tester, ProviderContainer c) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    await tester.pump(const Duration(seconds: 3));
  }

  List<String> routesOf(ProviderContainer c) {
    final data = c.read(financeDataOrNullProvider)!;
    return [
      '/home',
      '/transactions',
      '/transactions/${data.transactions.first.id}',
      '/calendar',
      '/calendar/scheduled/${data.scheduled.first.id}',
      '/goals',
      '/goals/${data.goals.first.id}',
      '/goals/simulator',
      '/couple',
      '/couple/invite',
      '/analytics',
      '/import',
      '/net-worth',
      '/accounts/${data.accounts.firstWhere((a) => a.type.isInvestment).id}',
      '/receipts',
      '/settings',
      '/settings/profile',
      '/settings/accounts',
      '/settings/incomes',
      '/settings/recurring',
      '/settings/split',
      '/settings/theme',
      '/settings/language',
      '/settings/security',
      '/settings/cloud',
      '/settings/data',
      '/home',
    ];
  }

  testWidgets('lingua e tema cambiano dal vivo, senza perdere la schermata', (
    tester,
  ) async {
    final c = await startDemo(tester, languagePrefs());
    final router = c.read(appRouterProvider);
    expect(find.text('Budget libero'), findsOneWidget);
    expect(find.text('Movimenti'), findsWidgets);

    router.go('/settings/language');
    await settle(tester);
    await tester.tap(find.text('English'));
    await settle(tester);
    // In demo viene proposta la rigenerazione dei dati nella nuova lingua.
    expect(find.text('Translate the demo data too?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    // Stessa schermata, già tradotta.
    expect(find.text('Language'), findsWidgets);
    expect(
      c.read(sharedPreferencesProvider).getString(L10n.preferenceKey),
      'en',
    );

    router.go('/home');
    await settle(tester);
    expect(find.text('Free budget'), findsOneWidget);
    // Barra inferiore: etichetta breve, su una riga.
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Budget libero'), findsNothing);
    // Importi in formato inglese: €1,234.56.
    expect(find.textContaining(RegExp(r'€\d')), findsWidgets);

    final settings = c.read(settingsControllerProvider.notifier);
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(HomeScreen))).brightness;

    await settings.setThemeMode(ThemeMode.dark);
    await settle(tester);
    expect(brightness(), Brightness.dark);

    await settings.setThemeMode(ThemeMode.light);
    await settle(tester);
    expect(brightness(), Brightness.light);

    // Sistema: segue la luminosità del telefono.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await settings.setThemeMode(ThemeMode.system);
    await settle(tester);
    expect(brightness(), Brightness.dark);
    expect(tester.takeException(), isNull);

    // Ritorno all'italiano.
    await settings.setLanguage(AppLanguage.italian);
    await settle(tester);
    expect(find.text('Budget libero'), findsOneWidget);
    await shutDown(tester, c);
  });

  testWidgets('Privacy Occhio: nessun importo in chiaro nelle schermate', (
    tester,
  ) async {
    final c = await startDemo(tester, {
      ...languagePrefs(),
      'settings.privacy_mode': true,
    });
    final router = c.read(appRouterProvider);
    final amount = RegExp(r'€\s?[0-9]');
    // Le schermate con importi d'esempio fissi (ripartizione su € 100,
    // anteprima dei formati) non mostrano dati della coppia.
    const samples = {'/settings/split', '/settings/language'};
    for (final route in routesOf(c).where((r) => !samples.contains(r))) {
      router.go(route);
      await settle(tester);
      final leaks = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((t) => t.text.toPlainText())
          .where(amount.hasMatch)
          .toList();
      expect(leaks, isEmpty, reason: route);
    }
    expect(tester.takeException(), isNull);
    await shutDown(tester, c);
  });

  testWidgets('cambio scheda all\'indietro: la scheda lasciata scompare', (
    tester,
  ) async {
    final c = await startDemo(tester, languagePrefs());
    final router = c.read(appRouterProvider);
    double opacityOf(int branch) => tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.byKey(ValueKey('branch-$branch')),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    router.go('/goals');
    await settle(tester);
    expect(opacityOf(3), 1);
    // Obiettivi (3) sta sopra Calendario (2) nello Stack delle schede.
    router.go('/calendar');
    await settle(tester);
    expect(opacityOf(2), 1);
    expect(opacityOf(3), 0, reason: 'Obiettivi coprirebbe il Calendario');
    router.go('/home');
    await settle(tester);
    expect(opacityOf(0), 1);
    expect(opacityOf(2), 0);
    await shutDown(tester, c);
  });

  for (final language in [AppLanguage.italian, AppLanguage.english]) {
    testWidgets(
      'schermo stretto (320 pt) in ${language.storageKey}: nessun overflow',
      (tester) async {
        final c = await startDemo(
          tester,
          languagePrefs(language),
          logicalSize: const Size(320, 568),
        );
        // Etichette della barra inferiore su una sola riga ("Transactions"
        // andava a capo anche su iPhone 17).
        final labels = find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byType(Text),
        );
        expect(labels, findsNWidgets(5));
        for (final element in labels.evaluate()) {
          final label = (element.widget as Text).data!;
          final paragraph = element.renderObject! as RenderParagraph;
          final lines = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: label.length),
              )
              .map((box) => box.top)
              .toSet();
          expect(lines, hasLength(1), reason: '"$label" va a capo');
        }

        final router = c.read(appRouterProvider);
        for (final route in routesOf(c)) {
          router.go(route);
          await settle(tester);
          expect(tester.takeException(), isNull, reason: route);
          if (route != '/couple') continue;
          // Schede della Coppia: testo intero ("Shopping list" era tagliato).
          final tabLabels = find.descendant(
            of: find.byType(TabBar),
            matching: find.byType(Text),
          );
          expect(tabLabels, findsNWidgets(3));
          for (final element in tabLabels.evaluate()) {
            final paragraph = element.renderObject! as RenderParagraph;
            expect(
              paragraph.getMaxIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(paragraph.size.width + 0.5),
              reason: '"${(element.widget as Text).data}" è tagliato',
            );
          }
        }
        // Inserimento rapido: il bottom sheet più denso.
        await tester.tap(find.byType(FloatingActionButton).first);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'quick add');
        await shutDown(tester, c);
      },
    );
  }
}
