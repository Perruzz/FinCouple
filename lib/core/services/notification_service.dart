import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

import '../domain/planned_notification.dart';
import '../l10n/l10n.dart';

/// Notifiche locali per i promemoria intelligenti (spese da definire,
/// garanzie in scadenza, addebiti ricorrenti, scadenze degli obiettivi) e per
/// le nuove versioni dell'app pubblicate su GitHub.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String _lastSignature = '';

  static const _channelId = 'fincouple_reminders';
  static const _updatesChannelId = 'fincouple_updates';

  /// Id fisso: una nuova release sostituisce l'avviso precedente.
  static const updateNotificationId = 0x0F1C0001;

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
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onTap,
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifiche non disponibili: $e');
    }
  }

  /// App aperta toccando una notifica (es. "nuova versione disponibile").
  Future<void> handleLaunchFromNotification() async {
    if (!_ready) return;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp ?? false) {
        await _openPayload(details?.notificationResponse?.payload);
      }
    } catch (e) {
      debugPrint('Avvio da notifica: $e');
    }
  }

  static void _onTap(NotificationResponse response) {
    unawaited(_openPayload(response.payload));
  }

  /// I payload delle notifiche di aggiornamento sono link GitHub (https).
  static Future<void> _openPayload(String? payload) async {
    final uri = payload == null ? null : Uri.tryParse(payload);
    if (uri == null || uri.scheme != 'https') return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Apertura link non riuscita: $e');
    }
  }

  /// Avvisa che su GitHub è disponibile una nuova versione: toccando la
  /// notifica si apre il download (APK su Android o pagina della release).
  Future<void> showUpdateAvailable({
    required String versionLabel,
    required String url,
  }) async {
    if (!_ready) await init();
    if (!_ready) return;
    try {
      final l10n = L10n.current;
      await _plugin.show(
        id: updateNotificationId,
        title: l10n.notifUpdateTitle,
        body: l10n.notifUpdateBody(versionLabel),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _updatesChannelId,
            l10n.notifUpdatesChannel,
            channelDescription: l10n.notifUpdatesChannelDesc,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: url,
      );
    } catch (e) {
      debugPrint('Notifica di aggiornamento non inviata: $e');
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
  /// l'elenco non è cambiato). Con [clearDelivered] rimuove anche le
  /// notifiche già visualizzate nel centro notifiche (es. Privacy Occhio).
  Future<void> reschedule(
    List<PlannedNotification> notifications, {
    required bool enabled,
    bool clearDelivered = false,
  }) async {
    if (!_ready) return;
    final signature = enabled
        ? notifications
              .map(
                (n) =>
                    '${n.key}@${n.date.toIso8601String()}:${n.title}:${n.body}',
              )
              .join('|')
        : 'disabled';
    if (!clearDelivered && signature == _lastSignature) return;
    _lastSignature = signature;
    try {
      if (clearDelivered) {
        await _plugin.cancelAll();
      } else {
        await _plugin.cancelAllPendingNotifications();
      }
      if (!enabled) return;
      final l10n = L10n.current;
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.notifRemindersChannel,
          channelDescription: l10n.notifRemindersChannelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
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
          if (n.allowLate &&
              n.date.year == now.year &&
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
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}
