import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/phosphor_glyphs.dart';

/// Icona Phosphor che disegna anche il secondo livello delle varianti
/// duotone (riempimento tenue sotto il tratto), senza layer di opacità.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.secondaryColor,
    this.secondaryOpacity = 0.28,
    this.semanticLabel,
  });

  final IconData icon;
  final double? size;
  final Color? color;

  /// Colore del riempimento duotone (di default lo stesso di [color]).
  final Color? secondaryColor;
  final double secondaryOpacity;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final secondary = PhDuotone.secondaryOf(icon);
    final effective = color ?? IconTheme.of(context).color;
    if (secondary == null || effective == null) {
      return Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
    }
    final fill = secondaryColor ?? effective;
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          secondary,
          size: size,
          color: fill.withValues(alpha: fill.a * secondaryOpacity),
        ),
        Icon(icon, size: size, color: effective, semanticLabel: semanticLabel),
      ],
    );
  }
}

/// Colori di un badge pastello calibrati sul tema (chiaro o Soft Dark).
abstract final class BadgeTint {
  /// Sfondo pastello: la tinta diluita sulla superficie della card.
  static Color background(BuildContext context, Color tint) => Color.alphaBlend(
    tint.withValues(alpha: context.isDark ? 0.26 : 0.2),
    context.colors.surface,
  );

  /// Colore dell'icona ad alto contrasto rispetto allo sfondo pastello.
  static Color foreground(BuildContext context, Color tint) {
    final hsl = HSLColor.fromColor(tint);
    if (context.isDark) {
      return hsl
          .withLightness(0.84)
          .withSaturation(math.min(1, hsl.saturation * 0.9 + 0.08))
          .toColor();
    }
    return hsl
        .withLightness(0.3)
        .withSaturation(math.min(1, hsl.saturation * 1.15 + 0.05))
        .toColor();
  }
}

/// Contenitore squircle (superellisse) con sfondo pastello e icona
/// vettoriale ad alto contrasto: categorie, conti, obiettivi, azioni rapide.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.tint,
    this.size = 44,
    this.iconSize,
    this.radius,
    this.semanticLabel,
  });

  final IconData icon;

  /// Tinta di base; se assente usa i container primari del tema attivo.
  final Color? tint;
  final double size;
  final double? iconSize;
  final double? radius;
  final String? semanticLabel;

  /// Raggio standard: 16 per i badge grandi, 14 per quelli di elenco.
  static double radiusFor(double size) {
    if (size >= 46) return 16;
    if (size >= 38) return 14;
    return math.max(8, size * 0.34);
  }

  @override
  Widget build(BuildContext context) {
    final tint = this.tint;
    final background = tint == null
        ? context.colors.primaryContainer
        : BadgeTint.background(context, tint);
    final foreground = tint == null
        ? context.colors.onPrimaryContainer
        : BadgeTint.foreground(context, tint);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: background,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(radius ?? radiusFor(size)),
        ),
      ),
      child: AppIcon(
        icon,
        size: iconSize ?? size * 0.54,
        color: foreground,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
