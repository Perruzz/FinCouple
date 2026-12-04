import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:material_ui/material_ui.dart' show immutable;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/core_providers.dart';
import 'biometric_service.dart';

part 'app_lock.g.dart';

/// Stato del blocco dell'app.
@immutable
class LockState {
  const LockState({required this.locked, this.covered = false});

  /// Serve lo sblocco biometrico (o il codice del dispositivo).
  final bool locked;

  /// Copertura sfocata mentre l'app non è in primo piano: nasconde i saldi
  /// nell'anteprima del selettore delle app recenti.
  final bool covered;

  LockState copyWith({bool? locked, bool? covered}) => LockState(
    locked: locked ?? this.locked,
    covered: covered ?? this.covered,
  );

  @override
  bool operator ==(Object other) =>
      other is LockState && other.locked == locked && other.covered == covered;

  @override
  int get hashCode => Object.hash(locked, covered);
}

/// Blocco biometrico: scatta all'apertura a freddo e ogni volta che l'app
/// torna in primo piano dopo essere andata in background per almeno il
/// ritardo scelto nelle Impostazioni (di default subito).
///
/// Il prompt biometrico/PIN e i flussi esterni avviati dall'app (fotocamera,
/// ritaglio, condivisione, download) mettono a loro volta l'app in pausa:
/// durante [authenticate] e [suspendWhile] il ciclo di vita viene ignorato,
/// così non si innescano blocchi a catena.
@Riverpod(keepAlive: true)
class AppLock extends _$AppLock {
  DateTime? _backgroundedAt;
  bool _authenticating = false;
  int _suspended = 0;

  @override
  LockState build() {
    // All'avvio l'app è bloccata solo se l'utente ha attivato la protezione.
    return LockState(
      locked: ref.read(settingsControllerProvider).biometricLock,
    );
  }

  bool get _enabled => ref.read(settingsControllerProvider).biometricLock;

  bool get _ignoringLifecycle => _authenticating || _suspended > 0;

  /// Vero mentre è aperto il prompt biometrico o un flusso esterno sospeso.
  bool get isLifecycleSuspended => _ignoringLifecycle;

  /// L'app perde il primo piano (selettore app, centro notifiche, chiamata).
  void onInactive() {
    if (_enabled && !_ignoringLifecycle && !state.covered) {
      state = state.copyWith(covered: true);
    }
  }

  /// L'app va in background (`hidden` / `paused`).
  void onBackground() {
    if (_ignoringLifecycle) return;
    _backgroundedAt ??= DateTime.now();
    onInactive();
  }

  /// L'app torna in primo piano (`resumed`).
  void onForeground() {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    final settings = ref.read(settingsControllerProvider);
    final relock =
        settings.biometricLock &&
        !_ignoringLifecycle &&
        since != null &&
        DateTime.now().difference(since) >= settings.relockDelay;
    state = LockState(locked: state.locked || relock);
  }

  /// Chiede la biometria (o il codice del dispositivo) senza che il prompt
  /// faccia riscattare il blocco al ritorno in primo piano.
  Future<AuthResult> authenticate({String? reason}) async {
    if (_authenticating) return AuthResult.failed;
    _authenticating = true;
    try {
      return await BiometricService.instance.authenticate(reason: reason);
    } finally {
      _authenticating = false;
      _backgroundedAt = null;
    }
  }

  Future<bool> unlock() async {
    final result = await authenticate();
    if (result == AuthResult.unavailable) {
      // Il telefono non ha più biometria né codice: invece di chiudere fuori
      // l'utente per sempre (e costringerlo a reinstallare perdendo i dati
      // locali) il blocco viene disattivato; potrà riattivarlo dopo aver
      // configurato di nuovo lo sblocco del dispositivo.
      await ref.read(settingsControllerProvider.notifier).setBiometricLock(
        false,
      );
    }
    if (result != AuthResult.failed) state = const LockState(locked: false);
    return result != AuthResult.failed;
  }

  /// Esegue un flusso esterno (fotocamera, condivisione, browser) senza
  /// bloccare l'app quando l'utente vi rientra.
  Future<T> suspendWhile<T>(Future<T> Function() action) async {
    _suspended++;
    try {
      return await action();
    } finally {
      _suspended--;
      _backgroundedAt = null;
    }
  }

  @visibleForTesting
  void unlockWithoutAuth() => state = const LockState(locked: false);
}
