import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/planned_notification.dart';

/// Notifiche locali per i promemoria intelligenti (spese da definire,
/// garanzie in scadenza, addebiti ricorrenti, scadenze degli obiettivi).
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String _lastSignature = '';

  static const _channelId = 'fincouple_reminders';
  static const _channelName = 'Promemoria FinCouple';

  Future<void> init() async {
    if (_ready || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      // App pensata per una coppia in Italia: fuso orario di riferimento.
      tz.setLocalLocation(tz.getLocation('Europe/Rome'));
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(settings: settings);
      _ready = true;
    } catch (e) {
      debugPrint('Notifiche non disponibili: $e');
    }
  }

  /// Chiede il permesso (Android 13+ e iOS). Restituisce true se concesso.
  Future<bool> requestPermission() async {
    if (!_ready) await init();
    if (!_ready) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios != null) {
        return await ios.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } catch (e) {
      debugPrint('Permesso notifiche: $e');
    }
    return false;
  }

  /// Riprogramma tutte le notifiche (idempotente: evita lavoro inutile se
  /// l'elenco non è cambiato).
  Future<void> reschedule(
    List<PlannedNotification> notifications, {
    required bool enabled,
  }) async {
    if (!_ready) return;
    final signature = enabled
        ? notifications
              .map((n) => '${n.key}@${n.date.toIso8601String()}:${n.title}')
              .join('|')
        : 'disabled';
    if (signature == _lastSignature) return;
    _lastSignature = signature;
    try {
      await _plugin.cancelAllPendingNotifications();
      if (!enabled) return;
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Scadenze, stime da convertire e garanzie',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      );
      final now = tz.TZDateTime.now(tz.local);
      for (final n in notifications) {
        var when = tz.TZDateTime(
          tz.local,
          n.date.year,
          n.date.month,
          n.date.day,
          9,
        );
        if (!when.isAfter(now)) {
          // Promemoria di oggi già passato l'orario: tra qualche minuto.
          if (n.date.year == now.year &&
              n.date.month == now.month &&
              n.date.day == now.day) {
            when = now.add(const Duration(minutes: 2));
          } else {
            continue;
          }
        }
        await _plugin.zonedSchedule(
          id: _idFor(n.key),
          scheduledDate: when,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: n.title,
          body: n.body,
        );
      }
    } catch (e) {
      debugPrint('Programmazione notifiche fallita: $e');
    }
  }

  Future<void> cancelAll() async {
    if (!_ready) return;
    _lastSignature = '';
    await _plugin.cancelAll();
  }

  /// Id numerico stabile a 31 bit derivato dalla chiave (FNV-1a).
  static int _idFor(String key) {
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
