import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import '../l10n/l10n.dart';

/// Sblocco con FaceID / TouchID / impronta digitale (con fallback al PIN
/// del dispositivo).
class BiometricService {
  BiometricService._();

  static final BiometricService instance = BiometricService._();

  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  /// Descrizione del metodo biometrico disponibile (per le impostazioni).
  Future<String> methodLabel() async {
    final l10n = L10n.current;
    try {
      final types = await _auth.getAvailableBiometrics();
      if (types.contains(BiometricType.face)) {
        return defaultTargetPlatform == TargetPlatform.iOS
            ? 'Face ID'
            : l10n.biometricFace;
      }
      if (types.contains(BiometricType.fingerprint)) {
        return defaultTargetPlatform == TargetPlatform.iOS
            ? 'Touch ID'
            : l10n.biometricFingerprint;
      }
      if (types.isNotEmpty) return l10n.biometricGeneric;
    } catch (_) {
      // Dispositivo senza biometria: si usa il codice di sblocco.
    }
    return l10n.biometricDeviceCode;
  }

  /// Usare `AppLock.authenticate`, che ignora le pause causate dal prompt.
  Future<AuthResult> authenticate({String? reason}) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason ?? L10n.current.biometricUnlockReason,
        persistAcrossBackgrounding: true,
      );
      return ok ? AuthResult.success : AuthResult.failed;
    } on LocalAuthException catch (e) {
      debugPrint('Autenticazione biometrica: ${e.code}');
      // Biometria e codice del dispositivo rimossi dopo aver attivato il
      // blocco: non c'è più modo di autenticarsi.
      return e.code == LocalAuthExceptionCode.noCredentialsSet
          ? AuthResult.unavailable
          : AuthResult.failed;
    } catch (e) {
      debugPrint('Autenticazione biometrica non disponibile: $e');
      return AuthResult.failed;
    }
  }
}

/// Esito di una richiesta di autenticazione.
enum AuthResult {
  success,
  failed,

  /// Il dispositivo non ha più né biometria né codice di sblocco.
  unavailable,
}
