import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Barra di avanzamento arrotondata con riempimento animato.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.color,
    this.gradient,
    this.backgroundColor,
    this.duration = const Duration(milliseconds: 900),
  });

  /// Valore 0–1 (oltre 1 viene limitato).
  final double value;
  final double height;
  final Color? color;
  final List<Color>? gradient;
  final Color? backgroundColor;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final fill = color ?? context.colors.primary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: backgroundColor ?? context.fin.surfaceMuted,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion ? target : 0, end: target),
          duration: reduceMotion ? Duration.zero : duration,
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(height),
                color: gradient == null ? fill : null,
                gradient: gradient == null
                    ? null
                    : LinearGradient(colors: gradient!),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Anello di avanzamento animato (obiettivi).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 120,
    this.stroke = 12,
    this.color,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion ? target : 0, end: target),
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => CustomPaint(
          painter: _RingPainter(
            value: v,
            stroke: stroke,
            color: color ?? context.colors.primary,
            track: context.fin.surfaceMuted,
          ),
          child: child,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.stroke,
    required this.color,
    required this.track,
  });

  final double value;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final deflated = rect.deflate(stroke / 2);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(deflated, 0, math.pi * 2, false, trackPaint);
    if (value <= 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [color.withValues(alpha: 0.65), color],
      ).createShader(rect);
    canvas.drawArc(deflated, -math.pi / 2, math.pi * 2 * value, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.stroke != stroke;
}

/// Barra segmentata (es. ripartizione fisse / variabili / risparmio).
///
/// Alla prima comparsa le porzioni crescono da sinistra; quando i valori
/// cambiano si ridistribuiscono in modo fluido (interpolazione delle quote).
class SegmentedBar extends StatefulWidget {
  const SegmentedBar({
    super.key,
    required this.segments,
    this.height = 12,
    this.duration = const Duration(milliseconds: 950),
  });

  final List<(double, Color)> segments;
  final double height;
  final Duration duration;

  @override
  State<SegmentedBar> createState() => _SegmentedBarState();
}

class _SegmentedBarState extends State<SegmentedBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late List<double> _to = _fractions(widget.segments);
  late List<double> _from = List.filled(_to.length, 0);

  static List<double> _fractions(List<(double, Color)> segments) {
    final total = segments.fold<double>(0, (s, e) => s + math.max(0, e.$1));
    if (total <= 0) return List.filled(segments.length, 0);
    return [for (final s in segments) math.max(0, s.$1) / total];
  }

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 0.0005) return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(SegmentedBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _fractions(widget.segments);
    if (_same(next, _to)) return;
    final t = _curve.value;
    _from = [
      for (var i = 0; i < next.length; i++)
        i < _to.length ? _lerp(i < _from.length ? _from[i] : 0, _to[i], t) : 0,
    ];
    _to = next;
    _controller.forward(from: 0);
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) && !_controller.isCompleted) {
      _controller.value = 1;
    }
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SegmentsPainter(
          progress: _curve,
          from: _from,
          to: _to,
          colors: [for (final s in widget.segments) s.$2],
          track: context.fin.surfaceMuted,
        ),
      ),
    );
  }
}

class _SegmentsPainter extends CustomPainter {
  _SegmentsPainter({
    required this.progress,
    required this.from,
    required this.to,
    required this.colors,
    required this.track,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<double> from;
  final List<double> to;
  final List<Color> colors;
  final Color track;

  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(bounds, Radius.circular(size.height / 2)),
      )
      ..drawRect(bounds, Paint()..color = track);
    final t = progress.value;
    final widths = [
      for (var i = 0; i < to.length; i++)
        ((i < from.length ? from[i] : 0) +
                (to[i] - (i < from.length ? from[i] : 0)) * t) *
            size.width,
    ];
    final last = widths.lastIndexWhere((w) => w > 0.5);
    var x = 0.0;
    for (var i = 0; i < widths.length; i++) {
      final w = widths[i];
      if (w <= 0.5) continue;
      final left = x == 0 ? x : x + _gap / 2;
      final right = i == last ? x + w : x + w - _gap / 2;
      if (right > left) {
        canvas.drawRect(
          Rect.fromLTRB(left, 0, right, size.height),
          Paint()..color = colors[i % colors.length],
        );
      }
      x += w;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SegmentsPainter old) =>
      old.from != from ||
      old.to != to ||
      old.track != track ||
      !_sameColors(old.colors, colors);

  static bool _sameColors(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
