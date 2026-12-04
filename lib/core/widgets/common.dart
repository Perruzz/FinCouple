import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/entities.dart';
import '../domain/enums.dart';
import '../domain/finance_data.dart';
import '../domain/macroarea.dart';
import '../l10n/l10n.dart';
import '../providers/data_providers.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../theme/pastel_palette.dart';
import '../utils/haptics.dart';
import 'bouncy_tap.dart';
import 'icon_badge.dart';
import 'illustrations.dart';

/// Titolo di sezione con azione opzionale.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.padding,
    this.trailing,
    this.leading,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry? padding;
  final Widget? trailing;

  /// Elemento iniziale opzionale (es. avatar del partner o icona).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(child: Text(title, style: context.text.titleMedium)),
          ?trailing,
          if (action != null)
            TextButton(
              onPressed: onAction == null
                  ? null
                  : () {
                      Haptics.light();
                      onAction!();
                    },
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

/// Stato vuoto illustrato: scena vettoriale (CustomPainter) attorno a
/// un'icona del contesto, testo e call-to-action opzionale.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.tint,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final Color? tint;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: compact ? 14 : 36,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyIllustration(icon: icon, tint: tint, size: compact ? 104 : 140),
          SizedBox(height: compact ? 8 : 14),
          Text(
            title,
            style: context.text.titleMedium,
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 320.ms, delay: 120.ms),
          if (message != null) ...[
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                message!,
                style: context.text.bodyMedium?.copyWith(
                  color: context.fin.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ).animate().fadeIn(duration: 320.ms, delay: 180.ms),
          ],
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: compact ? 12 : 18),
            BouncyTap(
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      Haptics.light();
                      onAction!();
                    },
                    icon: Icon(actionIcon ?? AppIcons.add, size: 18),
                    label: Text(actionLabel!),
                  ),
                )
                .animate()
                .fadeIn(duration: 320.ms, delay: 240.ms)
                .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
          ],
        ],
      ),
    );
  }
}

/// Avatar vettoriale del partner (icona scelta + anello colorato).
class PartnerAvatar extends StatelessWidget {
  const PartnerAvatar({
    super.key,
    required this.partner,
    this.size = 40,
    this.ring = true,
  });

  final Partner? partner;
  final double size;
  final bool ring;

  static Color colorFor(BuildContext context, Partner? partner) {
    if (partner == null) return context.fin.joint;
    return partner.role == PartnerRole.a
        ? context.fin.partnerA
        : context.fin.partnerB;
  }

  @override
  Widget build(BuildContext context) {
    final partner = this.partner;
    final color = colorFor(context, partner);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BadgeTint.background(context, color),
        border: ring ? Border.all(color: color, width: 2) : null,
      ),
      child: AppIcon(
        partner == null ? AppIcons.joint : AppIcons.avatar(partner.iconKey),
        size: size * 0.52,
        color: BadgeTint.foreground(context, color),
        semanticLabel: partner?.displayName ?? context.l10n.commonOurs,
      ),
    );
  }
}

/// Icona della macroarea in un badge squircle pastello.
class MacroareaIcon extends StatelessWidget {
  const MacroareaIcon({
    super.key,
    required this.macroarea,
    this.size = 40,
    this.icon,
  });

  final Macroarea? macroarea;
  final double size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color =
        macroarea?.colorFor(Theme.of(context).brightness) ?? context.fin.joint;
    return IconBadge(
      icon: icon ?? macroarea?.icon ?? AppIcons.swap,
      tint: color,
      size: size,
    );
  }
}

/// Etichetta colorata compatta.
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = BadgeTint.foreground(context, color);
    final bg = BadgeTint.background(context, color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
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
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          if (message != null) ...[
            const SizedBox(height: 14),
            Text(
              message!,
              style: context.text.bodyMedium?.copyWith(
                color: context.fin.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: AppIcons.duoWarning,
      tint: context.fin.warning,
      title: context.l10n.commonErrorTitle,
      message: '$error',
      actionLabel: onRetry == null ? null : context.l10n.commonRetry,
      onAction: onRetry,
    );
  }
}

/// Costruisce la UI solo quando la fotografia dei dati è disponibile.
class FinanceDataBuilder extends ConsumerWidget {
  const FinanceDataBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, FinanceData data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(financeDataProvider);
    return switch (async) {
      AsyncData(:final value) => builder(context, value),
      AsyncError(:final error) => ErrorView(
        error: error,
        onRetry: () => ref.invalidate(financeDataProvider),
      ),
      _ => const LoadingView(),
    };
  }
}

