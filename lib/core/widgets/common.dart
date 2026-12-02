import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/entities.dart';
import '../domain/enums.dart';
import '../domain/finance_data.dart';
import '../domain/macroarea.dart';
import '../providers/data_providers.dart';
import '../theme/app_theme.dart';
import '../theme/pastel_palette.dart';
import '../utils/haptics.dart';

/// Titolo di sezione con azione opzionale.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.padding,
    this.trailing,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry? padding;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Row(
        children: [
          Expanded(child: Text(title, style: context.text.titleMedium)),
          ?trailing,
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

/// Stato vuoto illustrato.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final String emoji;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: compact ? 16 : 40,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            emoji,
            style: TextStyle(fontSize: compact ? 36 : 52),
          ).animate().scale(
            begin: const Offset(0.6, 0.6),
            curve: Curves.easeOutBack,
            duration: 500.ms,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: context.text.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              style: context.text.bodyMedium?.copyWith(
                color: context.fin.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Avatar del partner con emoji e anello colorato.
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
    final color = colorFor(context, partner);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.22),
        border: ring ? Border.all(color: color, width: 2) : null,
      ),
      child: Text(
        partner?.emoji ?? '🏠',
        style: TextStyle(fontSize: size * 0.48),
      ),
    );
  }
}

/// Icona della macroarea in un riquadro pastello.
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? 0.28 : 0.22),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        icon ?? macroarea?.icon ?? Icons.swap_horiz_rounded,
        size: size * 0.52,
        color: color,
      ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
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
      emoji: '🫣',
      title: 'Qualcosa è andato storto',
      message: '$error',
      actionLabel: onRetry == null ? null : 'Riprova',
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
      AsyncError(:final error) => ErrorView(error: error),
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
              BudgetScope.me => 'Io',
              BudgetScope.partner => data.other!.displayName,
              BudgetScope.couple => 'Coppia',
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
          Icon(icon, size: 18, color: context.fin.textSecondary),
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

/// Entrata animata standard per gli elementi di una lista.
extension EntranceAnimation on Widget {
  Widget entrance(int index, {int baseDelayMs = 40}) => animate()
      .fadeIn(duration: 380.ms, delay: (index * baseDelayMs).ms)
      .slideY(
        begin: 0.08,
        end: 0,
        duration: 420.ms,
        delay: (index * baseDelayMs).ms,
        curve: Curves.easeOutCubic,
      );
}
