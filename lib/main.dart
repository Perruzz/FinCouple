import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/core_providers.dart';
import 'core/services/cloud_service.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lingua e formati numerici italiani (€ 1.250,50).
  Intl.defaultLocale = 'it_IT';
  await initializeDateFormatting('it_IT');

  final prefs = await SharedPreferences.getInstance();

  // Supabase è opzionale: senza chiavi l'app funziona in modalità Demo/Locale.
  final config = SupabaseConfig.resolve(prefs);
  if (config.isValid) {
    try {
      await CloudService.instance.initialize(config);
    } catch (e) {
      debugPrint('Supabase non inizializzato: $e');
    }
  }

  await NotificationService.instance.init();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FinCoupleApp(),
    ),
  );
}