/// Selettore di ambito: Io / Partner / Coppia.
class ScopeSwitcher extends StatelessWidget {
  const ScopeSwitcher({
    super.key,
    required this.data,
    required this.value,
    required this.onChanged,
    this.dense = false,
  });

  final FinanceData data;
  final BudgetScope value;
  final ValueChanged<BudgetScope> onChanged;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scopes = [
      BudgetScope.me,
      if (data.other != null) BudgetScope.partner,
      BudgetScope.couple,
    ];
    return SegmentedButton<BudgetScope>(
      segments: [
        for (final s in scopes)
          ButtonSegment(
            value: s,
            label: Text(switch (s) {
              BudgetScope.me => context.l10n.scopeMe,
              BudgetScope.partner => data.other!.displayName,
              BudgetScope.couple => context.l10n.scopeCouple,
            }, overflow: TextOverflow.ellipsis),
          ),
      ],
      selected: {scopes.contains(value) ? value : BudgetScope.me},
      showSelectedIcon: false,
      style: dense
          ? const ButtonStyle(visualDensity: VisualDensity.compact)
          : null,
      onSelectionChanged: (s) {
        Haptics.selection();
        onChanged(s.first);
      },
    );
  }
}

/// Riga etichetta/valore per dettagli e riepiloghi.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.emphasize = false,
  });

  final String label;
  final Widget value;
  final IconData? icon;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: LayoutBuilder(
        builder: (context, constraints) => _row(context, constraints.maxWidth),
      ),
    );
  }

  Widget _row(BuildContext context, double width) {
    return Row(
      children: [
        if (icon != null) ...[
          AppIcon(icon!, size: 18, color: context.fin.textSecondary),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            label,
            style: emphasize
                ? context.text.titleSmall
                : context.text.bodyMedium?.copyWith(
                    color: context.fin.textSecondary,
                  ),
          ),
        ),
        const SizedBox(width: 12),
        ConstrainedBox(
          // Il valore resta a destra e non supera il 60% della riga.
          constraints: BoxConstraints(maxWidth: width * 0.6),
          child: DefaultTextStyle.merge(
            style: emphasize
                ? context.text.titleMedium
                : context.text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            textAlign: TextAlign.end,
            child: value,
          ),
        ),
      ],
    );
  }
}

/// Icona + testo per i pulsanti affiancati: su schermi stretti o con
/// etichette lunghe (inglese) si riduce invece di uscire dal bordo.
class FittedIconLabel extends StatelessWidget {
  const FittedIconLabel({
    super.key,
    required this.icon,
    required this.label,
    this.iconSize = 18,
  });

  final IconData icon;
  final String label;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize),
          const SizedBox(width: 8),
          Text(label, maxLines: 1),
        ],
      ),
    );
  }
}

/// Pallino colorato per legende.
class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Colore di un conto (per proprietario: mio, tuo, nostro).
Color accountColor(BuildContext context, Account account, FinanceData data) {
  if (account.isJoint) return context.fin.joint;
  final owner = data.partnerById(account.ownerId);
  return owner?.role == PartnerRole.b
      ? context.fin.partnerB
      : context.fin.partnerA;
}

/// Colore di un obiettivo.
Color goalColor(Goal goal) => accentSwatch(goal.colorIndex);

/// Indicatore di variazione (freccia piena su/giù + testo), al posto dei
/// simboli tipografici: resta nitido e coerente con il set di icone.
class TrendText extends StatelessWidget {
  const TrendText({
    super.key,
    required this.up,
    required this.text,
    required this.color,
    this.style,
  });

  final bool up;
  final String text;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? context.text.labelSmall)?.copyWith(color: color);
    final size = (base?.fontSize ?? 12) + 1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          up ? AppIcons.caretUp : AppIcons.caretDown,
          size: size,
          color: color,
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            text,
            style: base,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Entrata animata standard (scaglionata) per card ed elementi di lista:
/// dissolvenza, leggero scorrimento verticale e micro-zoom.
extension EntranceAnimation on Widget {
  Widget entrance(int index, {int baseDelayMs = 40, int maxStagger = 10}) {
    // Oltre una certa posizione niente ritardo: le liste lunghe restano reattive.
    final delay = (math.min(index, maxStagger) * baseDelayMs).ms;
    return animate()
        .fadeIn(duration: 360.ms, delay: delay, curve: Curves.easeOut)
        .slideY(
          begin: 0.06,
          end: 0,
          duration: 460.ms,
          delay: delay,
          curve: Curves.easeOutCubic,
        )
        .scaleXY(
          begin: 0.985,
          end: 1,
          duration: 460.ms,
          delay: delay,
          curve: Curves.easeOutCubic,
        );
  }
}
