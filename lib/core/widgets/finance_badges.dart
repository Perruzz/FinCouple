import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/entities.dart';
import '../domain/enums.dart';
import '../domain/finance_data.dart';
import '../l10n/l10n.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'icon_badge.dart';

/// Badge della privacy di un conto, sempre leggibile al primo sguardo:
/// chi vede cosa ("Visibile solo a te", "Marco vede solo il saldo"…).
class PrivacyBadge extends StatelessWidget {
  const PrivacyBadge({
    super.key,
    required this.account,
    required this.data,
    this.compact = false,
  });

  final Account account;
  final FinanceData data;

  /// Solo icona ed etichetta breve (Privato / Solo saldo / Trasparente).
  final bool compact;

  static (IconData, String, Color) describe(
    BuildContext context,
    Account account,
    FinanceData data, {
    bool compact = false,
  }) {
    final l10n = context.l10n;
    final fin = context.fin;
    if (account.isJoint) {
      return (
        AppIcons.users,
        compact ? l10n.accountsJointLabel : l10n.privacyJoint,
        fin.joint,
      );
    }
    final icon = account.visibility.icon;
    final color = switch (account.visibility) {
      AccountVisibility.private => fin.negative,
      AccountVisibility.balanceOnly => fin.warning,
      AccountVisibility.transparent => fin.positive,
    };
    if (compact) return (icon, account.visibility.label, color);
    final mine = account.ownerId == data.viewerId;
    final other = data.other;
    final String label;
    if (mine) {
      label = other == null
          ? account.visibility.label
          : switch (account.visibility) {
              AccountVisibility.private => l10n.privacyOnlyYou,
              AccountVisibility.balanceOnly => l10n.privacyPartnerSeesTotal(
                other.displayName,
              ),
              AccountVisibility.transparent => l10n.privacyPartnerSeesAll(
                other.displayName,
              ),
            };
    } else {
      label = switch (account.visibility) {
        AccountVisibility.balanceOnly => l10n.privacyYouSeeTotal,
        AccountVisibility.transparent => l10n.privacySharedWithYou,
        AccountVisibility.private => account.visibility.label,
      };
    }
    return (icon, label, color);
  }

  @override
  Widget build(BuildContext context) {
    final (icon, label, color) = describe(
      context,
      account,
      data,
      compact: compact,
    );
    final fg = BadgeTint.foreground(context, color);
    final bg = BadgeTint.background(context, color);
    return Semantics(
      label: label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 9,
          vertical: compact ? 3 : 4,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: compact ? 12 : 13, color: fg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stato della borsa: pallino pulsante discreto quando il mercato è aperto.
class MarketStatusBadge extends StatelessWidget {
  const MarketStatusBadge({super.key, required this.state, this.dense = false});

  final MarketState state;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final fin = context.fin;
    final color = switch (state) {
      MarketState.open => fin.positive,
      MarketState.preMarket || MarketState.afterHours => fin.warning,
      MarketState.closed || MarketState.unknown => fin.textSecondary,
    };
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Widget dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    if (state.isOpen && !reduceMotion) {
      dot = Stack(
        alignment: Alignment.center,
        children: [
          Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scaleXY(
                begin: 1,
                end: 2.4,
                duration: 1400.ms,
                curve: Curves.easeOut,
              )
              .fadeOut(duration: 1400.ms, curve: Curves.easeOut),
          dot,
        ],
      );
    }
    return Semantics(
      label: state.label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 8 : 10,
          vertical: dense ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: 14, child: Center(child: dot)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                state.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Variazione percentuale colorata con freccia (es. "+1,24%").
class ChangeChip extends StatelessWidget {
  const ChangeChip({super.key, required this.ratio, this.style});

  /// Variazione come rapporto (0,0124 = +1,24%).
  final double ratio;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final fin = context.fin;
    final up = ratio >= 0;
    final color = ratio.abs() < 0.00005
        ? fin.textSecondary
        : (up ? fin.positive : fin.negative);
    final text = '${up ? '+' : '−'}${_percent(ratio.abs())}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          up ? AppIcons.caretUp : AppIcons.caretDown,
          size: 12,
          color: color,
        ),
        const SizedBox(width: 2),
        Text(
          text,
          style: (style ?? context.text.labelMedium)?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  static String _percent(double ratio) {
    final value = (ratio * 100).toStringAsFixed(2);
    final localized = L10n.isEnglish ? value : value.replaceAll('.', ',');
    return '$localized%';
  }
}
