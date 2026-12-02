import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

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
    try {
      final types = await _auth.getAvailableBiometrics();
      if (types.contains(BiometricType.face)) {
        return defaultTargetPlatform == TargetPlatform.iOS
            ? 'Face ID'
            : 'Riconoscimento del volto';
      }
      if (types.contains(BiometricType.fingerprint)) {
        return defaultTargetPlatform == TargetPlatform.iOS
            ? 'Touch ID'
            : 'Impronta digitale';
      }
      if (types.isNotEmpty) return 'Biometria';
    } catch (_) {
      // Dispositivo senza biometria: si usa il codice di sblocco.
    }
    return 'Codice del dispositivo';
  }

  Future<bool> authenticate({
    String reason = 'Sblocca FinCouple per vedere le tue finanze',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      debugPrint('Autenticazione biometrica: ${e.code}');
      return false;
    } catch (e) {
      debugPrint('Autenticazione biometrica non disponibile: $e');
      return false;
    }
  }
}
