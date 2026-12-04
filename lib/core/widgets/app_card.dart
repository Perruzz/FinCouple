import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import 'bouncy_tap.dart';

/// Card morbida con angoli arrotondati e ombra leggera.
///
/// Se è toccabile ([onTap] / [onLongPress]) risponde con la micro-interazione
/// elastica di [BouncyTap] e con un leggero feedback aptico.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.onLongPress,
    this.color,
    this.gradient,
    this.radius,
    this.border,
    this.margin,
    this.haptic = true,
    this.pressedScale = 0.975,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Gradient? gradient;
  final double? radius;
  final BoxBorder? border;
  final EdgeInsetsGeometry? margin;

  /// Feedback aptico leggero al tocco.
  final bool haptic;

  /// Scala raggiunta durante la pressione.
  final double pressedScale;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius ?? AppTheme.radius);
    final interactive = onTap != null || onLongPress != null;
    final effectiveBorder =
        border ??
        (gradient == null
            ? Border.all(
                color: context.colors.outline.withValues(
                  alpha: context.isDark ? 0.55 : 0.45,
                ),
              )
            : null);
    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? context.colors.surface) : null,
        gradient: gradient,
        borderRadius: r,
        border: effectiveBorder,
        boxShadow: [
          BoxShadow(
            color: context.fin.cardShadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  if (haptic) Haptics.light();
                  onTap!();
                },
          onLongPress: onLongPress == null
              ? null
              : () {
                  if (haptic) Haptics.medium();
                  onLongPress!();
                },
          borderRadius: r,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (!interactive) return card;
    return BouncyTap(pressedScale: pressedScale, child: card);
  }
}

/// Card con il gradiente pastello della palette attiva.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.fin.heroGradient;
    return AppCard(
      onTap: onTap,
      padding: padding,
      radius: 26,
      border: Border.all(
        color: (context.isDark ? Colors.white : context.colors.outline)
            .withValues(alpha: context.isDark ? 0.12 : 0.35),
      ),
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: child,
    );
  }
}

/// Riquadro piatto per raggruppare contenuti secondari.
class MutedBox extends StatelessWidget {
  const MutedBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.fin.surfaceMuted,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: child,
    );
  }
}
