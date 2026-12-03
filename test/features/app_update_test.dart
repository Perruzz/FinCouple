import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/core/theme/app_theme.dart';
import 'package:fincouple/core/theme/pastel_palette.dart';
import 'package:fincouple/features/app_update/application/update_providers.dart';
import 'package:fincouple/features/app_update/data/update_checker_service.dart';
import 'package:fincouple/features/app_update/domain/app_release.dart';
import 'package:fincouple/features/app_update/domain/app_version.dart';
import 'package:fincouple/features/app_update/presentation/update_settings_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';
import '../helpers/update_fakes.dart';

void main() {
  setUpAll(() async {
    Intl.defaultLocale = 'it_IT';
    await initializeDateFormatting('it_IT');
  });

  group('AppVersion (confronto semantico)', () {
    test('un tag più recente segnala l\'aggiornamento', () {
      expect(AppVersion.isNewer('v1.1.0', '1.0.0'), isTrue);
      expect(AppVersion.isNewer('v1.0.1', '1.0.0'), isTrue);
      expect(AppVersion.isNewer('v2.0.0', '1.9.9'), isTrue);
    });

    test('confronto numerico, non alfabetico', () {
      expect(AppVersion.isNewer('v1.10.0', '1.9.0'), isTrue);
      expect(AppVersion.isNewer('v1.9.0', '1.10.0'), isFalse);
      expect(AppVersion.isNewer('v1.0.10', '1.0.9'), isTrue);
    });

    test('stessa versione o precedente: nessun aggiornamento', () {
      expect(AppVersion.isNewer('v1.0.0', '1.0.0'), isFalse);
      expect(AppVersion.isNewer('v0.9.0', '1.0.0'), isFalse);
    });

    test('i metadati di build vengono ignorati', () {
      expect(AppVersion.isNewer('v1.0.0', '1.0.0+1'), isFalse);
      expect(AppVersion.isNewer('v1.0.0+9', '1.0.0+1'), isFalse);
      expect(AppVersion.isNewer('v1.0.1', '1.0.0+42'), isTrue);
    });

    test('pre-release: precedono la versione finale', () {
      expect(AppVersion.isNewer('v1.1.0-beta.1', '1.0.0'), isTrue);
      expect(AppVersion.isNewer('v1.0.0-rc.1', '1.0.0'), isFalse);
      expect(AppVersion.isNewer('v1.1.0', '1.1.0-beta.2'), isTrue);
    });

    test('prefisso v/V, spazi e versioni abbreviate', () {
      expect(AppVersion.tryParse(' V1.2 ')?.toString(), '1.2.0');
      expect(AppVersion.tryParse('v2')?.toString(), '2.0.0');
      expect(AppVersion.isNewer('v1.1', '1.0.5'), isTrue);
      expect(AppVersion.label(AppVersion.tryParse('1.0.0+7')!), 'v1.0.0');
    });

    test('valori non validi non segnalano mai aggiornamenti', () {
      expect(AppVersion.tryParse('latest'), isNull);
      expect(AppVersion.tryParse(''), isNull);
      expect(AppVersion.tryParse('1.0.0.0'), isNull);
      expect(AppVersion.isNewer('nightly', '1.0.0'), isFalse);
      expect(AppVersion.isNewer('v9.0.0', null), isFalse);
    });
  });

  group('AppRelease da GitHub', () {
    test('legge tag, note e APK allegato', () {
      final release = AppRelease.fromGitHub(
        githubRelease('v1.1.0', withApk: true),
      )!;
      expect(release.label, 'v1.1.0');
      expect(release.notes, contains('Icone vettoriali'));
      expect(release.apkUrl, endsWith('FinCouple-v1.1.0.apk'));
      expect(release.downloadUrl(android: true), release.apkUrl);
      expect(release.downloadUrl(android: false), release.htmlUrl);
    });

    test('senza APK il download porta alla pagina della release', () {
      final release = AppRelease.fromGitHub(githubRelease('v1.1.0'))!;
      expect(release.apkUrl, isNull);
      expect(
        release.downloadUrl(android: true),
        'https://github.com/Perruzz/FinCouple/releases/tag/v1.1.0',
      );
    });

    test('bozze, pre-release e tag non semantici vengono scartati', () {
      expect(
        AppRelease.fromGitHub(githubRelease('v1.2.0', prerelease: true)),
        isNull,
      );
      expect(AppRelease.fromGitHub(githubRelease('nightly')), isNull);
      expect(AppRelease.fromGitHub({'name': 'senza tag'}), isNull);
    });
  });

  group('UpdateCheckerService', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test(
      'nuova release: aggiornamento disponibile e salvato in locale',
      () async {
        final github = FakeGitHub(latestTag: 'v1.1.0');
        final now = DateTime(2026, 12, 3, 10);
        final service = github.service(prefs, clock: () => now);

        final result = await service.check();

        expect(result.status, UpdateCheckStatus.updateAvailable);
        expect(result.release!.label, 'v1.1.0');
        expect(service.lastCheck, now);
        expect(service.cachedUpdate?.tagName, 'v1.1.0');
        expect(service.cachedUpdate?.notes, contains('Novità'));
      },
    );

    test('stessa versione: aggiornato e nessuna copia in cache', () async {
      final github = FakeGitHub(latestTag: 'v1.0.0');
      final service = github.service(prefs, installed: '1.0.0');
      await prefs.setString(
        UpdateCheckerService.kLatestRelease,
        '{"tag_name":"v1.0.0"}',
      );

      final result = await service.check();

      expect(result.status, UpdateCheckStatus.upToDate);
      expect(service.cachedUpdate, isNull);
    });

    test('repository senza release: 404 gestito in silenzio', () async {
      final service = FakeGitHub().service(prefs);
      final result = await service.check();
      expect(result.status, UpdateCheckStatus.noReleases);
      expect(service.lastCheck, isNotNull);
    });

    test(
      'offline: esito silenzioso e nuovo tentativo al prossimo avvio',
      () async {
        final service = FakeGitHub(
          latestTag: 'v1.1.0',
          offline: true,
        ).service(prefs);
        final result = await service.check();
        expect(result.status, UpdateCheckStatus.failed);
        expect(result.message, isNotNull);
        expect(service.lastCheck, isNull);
        expect(service.isCheckDue, isTrue);
      },
    );

    test(
      'rate limit: errore silenzioso ma niente richieste a raffica',
      () async {
        final service = FakeGitHub(
          latestTag: 'v1.1.0',
          statusCode: 403,
        ).service(prefs);
        final result = await service.check();
        expect(result.status, UpdateCheckStatus.failed);
        expect(service.isCheckDue, isFalse);
      },
    );

    test('controllo dovuto solo dopo 24 ore', () async {
      var now = DateTime(2026, 12, 3, 9);
      final service = FakeGitHub(latestTag: 'v1.0.0')
          .service(prefs, clock: () => now);
      expect(service.isCheckDue, isTrue);
      await service.check();
      expect(service.isCheckDue, isFalse);
      now = now.add(const Duration(hours: 23, minutes: 59));
      expect(service.isCheckDue, isFalse);
      now = now.add(const Duration(minutes: 1));
      expect(service.isCheckDue, isTrue);
    });

    test('ogni versione si notifica una sola volta', () async {
      final service = FakeGitHub(latestTag: 'v1.1.0').service(prefs);
      final release = (await service.check()).release!;
      expect(service.shouldNotify(release), isTrue);
      await service.markNotified(release);
      expect(service.lastNotifiedTag, 'v1.1.0');
      expect(service.shouldNotify(release), isFalse);
    });
  });

  group('UpdateController', () {
    late SharedPreferences prefs;
    late FakeGitHub github;
    late List<String> alerts;
    late DateTime now;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      github = FakeGitHub(latestTag: 'v1.1.0');
      alerts = [];
      now = DateTime(2026, 12, 3, 9);
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          updateCheckerServiceProvider.overrideWith(
            (ref) async => github.service(prefs, clock: () => now),
          ),
          updateAlertProvider.overrideWithValue(
            (release) async => alerts.add(release.tagName),
          ),
        ],
      );
      addTearDown(container.dispose);
    });

    test('all\'avvio notifica la nuova versione una sola volta', () async {
      final controller = container.read(updateControllerProvider.notifier);

      await controller.checkIfDue();
      expect(alerts, ['v1.1.0']);
      expect(container.read(updateControllerProvider).showBanner, isTrue);

      // Entro 24 ore nessuna nuova richiesta.
      await controller.checkIfDue();
      expect(github.requests, 1);

      // Il giorno dopo si ricontrolla, ma lo stesso tag non si rinotifica.
      now = now.add(const Duration(days: 1));
      await controller.checkIfDue();
      expect(github.requests, 2);
      expect(alerts, ['v1.1.0']);

      // Una release successiva produce una nuova notifica.
      github.latestTag = 'v1.2.0';
      now = now.add(const Duration(days: 1));
      await controller.checkIfDue();
      expect(alerts, ['v1.1.0', 'v1.2.0']);
    });

    test('controllo automatico disattivato: nessuna richiesta', () async {
      await prefs.setBool(UpdateCheckerService.kAutoCheck, false);
      await container.read(updateControllerProvider.notifier).checkIfDue();
      expect(github.requests, 0);
      expect(alerts, isEmpty);
    });

    test('il banner chiuso resta nascosto per quella versione', () async {
      final controller = container.read(updateControllerProvider.notifier);
      await controller.checkIfDue();
      await controller.dismissBanner();
      expect(container.read(updateControllerProvider).showBanner, isFalse);
      expect(prefs.getString(UpdateCheckerService.kDismissedTag), 'v1.1.0');
    });

    test('il controllo manuale non invia notifiche di sistema', () async {
      final result = await container
          .read(updateControllerProvider.notifier)
          .checkNow();
      expect(result?.hasUpdate, isTrue);
      expect(alerts, isEmpty);
      expect(
        container.read(updateControllerProvider).available?.label,
        'v1.1.0',
      );
    });
  });

  testWidgets('card Aggiornamenti app: versione, controllo e changelog', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final github = FakeGitHub(latestTag: 'v1.1.0');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          updateCheckerServiceProvider.overrideWith(
            (ref) async => github.service(prefs),
          ),
          updateAlertProvider.overrideWithValue((_) async {}),
        ],
        child: localizedApp(
          theme: AppTheme.build(PastelPalette.matchaSage, Brightness.light),
          home: const Scaffold(
            body: SingleChildScrollView(child: UpdateSettingsCard()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Aggiornamenti app'), findsOneWidget);
    expect(find.text('Versione installata v1.0.0'), findsOneWidget);
    expect(find.text('Ultimo controllo: mai'), findsOneWidget);

    await tester.tap(find.text('Controlla aggiornamenti'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(github.requests, 1);
    expect(find.text('Nuova versione disponibile'), findsOneWidget);
    expect(find.text('Scarica aggiornamento su GitHub'), findsOneWidget);
    expect(find.textContaining('Icone vettoriali'), findsOneWidget);
    expect(find.textContaining('Ultimo controllo: Oggi alle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
