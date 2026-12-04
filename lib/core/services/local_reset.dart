import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/salary/application/salary_service.dart';
import '../providers/core_providers.dart';
import '../sync/sync_providers.dart';
import 'cloud_service.dart';
import 'home_widget_service.dart';
import 'local_data_cleaner.dart';
import 'notification_service.dart';

/// Svuota questo telefono in modo sicuro e torna all'onboarding: usato da
/// "Esci dalla demo", "Cancella i dati locali", logout dal cloud e passaggio
/// al cloud.
///
/// L'ordine conta: prima si ferma la sincronizzazione (altrimenti i listener
/// in tempo reale reinserirebbero i dati appena cancellati o genererebbero
/// errori di permessi al sign-out), poi si effettua l'eventuale logout cloud,
/// si svuotano database, cursori, preferenze locali, foto, export temporanei
/// e notifiche, infine si azzera la sessione.
Future<void> resetThisDevice(WidgetRef ref, {bool signOut = false}) async {
  final prefs = ref.read(sharedPreferencesProvider);
  final repository = ref.read(financeRepositoryProvider);
  final sync = ref.read(syncControllerProvider.notifier);
  final session = ref.read(sessionControllerProvider.notifier);
  final settings = ref.read(settingsControllerProvider.notifier);
  final snooze = ref.read(salarySnoozeProvider.notifier);

  await sync.shutdown();
  if (signOut) await CloudService.instance.signOut(prefs);
  // wipeAll azzera anche i cursori di sincronizzazione (vedi onWipe).
  await repository.wipeAll();
  await settings.clearQuickAddHistory();
  await snooze.clear();
  await LocalDataCleaner.deleteReceiptPhotos();
  await LocalDataCleaner.deleteTempExports();
  await NotificationService.instance.cancelAll();
  await HomeWidgetService.instance.clear();
  await session.reset();
}
