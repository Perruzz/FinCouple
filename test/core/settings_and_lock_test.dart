import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/l10n/l10n.dart';
import 'package:fincouple/core/l10n/locale_providers.dart';
import 'package:fincouple/core/providers/core_providers.dart';
import 'package:fincouple/core/services/app_lock.dart';
import 'package:fincouple/core/services/privacy_shield_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(
  Map<String, Object> prefsValues, {
  Locale device = const Locale('it', 'IT'),
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(
        AppDatabase(NativeDatabase.memory()),
      ),
      deviceLocaleProvider.overrideWith(() => _FixedDeviceLocale(device)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

class _FixedDeviceLocale extends DeviceLocale {
  _FixedDeviceLocale(this.initial);

  final Locale initial;

  @override
  Locale build() => initial;
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDown(() => L10n.apply(L10n.italian));

  group('tema Sistema / Chiaro / Scuro', () {
    test('di default segue il sistema', () async {
      final c = await _container({});
      expect(c.read(settingsControllerProvider).themeMode, ThemeMode.system);
    });

    test('la scelta è salvata in locale e riletta al riavvio', () async {
      final c = await _container({});
      await c
          .read(settingsControllerProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      expect(c.read(settingsControllerProvider).themeMode, ThemeMode.dark);
      final prefs = c.read(sharedPreferencesProvider);
      expect(prefs.getString('settings.theme_mode'), 'dark');

      final restarted = await _container({'settings.theme_mode': 'light'});
      expect(
        restarted.read(settingsControllerProvider).themeMode,
        ThemeMode.light,
      );
    });
  });

  group('lingua Sistema / Italiano / Inglese', () {
    test('Sistema con telefono in inglese → inglese', () async {
      final c = await _container({}, device: const Locale('en', 'US'));
      expect(c.read(appLocaleProvider), L10n.english);
      expect(L10n.isEnglish, isTrue);
      expect(L10n.current.navTransactions, 'Transactions');
    });

    test('Sistema con lingua non supportata → italiano', () async {
      final c = await _container({}, device: const Locale('es', 'ES'));
      expect(c.read(appLocaleProvider), L10n.italian);
      expect(L10n.current.navTransactions, 'Movimenti');
    });

    test('la scelta esplicita vince sul telefono ed è persistente', () async {
      final c = await _container({}, device: const Locale('it', 'IT'));
      expect(c.read(appLocaleProvider), L10n.italian);
      await c
          .read(settingsControllerProvider.notifier)
          .setLanguage(AppLanguage.english);
      expect(c.read(appLocaleProvider), L10n.english);
      expect(
        c.read(sharedPreferencesProvider).getString(L10n.preferenceKey),
        'en',
      );

      final restarted = await _container({
        L10n.preferenceKey: 'en',
      }, device: const Locale('it', 'IT'));
      expect(restarted.read(appLocaleProvider), L10n.english);
    });

    test('cambio della lingua del telefono con preferenza Sistema', () async {
      final c = await _container({}, device: const Locale('it', 'IT'));
      expect(c.read(appLocaleProvider), L10n.italian);
      c.read(deviceLocaleProvider.notifier).update(const Locale('en', 'GB'));
      expect(c.read(appLocaleProvider), L10n.english);
    });
  });

  group('blocco biometrico e ciclo di vita', () {
    Future<ProviderContainer> locked({int delay = 0}) => _container({
      'settings.biometric_lock': true,
      'settings.lock_delay': delay,
    });

    test('scatta all\'apertura a freddo solo se attivo', () async {
      expect((await locked()).read(appLockProvider).locked, isTrue);
      final off = await _container({});
      expect(off.read(appLockProvider).locked, isFalse);
      off.read(appLockProvider.notifier)
        ..onBackground()
        ..onForeground();
      expect(off.read(appLockProvider).locked, isFalse);
    });

    test('di default si riblocca a ogni ritorno dal background', () async {
      final c = await locked();
      final lock = c.read(appLockProvider.notifier)..unlockWithoutAuth();
      expect(c.read(appLockProvider).locked, isFalse);
      lock
        ..onInactive()
        ..onBackground();
      // In background l'anteprima delle app recenti è coperta.
      expect(c.read(appLockProvider).covered, isTrue);
      lock.onForeground();
      expect(c.read(appLockProvider).locked, isTrue);
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('con un ritardo, un rientro rapido non blocca', () async {
      final c = await locked(delay: 60);
      final lock = c.read(appLockProvider.notifier)..unlockWithoutAuth();
      lock
        ..onBackground()
        ..onForeground();
      expect(c.read(appLockProvider).locked, isFalse);
    });

    test('il solo stato inactive copre ma non blocca', () async {
      final c = await locked();
      final lock = c.read(appLockProvider.notifier)..unlockWithoutAuth();
      lock.onInactive();
      expect(c.read(appLockProvider).covered, isTrue);
      lock.onForeground();
      expect(c.read(appLockProvider).locked, isFalse);
      expect(c.read(appLockProvider).covered, isFalse);
    });

    test('fotocamera e condivisione non fanno scattare il blocco', () async {
      final c = await locked();
      final lock = c.read(appLockProvider.notifier)..unlockWithoutAuth();
      await lock.suspendWhile(() async {
        lock
          ..onInactive()
          ..onBackground()
          ..onForeground();
      });
      expect(c.read(appLockProvider).locked, isFalse);
      expect(c.read(appLockProvider).covered, isFalse);
      // Finito il flusso esterno, il blocco torna a funzionare.
      lock
        ..onBackground()
        ..onForeground();
      expect(c.read(appLockProvider).locked, isTrue);
    });
  });

  test('svuotare il database azzera i cursori di sincronizzazione', () async {
    final c = await _container({
      'sync.couple.partner.cursor.tx:acc-1': '2026-12-01T10:00:00Z',
      'sync.couple.partner.pending_uploads': <String>['r1'],
      'settings.palette': 'skySerene',
    });
    await c.read(financeRepositoryProvider).wipeAll();
    final prefs = c.read(sharedPreferencesProvider);
    expect(prefs.getKeys().where((k) => k.startsWith('sync.')), isEmpty);
    // Le preferenze dell'utente restano.
    expect(prefs.getString('settings.palette'), 'skySerene');
  });

  group('PrivacyShieldService', () {
    const channel = MethodChannel('com.fincouple.app/privacy');

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      PrivacyShieldService.instance.reset();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      PrivacyShieldService.instance.reset();
    });

    test('aggiorna lo stato solo dopo successo del canale nativo e ritenta su errore', () async {
      var calls = 0;
      var shouldFail = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls++;
            if (shouldFail) {
              throw PlatformException(code: 'NOT_READY', message: 'not ready');
            }
            return null;
          });

      // Primo tentativo fallito: _lastEnabled non deve essere memorizzato.
      expect(await PrivacyShieldService.instance.setEnabled(true), isFalse);
      expect(PrivacyShieldService.instance.lastApplied, isNull);
      expect(calls, 1);

      // Anche con canale assente (MissingPluginException) lo stato resta pulito.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      expect(await PrivacyShieldService.instance.setEnabled(true), isFalse);
      expect(PrivacyShieldService.instance.lastApplied, isNull);

      // Canale pronto: il retry riesce e memorizza lo stato.
      shouldFail = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls++;
            return null;
          });
      expect(await PrivacyShieldService.instance.setEnabled(true), isTrue);
      expect(PrivacyShieldService.instance.lastApplied, isTrue);
      expect(calls, 2);

      // Chiamata ripetuta con lo stesso stato: deduplicata (nessuna nuova invocazione).
      expect(await PrivacyShieldService.instance.setEnabled(true), isTrue);
      expect(calls, 2);
    });
  });
}
