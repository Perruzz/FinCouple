import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
    final scope = context.dependOnInheritedWidgetOfExactType<PrivacyScope>();
    final hidden = scope != null
        ? scope.hidden
        : ref.watch(settingsControllerProvider.select((s) => s.privacyMode));
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final fin = context.fin;
    // Con la privacy attiva non si colora di verde/rosso (non si rivela il segno).
    final effectiveColor = hidden
        ? color
        : (color ??
              (colored
                  ? (cents > 0
                        ? fin.positive
                        : (cents < 0 ? fin.negative : null))
                  : null));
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

    final content = animate && !reduceMotion
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: countUp ? 0 : null, end: cents.toDouble()),
            duration: duration,
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => text(value.round()),
          )
        : text(cents);

    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 260),
      child: hidden
          ? ImageFiltered(
              key: const ValueKey('hidden'),
              imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: Text(
                compact ? Money.maskedShort : Money.masked,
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
      tooltip: hidden ? context.l10n.privacyShow : context.l10n.privacyHide,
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

/// Stato della "Privacy Occhio" per tutto l'albero dei widget (inserito in
/// `MaterialApp.builder`): permette di mascherare anche gli importi dentro
/// testi composti, tooltip e assi dei grafici, dove non si usa [MoneyText].
class PrivacyScope extends InheritedWidget {
  const PrivacyScope({super.key, required this.hidden, required super.child});

  final bool hidden;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PrivacyScope>()?.hidden ??
      false;

  @override
  bool updateShouldNotify(PrivacyScope oldWidget) => hidden != oldWidget.hidden;
}

/// Formattazione degli importi che rispetta la "Privacy Occhio".
extension PrivacyMoney on BuildContext {
  bool get amountsHidden => PrivacyScope.of(this);

  /// `€ 1.250,50`, oppure `€ ••••,••` se gli importi sono nascosti.
  String money(int cents, {bool showSign = false, bool decimals = true}) =>
      amountsHidden
      ? Money.masked
      : Money.format(cents, showSign: showSign, decimals: decimals);

  /// `€ 1.250` (senza decimali) o importo mascherato.
  String moneyRounded(int cents) =>
      amountsHidden ? Money.masked : Money.formatRounded(cents);

  /// `€ 1,2k` per assi e chip compatti, o `€ •••` se nascosto.
  String moneyCompact(int cents) =>
      amountsHidden ? Money.maskedShort : Money.compact(cents);

  /// Prezzo unitario (`€ 169,34`, `$346,85`) o segnaposto se nascosto.
  String unitPrice(double value, String currency) =>
      amountsHidden ? Money.maskedShort : Money.unitPrice(value, currency);
}
