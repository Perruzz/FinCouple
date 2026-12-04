import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/enums.dart';
import '../domain/icon_keys.dart';
import '../l10n/l10n.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../utils/money.dart';
import 'bouncy_tap.dart';
import 'icon_badge.dart';

/// Campo importo in euro con i separatori della lingua attiva
/// (`1.250,50` / `1,250.50`).
class EuroField extends StatefulWidget {
  const EuroField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialCents,
    this.helper,
    this.allowNegative = false,
    this.autofocus = false,
  });

  final String label;
  final int? initialCents;
  final String? helper;
  final bool allowNegative;
  final bool autofocus;
  final ValueChanged<int?> onChanged;

  @override
  State<EuroField> createState() => _EuroFieldState();
}

class _EuroFieldState extends State<EuroField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialCents == null || widget.initialCents == 0
        ? ''
        : Money.plain(widget.initialCents!),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.numberWithOptions(
        decimal: true,
        signed: widget.allowNegative,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(widget.allowNegative ? r'[0-9.,\-]' : r'[0-9.,]'),
        ),
      ],
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        prefixText: L10n.isEnglish ? '€' : '€ ',
      ),
      onChanged: (v) => widget.onChanged(Money.parse(v)),
    );
  }
}

/// Campo per numeri decimali liberi (quote frazionarie, prezzi unitari):
/// accetta sia la virgola sia il punto come separatore decimale.
class DecimalField extends StatefulWidget {
  const DecimalField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initial,
    this.helper,
    this.prefixText,
    this.suffixText,
    this.autofocus = false,
    this.controller,
  });

  final String label;
  final double? initial;
  final String? helper;
  final String? prefixText;
  final String? suffixText;
  final bool autofocus;

  /// Controller esterno (per impostare il valore da fuori, es. "Vendi tutto").
  final TextEditingController? controller;
  final ValueChanged<double?> onChanged;

  @override
  State<DecimalField> createState() => _DecimalFieldState();
}

class _DecimalFieldState extends State<DecimalField> {
  late final TextEditingController _controller =
      widget.controller ??
      TextEditingController(
        text: widget.initial == null || widget.initial == 0
            ? ''
            : Money.quantityInput(widget.initial!),
      );

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        helperMaxLines: 2,
        prefixText: widget.prefixText,
        suffixText: widget.suffixText,
      ),
      onChanged: (v) => widget.onChanged(Money.parseQuantity(v)),
    );
  }
}

/// Scelta rapida di un'icona vettoriale (avatar dei partner, obiettivi):
/// griglia di badge squircle con selezione animata.
class IconChoicePicker extends StatelessWidget {
  const IconChoicePicker({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.options,
    required this.iconFor,
    this.tint,
  });

  /// Avatar dei partner.
  factory IconChoicePicker.avatar({
    Key? key,
    required String selected,
    required ValueChanged<String> onSelected,
    Color? tint,
  }) => IconChoicePicker(
    key: key,
    selected: IconKeys.normalizeAvatar(selected),
    onSelected: onSelected,
    options: IconKeys.avatarOptions,
    iconFor: AppIcons.avatar,
    tint: tint,
  );

  final String selected;
  final ValueChanged<String> onSelected;
  final List<String> options;
  final IconData Function(String key) iconFor;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final accent = tint ?? context.colors.primary;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final key in options)
          BouncyTap(
            pressedScale: 0.9,
            haptic: TapHaptic.selection,
            onTap: () => onSelected(key),
            child: Semantics(
              button: true,
              selected: key == selected,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: key == selected
                      ? BadgeTint.background(context, accent)
                      : context.fin.surfaceMuted,
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: key == selected ? accent : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: AnimatedScale(
                  scale: key == selected ? 1.08 : 1,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: AppIcon(
                    iconFor(key),
                    size: 24,
                    color: key == selected
                        ? BadgeTint.foreground(context, accent)
                        : context.fin.textSecondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Interruttore con etichetta (adattivo iOS/Android) con feedback aptico.
class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged == null
          ? null
          : (v) {
              Haptics.selection();
              onChanged(v);
            },
      title: title,
      subtitle: subtitle,
      secondary: secondary,
      contentPadding: contentPadding,
    );
  }
}

/// Selettore del giorno del mese (accredito stipendio, addebiti).
class DayOfMonthField extends StatelessWidget {
  const DayOfMonthField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.text.bodyMedium)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                context.l10n.dayOfMonthValue(value),
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 1,
          max: 31,
          divisions: 30,
          label: '$value',
          onChanged: (v) {
            if (v.round() != value) Haptics.selection();
            onChanged(v.round());
          },
        ),
      ],
    );
  }
}

/// Matrice privacy: Privato / Solo saldo / Trasparente.
class VisibilitySelector extends StatelessWidget {
  const VisibilitySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AccountVisibility value;
  final ValueChanged<AccountVisibility> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final v in AccountVisibility.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Haptics.selection();
                onChanged(v);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: v == value
                      ? context.colors.primaryContainer
                      : context.fin.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      v.icon,
                      size: 20,
                      color: v == value
                          ? context.colors.onPrimaryContainer
                          : context.fin.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v.label, style: context.text.titleSmall),
                          Text(v.description, style: context.text.bodySmall),
                        ],
                      ),
                    ),
                    if (v == value)
                      Icon(AppIcons.checkCircle, color: context.colors.primary),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Tipologia del conto con icone.
class AccountTypeSelector extends StatelessWidget {
  const AccountTypeSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.allowed = AccountType.values,
  });

  final AccountType value;
  final ValueChanged<AccountType> onChanged;
  final List<AccountType> allowed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final t in allowed)
          ChoiceChip(
            avatar: AppIcon(t.icon, size: 18),
            label: Text(t.label),
            selected: t == value,
            onSelected: (_) {
              Haptics.selection();
              onChanged(t);
            },
          ),
      ],
    );
  }
}
