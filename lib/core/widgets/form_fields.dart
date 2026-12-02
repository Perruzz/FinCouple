import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/enums.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../utils/money.dart';

/// Campo importo in euro con parsing italiano (1.250,50).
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
        prefixText: '€ ',
      ),
      onChanged: (v) => widget.onChanged(Money.parse(v)),
    );
  }
}

/// Scelta rapida dell'emoji avatar.
class EmojiPicker extends StatelessWidget {
  const EmojiPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.options = defaultOptions,
  });

  final String selected;
  final ValueChanged<String> onSelected;
  final List<String> options;

  static const defaultOptions = [
    '🌸',
    '🧔',
    '🦊',
    '🐻',
    '🌻',
    '🐱',
    '🦁',
    '🌙',
    '⭐️',
    '🍀',
    '🐼',
    '🎧',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in options)
          GestureDetector(
            onTap: () {
              Haptics.selection();
              onSelected(e);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: e == selected
                    ? context.colors.primaryContainer
                    : context.fin.surfaceMuted,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: e == selected
                      ? context.colors.primary
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Text(e, style: const TextStyle(fontSize: 22)),
            ),
          ),
      ],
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
                'il $value',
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
                      Icon(
                        Icons.check_circle_rounded,
                        color: context.colors.primary,
                      ),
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
            avatar: Icon(t.icon, size: 18),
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
