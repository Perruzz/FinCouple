import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import 'bouncy_tap.dart';

/// Stato dell'importo digitato sul tastierino (gestisce i centesimi).
class AmountInput {
  const AmountInput(this.text);

  /// Testo grezzo, es. "12,5".
  final String text;

  static const empty = AmountInput('');

  /// Identificativo del tasto "cancella" del tastierino.
  static const backspace = 'backspace';

  factory AmountInput.fromCents(int cents) {
    if (cents <= 0) return empty;
    final euros = cents ~/ 100;
    final rest = cents % 100;
    return AmountInput(
      rest == 0 ? '$euros' : '$euros,${rest.toString().padLeft(2, '0')}',
    );
  }

  int get cents {
    if (text.isEmpty) return 0;
    final parts = text.split(',');
    final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]) ?? 0;
    var decimals = parts.length > 1 ? parts[1] : '';
    decimals = decimals.padRight(2, '0').substring(0, 2);
    return whole * 100 + (int.tryParse(decimals) ?? 0);
  }

  AmountInput press(String key) {
    if (key == backspace) {
      return AmountInput(
        text.isEmpty ? '' : text.substring(0, text.length - 1),
      );
    }
    if (key == ',') {
      if (text.contains(',')) return this;
      return AmountInput(text.isEmpty ? '0,' : '$text,');
    }
    if (text.contains(',') && text.split(',')[1].length >= 2) return this;
    if (!text.contains(',') && text.replaceAll(',', '').length >= 7) {
      return this;
    }
    if (text == '0') return AmountInput(key);
    return AmountInput('$text$key');
  }

  /// Visualizzazione con i separatori della lingua attiva (`1.250,5` in
  /// italiano, `1,250.5` in inglese). Il testo interno usa sempre la virgola.
  String get display {
    if (text.isEmpty) return '0';
    final grouping = L10n.isEnglish ? ',' : '.';
    final parts = text.split(',');
    final whole = parts[0].isEmpty ? '0' : parts[0];
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(grouping);
      buffer.write(whole[i]);
    }
    return parts.length > 1
        ? '$buffer$decimalSeparator${parts[1]}'
        : buffer.toString();
  }

  /// Separatore decimale mostrato sul tastierino.
  static String get decimalSeparator => L10n.isEnglish ? '.' : ',';
}

/// Tastierino numerico per l'inserimento rapido (< 5 secondi).
class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    super.key,
    required this.onKey,
    this.onClear,
    this.onSubmit,
    this.submitEnabled = true,
    this.keyHeight = 50,
  });

  final ValueChanged<String> onKey;

  /// Azzeramento diretto tenendo premuto il tasto cancella.
  final VoidCallback? onClear;
  final VoidCallback? onSubmit;
  final bool submitEnabled;

  /// Altezza dei tasti: più bassa sugli schermi piccoli (es. iPhone SE),
  /// così il foglio di inserimento rapido non va in overflow.
  final double keyHeight;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    [',', '0', AmountInput.backspace],
  ];

  static const double gap = 6;

  /// Altezza totale del tastierino (4 righe di tasti).
  double get height => _rows.length * keyHeight + (_rows.length - 1) * gap;

  @override
  Widget build(BuildContext context) {
    // Dimensioni esplicite: il tastierino vive dentro bottom sheet con
    // altezza non vincolata, quindi niente GridView/stretch.
    final grid = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < _rows.length; r++)
          Padding(
            padding: EdgeInsets.only(bottom: r == _rows.length - 1 ? 0 : gap),
            child: Row(
              children: [
                for (var c = 0; c < _rows[r].length; c++) ...[
                  if (c > 0) const SizedBox(width: gap),
                  Expanded(
                    child: SizedBox(
                      height: keyHeight,
                      child: _Key(
                        label: _rows[r][c],
                        onTap: () => onKey(_rows[r][c]),
                        onClear: onClear,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
    if (onSubmit == null) return grid;
    return Row(
      children: [
        Expanded(child: grid),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          height: height,
          child: BouncyTap(
            pressedScale: 0.94,
            enabled: submitEnabled,
            child: FilledButton(
              onPressed: submitEnabled
                  ? () {
                      Haptics.medium();
                      onSubmit!();
                    }
                  : null,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Icon(
                AppIcons.check,
                size: 30,
                semanticLabel: context.l10n.keypadConfirm,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap, this.onClear});

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final isBackspace = label == AmountInput.backspace;
    return BouncyTap(
      pressedScale: 0.9,
      child: Material(
        color: context.fin.surfaceMuted,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Haptics.selection();
            onTap();
          },
          onLongPress: isBackspace
              ? () {
                  // Tieni premuto "cancella" per azzerare l'importo.
                  Haptics.medium();
                  if (onClear != null) {
                    onClear!();
                  } else {
                    for (var i = 0; i < 12; i++) {
                      onTap();
                    }
                  }
                }
              : null,
          child: Center(
            child: isBackspace
                ? Icon(
                    AppIcons.backspace,
                    color: context.colors.onSurface,
                    semanticLabel: context.l10n.keypadDelete,
                  )
                : Text(
                    label == ',' ? AmountInput.decimalSeparator : label,
                    style: context.text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
