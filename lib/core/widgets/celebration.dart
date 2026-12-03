import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../theme/pastel_palette.dart';
import '../utils/haptics.dart';
import 'icon_badge.dart';

/// Mostra la celebrazione dei traguardi (obiettivo raggiunto, conto di
/// coppia saldato): esplosione di particelle pastello + coriandoli, disegnati
/// con un [CustomPainter] senza dipendenze esterne.
Future<void> showCelebration(
  BuildContext context, {
  required String title,
  String? message,
  IconData icon = AppIcons.duoTrophy,
  Color? tint,
}) {
  Haptics.success();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.commonClose,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, _, _) => _CelebrationView(
      title: title,
      message: message,
      icon: icon,
      tint: tint ?? context.colors.primary,
    ),
    transitionBuilder: (context, anim, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class _CelebrationView extends StatefulWidget {
  const _CelebrationView({
    required this.title,
    required this.message,
    required this.icon,
    required this.tint,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Color tint;

  @override
  State<_CelebrationView> createState() => _CelebrationViewState();
}

class _CelebrationViewState extends State<_CelebrationView>
    with TickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 3000);

  late final AnimationController _particles = AnimationController(
    vsync: this,
    duration: _duration,
  )..forward();
  late final AnimationController _halo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();
  List<_Particle>? _system;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _system ??= _generate(context);
  }

  List<_Particle> _generate(BuildContext context) {
    final random = math.Random();
    final colors = [
      ...kAccentSwatches,
      ...context.fin.heroGradient,
      widget.tint,
      context.colors.secondary,
    ];
    final particles = <_Particle>[];
    // Esplosione radiale dal centro della card.
    for (var i = 0; i < 70; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final speed = 420 + random.nextDouble() * 680;
      particles.add(
        _Particle(
          burst: true,
          origin: const Offset(0.5, 0.42),
          velocity: Offset(math.cos(angle), math.sin(angle) - 0.35) * speed,
          delay: random.nextDouble() * 0.06,
          size: 5 + random.nextDouble() * 7,
          rotation: random.nextDouble() * math.pi,
          spin: (random.nextDouble() - 0.5) * 10,
          color: colors[i % colors.length],
          shape: _Shape.values[random.nextInt(_Shape.values.length)],
        ),
      );
    }
    // Pioggia leggera di coriandoli dall'alto.
    for (var i = 0; i < 46; i++) {
      particles.add(
        _Particle(
          burst: false,
          origin: Offset(random.nextDouble(), -0.04),
          velocity: Offset(
            (random.nextDouble() - 0.5) * 60,
            160 + random.nextDouble() * 160,
          ),
          delay: 0.12 + random.nextDouble() * 0.4,
          size: 6 + random.nextDouble() * 6,
          rotation: random.nextDouble() * math.pi,
          spin: (random.nextDouble() - 0.5) * 8,
          color: colors[(i * 3) % colors.length],
          shape: i.isEven ? _Shape.strip : _Shape.circle,
        ),
      );
    }
    return particles;
  }

  @override
  void dispose() {
    _particles.dispose();
    _halo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Stack(
        children: [
          if (!reduceMotion)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _ConfettiPainter(
                      particles: _system ?? const [],
                      progress: _particles,
                      seconds: _duration.inMilliseconds / 1000,
                    ),
                  ),
                ),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child:
                  DecoratedBox(
                        decoration: ShapeDecoration(
                          color: context.colors.surface,
                          shape: RoundedSuperellipseBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          shadows: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 40,
                              offset: const Offset(0, 18),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(28, 26, 28, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox.square(
                                dimension: 120,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned.fill(
                                      child: CustomPaint(
                                        painter: _HaloPainter(
                                          progress: _halo,
                                          color: widget.tint,
                                        ),
                                      ),
                                    ),
                                    IconBadge(
                                          icon: widget.icon,
                                          tint: widget.tint,
                                          size: 76,
                                          radius: 24,
                                        )
                                        .animate()
                                        .scale(
                                          begin: const Offset(0.3, 0.3),
                                          duration: 650.ms,
                                          curve: Curves.elasticOut,
                                        )
                                        .then()
                                        .shake(
                                          hz: 3,
                                          rotation: 0.04,
                                          duration: 500.ms,
                                        ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.title,
                                style: context.text.titleLarge,
                                textAlign: TextAlign.center,
                              ),
                              if (widget.message != null) ...[
                                const SizedBox(height: 6),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 280,
                                  ),
                                  child: Text(
                                    widget.message!,
                                    style: context.text.bodyMedium?.copyWith(
                                      color: context.fin.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).maybePop(),
                                child: Text(context.l10n.celebrationHooray),
                              ),
                            ],
                          ),
                        ),
                      )
                      .animate()
                      .scale(
                        begin: const Offset(0.86, 0.86),
                        duration: 420.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 220.ms),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Shape { circle, strip, sparkle }

class _Particle {
  const _Particle({
    required this.burst,
    required this.origin,
    required this.velocity,
    required this.delay,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.color,
    required this.shape,
  });

  /// true = esplosione dal centro, false = pioggia dall'alto.
  final bool burst;

  /// Punto di partenza in coordinate relative (0–1).
  final Offset origin;

  /// Velocità iniziale in px/s.
  final Offset velocity;

  /// Ritardo di partenza (frazione della durata totale).
  final double delay;
  final double size;
  final double rotation;
  final double spin;
  final Color color;
  final _Shape shape;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.particles,
    required this.progress,
    required this.seconds,
  }) : super(repaint: progress);

  final List<_Particle> particles;
  final Animation<double> progress;
  final double seconds;

  static const _gravity = 980.0;
  static const _drag = 2.6;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final paint = Paint();
    for (final p in particles) {
      final local = (t - p.delay) / (1 - p.delay);
      if (local <= 0) continue;
      final time = local * seconds;
      final origin = Offset(
        p.origin.dx * size.width,
        p.origin.dy * size.height,
      );
      Offset position;
      if (p.burst) {
        // Moto con attrito viscoso + gravità: rallenta e poi ricade.
        final decay = (1 - math.exp(-_drag * time)) / _drag;
        position =
            origin +
            p.velocity * decay +
            Offset(0, 0.5 * _gravity * 0.35 * time * time);
      } else {
        position =
            origin +
            Offset(
              p.velocity.dx * time + math.sin(time * 3 + p.rotation) * 14,
              p.velocity.dy * time,
            );
      }
      final fade = local < 0.7 ? 1.0 : (1 - (local - 0.7) / 0.3);
      paint.color = p.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(p.rotation + p.spin * time);
      switch (p.shape) {
        case _Shape.circle:
          canvas.drawCircle(Offset.zero, p.size / 2.6, paint);
        case _Shape.strip:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.size,
                height: p.size * 0.45,
              ),
              const Radius.circular(2),
            ),
            paint,
          );
        case _Shape.sparkle:
          final r = p.size / 1.6;
          final k = r * 0.25;
          canvas.drawPath(
            Path()
              ..moveTo(0, -r)
              ..quadraticBezierTo(k, -k, r, 0)
              ..quadraticBezierTo(k, k, 0, r)
              ..quadraticBezierTo(-k, k, -r, 0)
              ..quadraticBezierTo(-k, -k, 0, -r)
              ..close(),
            paint,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.particles != particles;
}

/// Aloni concentrici che si espandono attorno al badge del traguardo.
class _HaloPainter extends CustomPainter {
  _HaloPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;
    for (var i = 0; i < 2; i++) {
      final t = (progress.value + i * 0.5) % 1;
      final radius = maxRadius * (0.62 + 0.38 * Curves.easeOut.transform(t));
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: 0.35 * (1 - t)),
      );
    }
    canvas.drawCircle(
      center,
      maxRadius * 0.6,
      Paint()..color = color.withValues(alpha: 0.12),
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) => old.color != color;
}
