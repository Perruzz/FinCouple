import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/core_providers.dart';
import 'biometric_service.dart';

part 'app_lock.g.dart';

/// Stato del blocco biometrico dell'app.
@Riverpod(keepAlive: true)
class AppLock extends _$AppLock {
  DateTime? _backgroundedAt;

  /// Dopo quanto tempo in background l'app si riblocca.
  static const relockAfter = Duration(seconds: 30);

  @override
  bool build() {
    // All'avvio l'app è bloccata solo se l'utente ha attivato la protezione.
    return ref.read(settingsControllerProvider).biometricLock;
  }

  void onBackground() => _backgroundedAt = DateTime.now();

  void onForeground() {
    final enabled = ref.read(settingsControllerProvider).biometricLock;
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (enabled &&
        since != null &&
        DateTime.now().difference(since) >= relockAfter) {
      state = true;
    }
  }

  Future<bool> unlock() async {
    final ok = await BiometricService.instance.authenticate();
    if (ok) state = false;
    return ok;
  }

  void unlockWithoutAuth() => state = false;
}
