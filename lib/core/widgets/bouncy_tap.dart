import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/haptics.dart';

/// Tipo di feedback aptico emesso al tocco.
enum TapHaptic { none, selection, light, medium }

/// Micro-interazione elastica: alla pressione il figlio si rimpicciolisce
/// leggermente e al rilascio torna in posizione con una piccola molla.
///
/// - con [onTap] / [onLongPress] gestisce il tocco ed emette il feedback
///   aptico scelto in [haptic];
/// - senza callback è solo "visivo": il tocco resta al figlio (es. l'InkWell
///   di una card), quindi ripple e semantica non cambiano.
///
/// Usa un [Listener] (fuori dall'arena dei gesti): non ruba i tocchi ai
/// figli e si rilascia da solo quando il dito inizia a scorrere una lista.
class BouncyTap extends StatefulWidget {
  const BouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.96,
    this.haptic = TapHaptic.light,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Scala raggiunta durante la pressione (0.92–0.98).
  final double pressedScale;
  final TapHaptic haptic;
  final bool enabled;

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap>
    with SingleTickerProviderStateMixin {
  // Molla sotto-smorzata: rimbalzo appena percettibile, ~60/120 fps.
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 520,
    damping: 15,
  );

  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  Offset? _downAt;
  bool _pressed = false;

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  void _press(PointerDownEvent event) {
    _downAt = event.position;
    if (_pressed) return;
    _pressed = true;
    _scale.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
    );
  }

  void _release() {
    _downAt = null;
    if (!_pressed) return;
    _pressed = false;
    _scale.animateWith(
      SpringSimulation(_spring, _scale.value, 1, _scale.velocity),
    );
  }

  void _move(PointerMoveEvent event) {
    final start = _downAt;
    if (start != null && (event.position - start).distance > kTouchSlop) {
      _release();
    }
  }

  void _feedback() {
    switch (widget.haptic) {
      case TapHaptic.none:
        break;
      case TapHaptic.selection:
        Haptics.selection();
      case TapHaptic.light:
        Haptics.light();
      case TapHaptic.medium:
        Haptics.medium();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasCallbacks = widget.onTap != null || widget.onLongPress != null;
    Widget child = widget.child;
    if (hasCallbacks && widget.enabled) {
      child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null
            ? null
            : () {
                _feedback();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                Haptics.medium();
                widget.onLongPress!();
              },
        child: child,
      );
    }
    if (!widget.enabled) return child;
    return Listener(
      onPointerDown: _press,
      onPointerMove: _move,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: child,
      ),
    );
  }
}
