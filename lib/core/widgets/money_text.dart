import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/core_providers.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../utils/money.dart';

/// Importo in euro animato e rispettoso della "Privacy Occhio".
///
/// Quando la privacy è attiva il valore viene sfocato; i numeri cambiano con
/// un'animazione di conteggio (TweenAnimationBuilder).
class MoneyText extends ConsumerWidget {
  const MoneyText(
    this.cents, {
    super.key,
    this.style,
    this.showSign = false,
    this.colored = false,
    this.animate = true,
    this.decimals = true,
    this.compact = false,
    this.color,
    this.textAlign,
    this.countUp = false,
    this.duration = const Duration(milliseconds: 700),
  });

  final int cents;
  final TextStyle? style;
  final bool showSign;

  /// Colora di verde/rosso in base al segno.
  final bool colored;
  final bool animate;
  final bool decimals;
  final bool compact;
  final Color? color;
  final TextAlign? textAlign;

  /// Anima il valore da zero alla prima comparsa (numeri "hero").
  final bool countUp;
  final Duration duration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(
      settingsControllerProvider.select((s) => s.privacyMode),
    );
    final fin = context.fin;
    final effectiveColor =
        color ??
        (colored
            ? (cents > 0 ? fin.positive : (cents < 0 ? fin.negative : null))
            : null);
    final base = (style ?? DefaultTextStyle.of(context).style).copyWith(
      color: effectiveColor,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    String format(int value) {
      if (compact) return Money.compact(value);
      return Money.format(value, showSign: showSign, decimals: decimals);
    }

    Widget text(int value) => Text(
      format(value),
      style: base,
      textAlign: textAlign,
      maxLines: 1,
      softWrap: false,
    );

    final content = animate
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: countUp ? 0 : null, end: cents.toDouble()),
            duration: duration,
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => text(value.round()),
          )
        : text(cents);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: hidden
          ? ImageFiltered(
              key: const ValueKey('hidden'),
              imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: Text(
                '€ ••••,••',
                style: base,
                textAlign: textAlign,
                maxLines: 1,
              ),
            )
          : KeyedSubtree(key: const ValueKey('visible'), child: content),
    );
  }
}

/// Pulsante "occhio" per offuscare/mostrare tutti i saldi.
class PrivacyEyeButton extends ConsumerWidget {
  const PrivacyEyeButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(
      settingsControllerProvider.select((s) => s.privacyMode),
    );
    return IconButton(
      tooltip: hidden ? 'Mostra importi' : 'Nascondi importi',
      color: color,
      onPressed: () {
        Haptics.selection();
        ref.read(settingsControllerProvider.notifier).togglePrivacy();
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          hidden ? AppIcons.eyeSlash : AppIcons.eye,
          key: ValueKey(hidden),
        ),
      ),
    );
  }
}
