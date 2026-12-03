import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/l10n/l10n.dart';
import 'core/providers/core_providers.dart';
import 'core/services/cloud_service.dart';
import 'core/services/notification_service.dart';
import 'features/app_update/data/update_background.dart';
import 'features/app_update/data/update_checker_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('it_IT');
  await initializeDateFormatting('en_US');

  final prefs = await SharedPreferences.getInstance();

  // Lingua salvata (Sistema / Italiano / Inglese) applicata prima del primo
  // frame: testi, date e importi (`€ 1.250,50` / `€1,250.50`).
  L10n.apply(
    L10n.resolve(
      AppLanguage.fromStorage(
        prefs.getString(SettingsController.kLanguage),
      ),
    ),
  );

  // Firebase è opzionale: senza google-services.json / GoogleService-Info.plist
  // l'app funziona comunque in modalità Demo e Locale.
  await CloudService.instance.initialize(prefs);

  await NotificationService.instance.init();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FinCoupleApp(),
    ),
  );

  // App aperta dalla notifica "nuova versione": apre il download su GitHub.
  unawaited(NotificationService.instance.handleLaunchFromNotification());
  // Controllo giornaliero degli aggiornamenti anche ad app chiusa (Android).
  unawaited(
    UpdateBackgroundScheduler.configure(
      enabled: prefs.getBool(UpdateCheckerService.kAutoCheck) ?? true,
    ),
  );
}
