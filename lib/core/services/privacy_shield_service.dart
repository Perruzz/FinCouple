import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Protezione nativa dell'anteprima nel selettore app (Android `FLAG_SECURE`
/// e schermata sfocata iOS su `sceneWillResignActive`).
class PrivacyShieldService {
  PrivacyShieldService._();

  static final PrivacyShieldService instance = PrivacyShieldService._();

  static const _channel = MethodChannel('com.fincouple.app/privacy');
  bool? _lastEnabled;

  @visibleForTesting
  bool? get lastApplied => _lastEnabled;

  @visibleForTesting
  void reset() => _lastEnabled = null;

  /// Applica lo stato sul canale nativo e aggiorna la cache locale solo dopo
  /// la conferma nativa, così un'eventuale chiamata prima che il canale sia
  /// pronto viene ritentata alla chiamata successiva.
  Future<bool> setEnabled(bool enabled) async {
    if (kIsWeb) return false;
    if (_lastEnabled == enabled) return true;
    try {
      await _channel.invokeMethod<void>('setEnabled', enabled);
      _lastEnabled = enabled;
      return true;
    } on MissingPluginException catch (e) {
      debugPrint('PrivacyShield: canale nativo non pronto ($e)');
      return false;
    } on PlatformException catch (e) {
      debugPrint('PrivacyShield non applicato: $e');
      return false;
    }
  }
}
