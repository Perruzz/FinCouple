import 'package:flutter/services.dart';

/// Feedback aptico centralizzato (disattivabile dalle impostazioni).
abstract final class Haptics {
  static bool enabled = true;

  static Future<void> selection() async {
    if (enabled) await HapticFeedback.selectionClick();
  }

  static Future<void> light() async {
    if (enabled) await HapticFeedback.lightImpact();
  }

  static Future<void> medium() async {
    if (enabled) await HapticFeedback.mediumImpact();
  }

  static Future<void> heavy() async {
    if (enabled) await HapticFeedback.heavyImpact();
  }

  /// Doppio impulso per i successi (salvataggio, obiettivo raggiunto).
  static Future<void> success() async {
    if (!enabled) return;
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.lightImpact();
  }

  static Future<void> error() async {
    if (enabled) await HapticFeedback.vibrate();
  }
}
