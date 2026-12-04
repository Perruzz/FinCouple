import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/services/notification_service.dart';
import '../data/update_background.dart';
import '../data/update_checker_service.dart';
import '../domain/app_release.dart';

part 'update_providers.g.dart';

/// Servizio di controllo degli aggiornamenti (versione da package_info_plus).
@Riverpod(keepAlive: true)
Future<UpdateCheckerService> updateCheckerService(Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  final client = http.Client();
  ref.onDispose(client.close);
  return UpdateCheckerService(
    client: client,
    prefs: ref.watch(sharedPreferencesProvider),
    installedVersion: info.version,
  );
}

/// Come avvisare l'utente di una nuova release (notifica locale di sistema).
typedef UpdateAlert = Future<void> Function(AppRelease release);

@Riverpod(keepAlive: true)
UpdateAlert updateAlert(Ref ref) =>
    (release) => NotificationService.instance.showUpdateAvailable(
      versionLabel: release.label,
      url: release.downloadUrl(android: isAndroid),
    );

/// Piattaforma Android (per scegliere l'APK come download diretto).
bool get isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Stato della card "Aggiornamenti App" e del banner in Home.
@immutable
class UpdateState {
  const UpdateState({
    this.installedVersion,
    this.lastCheck,
    this.available,
    this.autoCheck = true,
    this.dismissedTag,
    this.checking = false,
  });

  /// Versione installata, es. `1.0.0` (null finché non è nota).
  final String? installedVersion;
  final DateTime? lastCheck;

  /// Release più recente della versione installata, se presente.
  final AppRelease? available;
  final bool autoCheck;
  final String? dismissedTag;
  final bool checking;

  String get installedLabel =>
      installedVersion == null ? '—' : 'v$installedVersion';

  /// Banner discreto in Home: nuova versione non ancora "chiusa".
  bool get showBanner =>
      available != null && available!.tagName != dismissedTag;

  UpdateState copyWith({
    String? installedVersion,
    DateTime? lastCheck,
    AppRelease? available,
    bool clearAvailable = false,
    bool? autoCheck,
    String? dismissedTag,
    bool? checking,
  }) => UpdateState(
    installedVersion: installedVersion ?? this.installedVersion,
    lastCheck: lastCheck ?? this.lastCheck,
    available: clearAvailable ? null : (available ?? this.available),
    autoCheck: autoCheck ?? this.autoCheck,
    dismissedTag: dismissedTag ?? this.dismissedTag,
    checking: checking ?? this.checking,
  );
}

/// Orchestra i controlli: manuale (Impostazioni), all'avvio e al ritorno in
/// primo piano se sono passate 24 ore, con notifica una sola volta per tag.
@Riverpod(keepAlive: true)
class UpdateController extends _$UpdateController {
  @override
  UpdateState build() {
    unawaited(_restore());
    return const UpdateState();
  }

  Future<UpdateCheckerService?> _service() async {
    try {
      return await ref.read(updateCheckerServiceProvider.future);
    } catch (e) {
      debugPrint('Controllo aggiornamenti non disponibile: $e');
      return null;
    }
  }

  /// Ripristina lo stato salvato (anche da un controllo in background).
  Future<void> _restore() async {
    final service = await _service();
    if (service == null || !ref.mounted) return;
    state = state.copyWith(
      installedVersion: service.installedVersion,
      lastCheck: service.lastCheck,
      available: service.cachedUpdate,
      autoCheck: service.autoCheckEnabled,
      dismissedTag: service.dismissedTag,
    );
  }

  /// Avvio e ritorno in primo piano: controlla solo se sono passate 24 ore.
  Future<void> checkIfDue() async {
    final service = await _service();
    if (service == null || !ref.mounted) return;
    // Il task in background potrebbe aver aggiornato le preferenze.
    await ref.read(sharedPreferencesProvider).reload();
    await _restore();
    if (!service.autoCheckEnabled || !service.isCheckDue || state.checking) {
      return;
    }
    await _run(service, notify: true);
  }

  /// Tasto "Controlla aggiornamenti" (sempre, anche prima delle 24 ore).
  Future<UpdateCheckResult?> checkNow() async {
    final service = await _service();
    if (service == null || !ref.mounted || state.checking) return null;
    return _run(service, notify: false);
  }

  Future<UpdateCheckResult> _run(
    UpdateCheckerService service, {
    required bool notify,
  }) async {
    state = state.copyWith(checking: true);
    final result = await service.check();
    final release = result.release;
    final notificationsEnabled = ref
        .read(settingsControllerProvider)
        .notificationsEnabled;
    if (notify &&
        notificationsEnabled &&
        result.hasUpdate &&
        release != null &&
        service.shouldNotify(release)) {
      await ref.read(updateAlertProvider)(release);
      await service.markNotified(release);
    }
    if (ref.mounted) {
      state = state.copyWith(
        checking: false,
        lastCheck: service.lastCheck,
        available: result.hasUpdate ? release : null,
        clearAvailable:
            result.status == UpdateCheckStatus.upToDate ||
            result.status == UpdateCheckStatus.noReleases,
      );
    }
    return result;
  }

  /// Controllo automatico giornaliero (workmanager su Android + avvio/resume).
  Future<void> setAutoCheck(bool enabled) async {
    final service = await _service();
    if (service == null) return;
    await service.setAutoCheck(enabled);
    if (ref.mounted) state = state.copyWith(autoCheck: enabled);
    if (enabled) await NotificationService.instance.requestPermission();
    await UpdateBackgroundScheduler.configure(enabled: enabled);
  }

  /// Nasconde il banner in Home per la release attuale.
  Future<void> dismissBanner() async {
    final release = state.available;
    final service = await _service();
    if (release == null || service == null) return;
    await service.dismiss(release);
    if (ref.mounted) state = state.copyWith(dismissedTag: release.tagName);
  }
}
