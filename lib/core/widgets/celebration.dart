import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/pastel_palette.dart';
import '../utils/haptics.dart';

/// Mostra l'animazione celebrativa (coriandoli pastello + messaggio).
Future<void> showCelebration(
  BuildContext context, {
  required String title,
  String? message,
  String emoji = '🎉',
}) {
  Haptics.success();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Chiudi',
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, _, _) =>
        _CelebrationView(title: title, message: message, emoji: emoji),
    transitionBuilder: (context, anim, _, child) =>
        FadeTransition(opacity: anim, child: child),
  );
}

class _CelebrationView extends StatefulWidget {
  const _CelebrationView({
    required this.title,
    required this.message,
    required this.emoji,
  });

  final String title;
  final String? message;
  final String emoji;

  @override
  State<_CelebrationView> createState() => _CelebrationViewState();
}

class _CelebrationViewState extends State<_CelebrationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();
  late final List<_Particle> _particles = _generate();

  List<_Particle> _generate() {
    final random = math.Random();
    return List.generate(90, (i) {
      return _Particle(
        x: random.nextDouble(),
        delay: random.nextDouble() * 0.35,
        speed: 0.55 + random.nextDouble() * 0.6,
        drift: (random.nextDouble() - 0.5) * 0.35,
        size: 6 + random.nextDouble() * 8,
        rotation: random.nextDouble() * math.pi,
        spin: (random.nextDouble() - 0.5) * 8,
        color: kAccentSwatches[i % kAccentSwatches.length],
        circle: random.nextBool(),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _ConfettiPainter(_particles, _controller.value),
              ),
            ),
          ),
          Center(
            child:
                Material(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(28),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(28, 26, 28, 18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                                  widget.emoji,
                                  style: const TextStyle(fontSize: 64),
                                )
                                .animate()
                                .scale(
                                  begin: const Offset(0.3, 0.3),
                                  duration: 600.ms,
                                  curve: Curves.elasticOut,
                                )
                                .then()
                                .shake(hz: 3, rotation: 0.05, duration: 600.ms),
                            const SizedBox(height: 12),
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
                              onPressed: () => Navigator.of(context).maybePop(),
                              child: const Text('Evviva!'),
                            ),
                          ],
                        ),
                      ),
                    )
                    .animate()
                    .scale(
                      begin: const Offset(0.85, 0.85),
                      duration: 380.ms,
                      curve: Curves.easeOutBack,
                    )
                    .fadeIn(),
          ),
        ],
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.drift,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.color,
    required this.circle,
  });

  final double x;
  final double delay;
  final double speed;
  final double drift;
  final double size;
  final double rotation;
  final double spin;
  final Color color;
  final bool circle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);

  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final y = -20 + local * p.speed * (size.height + 60);
      final x =
          (p.x + p.drift * local + math.sin(local * 8 + p.x * 10) * 0.02) *
          size.width;
      final paint = Paint()
        ..color = p.color.withValues(alpha: (1 - local * 0.6).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + p.spin * local);
      if (p.circle) {
        canvas.drawCircle(Offset.zero, p.size / 2.6, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
