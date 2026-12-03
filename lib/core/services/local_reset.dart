import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/core_providers.dart';
import '../sync/sync_providers.dart';
import 'cloud_service.dart';
import 'local_data_cleaner.dart';
import 'notification_service.dart';

/// Svuota questo telefono in modo sicuro e torna all'onboarding: usato da
/// "Esci dalla demo", "Cancella i dati locali", logout dal cloud e passaggio
/// al cloud.
///
/// L'ordine conta: prima si ferma la sincronizzazione (altrimenti i listener
/// in tempo reale reinserirebbero i dati appena cancellati), poi si svuotano
/// database, cursori, foto e notifiche, infine si azzera la sessione. I
/// riferimenti vengono letti subito perché il widget chiamante viene smontato
/// quando il router torna all'onboarding.
Future<void> resetThisDevice(WidgetRef ref, {bool signOut = false}) async {
  final prefs = ref.read(sharedPreferencesProvider);
  final repository = ref.read(financeRepositoryProvider);
  final sync = ref.read(syncControllerProvider.notifier);
  final session = ref.read(sessionControllerProvider.notifier);

  if (signOut) await CloudService.instance.signOut(prefs);
  await sync.shutdown();
  // wipeAll azzera anche i cursori di sincronizzazione (vedi onWipe).
  await repository.wipeAll();
  await LocalDataCleaner.deleteReceiptPhotos();
  await NotificationService.instance.cancelAll();
  await session.reset();
}
