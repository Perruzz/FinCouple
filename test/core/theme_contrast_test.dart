import 'package:fincouple/core/theme/app_theme.dart';
import 'package:fincouple/core/theme/pastel_palette.dart';
import 'package:fincouple/core/widgets/icon_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Rapporto di contrasto WCAG 2.x tra due colori opachi.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

/// Soglia AA per il testo normale.
const aa = 4.5;

void main() {
  for (final palette in PastelPalette.values) {
    for (final brightness in Brightness.values) {
      final variant = brightness == Brightness.dark ? 'Soft Dark' : 'Light';
      group('${palette.label} · $variant', () {
        final p = palette.colors(brightness);
        final theme = AppTheme.build(palette, brightness);
        final fin = theme.extension<FinColors>()!;
        final backgrounds = {
          'surface': p.surface,
          'background': p.background,
          'surfaceMuted': p.surfaceMuted,
        };

        void expectReadable(String name, Color fg, Map<String, Color> bgs) {
          for (final MapEntry(key: bgName, value: bg) in bgs.entries) {
            final ratio = contrast(fg, bg);
            expect(
              ratio,
              greaterThanOrEqualTo(aa),
              reason: '$name su $bgName: ${ratio.toStringAsFixed(2)}:1',
            );
          }
        }

        test('testi primari e secondari leggibili su tutte le superfici', () {
          expectReadable('textPrimary', p.textPrimary, backgrounds);
          expectReadable('textSecondary', p.textSecondary, backgrounds);
        });

        test('colori semantici (entrate, uscite, avvisi) leggibili', () {
          expectReadable('positive', fin.positive, backgrounds);
          expectReadable('negative', fin.negative, backgrounds);
          expectReadable('warning', fin.warning, backgrounds);
          expectReadable('info', fin.info, backgrounds);
        });

        test('pulsanti e contenitori colorati', () {
          expectReadable('onPrimary', p.onPrimary, {'primary': p.primary});
          expectReadable('primary', p.primary, {
            'surface': p.surface,
            'background': p.background,
          });
          expectReadable('onPrimaryContainer', p.onPrimaryContainer, {
            'primaryContainer': p.primaryContainer,
          });
          expectReadable('onSecondaryContainer', p.onSecondaryContainer, {
            'secondaryContainer': p.secondaryContainer,
          });
          expectReadable('onSecondary', theme.colorScheme.onSecondary, {
            'secondary': theme.colorScheme.secondary,
          });
          expectReadable('onTertiary', theme.colorScheme.onTertiary, {
            'tertiary': theme.colorScheme.tertiary,
          });
          expectReadable('onError', theme.colorScheme.onError, {
            'error': theme.colorScheme.error,
          });
        });

        test('testi primari e secondari leggibili anche sul gradiente hero', () {
          final hero = {
            for (final (i, c) in p.heroGradient.indexed) 'hero[$i]': c,
          };
          expectReadable('textPrimary', p.textPrimary, hero);
          expectReadable('textSecondary', p.textSecondary, hero);
        });

        test('BadgeTint: contrasto testo/sfondo su tinte semantiche e partner', () {
          final swatches = {
            'primary': p.primary,
            'positive': fin.positive,
            'negative': fin.negative,
            'warning': fin.warning,
            'info': fin.info,
            'partnerA': fin.partnerA,
            'partnerB': fin.partnerB,
            'joint': fin.joint,
          };
          final dark = brightness == Brightness.dark;
          for (final MapEntry(key: name, value: tint) in swatches.entries) {
            final bg = BadgeTint.backgroundFor(
              tint,
              surface: p.surface,
              dark: dark,
            );
            final fg = BadgeTint.foregroundFor(tint, dark: dark);
            final ratio = contrast(fg, bg);
            expect(
              ratio,
              greaterThanOrEqualTo(aa),
              reason:
                  'BadgeTint($name) su surface: ${ratio.toStringAsFixed(2)}:1',
            );
          }
        });
      });
    }
  }
}
