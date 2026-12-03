import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/services/notification_service.dart';
import 'update_checker_service.dart';

const _uniqueName = 'fincouple-daily-update-check';
const _taskName = 'fincouple.update-check';

/// Entry point del controllo giornaliero eseguito da WorkManager (Android) in
/// un isolate separato, anche ad app chiusa.
@pragma('vm:entry-point')
void updateCheckDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    DartPluginRegistrant.ensureInitialized();
    final client = http.Client();
    try {
      final prefs = await SharedPreferences.getInstance();
      // L'isolate principale potrebbe aver scritto da poco (es. tag notificato).
      await prefs.reload();
      // Notifica nella lingua scelta nell'app (isolate separato: va riletta).
      L10n.apply(
        L10n.resolve(
          AppLanguage.fromStorage(prefs.getString(L10n.preferenceKey)),
        ),
      );
      final info = await PackageInfo.fromPlatform();
      final service = UpdateCheckerService(
        client: client,
        prefs: prefs,
        installedVersion: info.version,
      );
      if (!service.autoCheckEnabled) return true;
      final result = await service.check();
      final release = result.release;
      if (result.hasUpdate &&
          release != null &&
          service.shouldNotify(release)) {
        await NotificationService.instance.showUpdateAvailable(
          versionLabel: release.label,
          url: release.downloadUrl(android: true),
        );
        await service.markNotified(release);
      }
    } catch (e) {
      debugPrint('Controllo aggiornamenti in background non riuscito: $e');
    } finally {
      client.close();
    }
    // Sempre "riuscito": il prossimo tentativo è il giorno dopo, senza retry.
    return true;
  });
}

/// Pianifica il controllo giornaliero degli aggiornamenti (solo Android: su
/// iOS il controllo avviene all'avvio e al ritorno in primo piano).
abstract final class UpdateBackgroundScheduler {
  static bool _initialized = false;

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Attiva o disattiva il task periodico (idempotente).
  static Future<void> configure({required bool enabled}) async {
    if (!isSupported) return;
    try {
      if (!_initialized) {
        await Workmanager().initialize(updateCheckDispatcher);
        _initialized = true;
      }
      if (enabled) {
        await Workmanager().registerPeriodicTask(
          _uniqueName,
          _taskName,
          frequency: UpdateCheckerService.checkInterval,
          initialDelay: const Duration(hours: 1),
          constraints: Constraints(networkType: NetworkType.connected),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          backoffPolicy: BackoffPolicy.linear,
          backoffPolicyDelay: const Duration(hours: 1),
        );
      } else {
        await Workmanager().cancelByUniqueName(_uniqueName);
      }
    } catch (e) {
      debugPrint('Task giornaliero degli aggiornamenti non configurato: $e');
    }
  }
}
