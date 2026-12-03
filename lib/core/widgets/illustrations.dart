import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'icon_badge.dart';

/// Illustrazione vettoriale minimalista per gli stati vuoti: una "nuvola"
/// pastello, un'orbita tratteggiata e piccole scintille che fluttuano attorno
/// all'icona del contesto (disegnate con [CustomPainter], senza asset).
class EmptyIllustration extends StatefulWidget {
  const EmptyIllustration({
    super.key,
    required this.icon,
    this.tint,
    this.size = 132,
  });

  final IconData icon;
  final Color? tint;

  /// Larghezza dell'illustrazione (l'altezza è ~0.82 della larghezza).
  final double size;

  @override
  State<EmptyIllustration> createState() => _EmptyIllustrationState();
}

class _EmptyIllustrationState extends State<EmptyIllustration>
    with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..forward();
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rispetta "Riduci movimento": niente fluttuazione continua.
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = widget.tint ?? context.colors.primary;
    final width = widget.size;
    final height = width * 0.82;
    final badge = width * 0.36;
    final entrance = CurvedAnimation(
      parent: _entrance,
      curve: Curves.easeOutBack,
    );
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _EmptyScenePainter(
                  entrance: _entrance,
                  float: _float,
                  tint: tint,
                  surface: context.colors.surface,
                  dark: context.isDark,
                ),
              ),
            ),
          ),
          ScaleTransition(
            scale: entrance,
            child: AnimatedBuilder(
              animation: _float,
              builder: (context, child) => Transform.translate(
                offset: Offset(
                  0,
                  -3 * Curves.easeInOut.transform(_float.value),
                ),
                child: child,
              ),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(
                      IconBadge.radiusFor(badge),
                    ),
                  ),
                  shadows: [
                    BoxShadow(
                      color: tint.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: IconBadge(icon: widget.icon, tint: tint, size: badge),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyScenePainter extends CustomPainter {
  _EmptyScenePainter({
    required this.entrance,
    required this.float,
    required this.tint,
    required this.surface,
    required this.dark,
  }) : super(repaint: Listenable.merge([entrance, float]));

  final Animation<double> entrance;
  final Animation<double> float;
  final Color tint;
  final Color surface;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutCubic.transform(entrance.value);
    final f = Curves.easeInOut.transform(float.value);
    final center = size.center(Offset.zero);
    final r = size.shortestSide * 0.46;

    // Nuvola organica: cerchio deformato da armoniche lente.
    final blob = Path();
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final a = i / steps * math.pi * 2;
      final wobble =
          1 +
          0.06 * math.sin(a * 3 + f * math.pi * 0.6) +
          0.04 * math.cos(a * 2 - f * math.pi * 0.4);
      final p =
          center +
          Offset(math.cos(a) * r * 1.18 * wobble, math.sin(a) * r * wobble) * t;
      if (i == 0) {
        blob.moveTo(p.dx, p.dy);
      } else {
        blob.lineTo(p.dx, p.dy);
      }
    }
    blob.close();
    canvas.drawPath(
      blob,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.alphaBlend(
              tint.withValues(alpha: dark ? 0.3 : 0.22),
              surface,
            ),
            Color.alphaBlend(
              tint.withValues(alpha: dark ? 0.12 : 0.08),
              surface,
            ),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r * 1.2)),
    );

    // Orbita tratteggiata.
    final orbit = Rect.fromCenter(
      center: center,
      width: size.width * 0.92 * t,
      height: size.height * 0.62 * t,
    );
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = tint.withValues(alpha: 0.45 * t);
    const dashes = 22;
    for (var i = 0; i < dashes; i++) {
      final start = i / dashes * math.pi * 2 + f * 0.25;
      canvas.drawArc(orbit, start, math.pi * 2 / dashes * 0.45, false, dash);
    }

    // Scintille e puntini che fluttuano lungo l'orbita.
    final accent = tint.withValues(alpha: 0.85 * t);
    _sparkle(canvas, _onOrbit(orbit, -2.4 + f * 0.18), 6.5 * t, accent);
    _sparkle(canvas, _onOrbit(orbit, 0.35 - f * 0.14), 4.5 * t, accent);
    _sparkle(canvas, _onOrbit(orbit, 1.9 + f * 0.1), 3.5 * t, accent);
    final dot = Paint()..color = tint.withValues(alpha: 0.6 * t);
    canvas
      ..drawCircle(_onOrbit(orbit, -0.9 + f * 0.2), 3 * t, dot)
      ..drawCircle(_onOrbit(orbit, 2.8 - f * 0.12), 2.2 * t, dot);
  }

  Offset _onOrbit(Rect orbit, double angle) => Offset(
    orbit.center.dx + math.cos(angle) * orbit.width / 2,
    orbit.center.dy + math.sin(angle) * orbit.height / 2,
  );

  /// Stellina a quattro punte (curve concave).
  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    if (r <= 0) return;
    final k = r * 0.22;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_EmptyScenePainter old) =>
      old.tint != tint || old.surface != surface || old.dark != dark;
}
