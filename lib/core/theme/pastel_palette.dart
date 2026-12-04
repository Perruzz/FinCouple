import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'phosphor_glyphs.dart';

/// Colori di una variante (chiara o scura) di una palette pastello.
@immutable
class PaletteColors {
  const PaletteColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.tertiaryContainer,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.partnerA,
    required this.partnerB,
    required this.joint,
    required this.heroGradient,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color tertiaryContainer;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;

  /// Colori identificativi di "Mio", "Tuo" e "Nostro".
  final Color partnerA;
  final Color partnerB;
  final Color joint;

  /// Gradiente delle card principali (es. Safe-to-Spend).
  final List<Color> heroGradient;
}

/// Le 5 palette pastello curate, ognuna con variante Light e Soft Dark.
///
/// Testi e colori d'accento rispettano il contrasto WCAG AA (≥ 4,5:1) su
/// superfici, sfondi e gradienti hero: lo verifica
/// `test/core/theme_contrast_test.dart`.
enum PastelPalette {
  matchaSage(
    'Matcha Sage',
    PhDuotone.leaf,
    light: PaletteColors(
      background: Color(0xFFF6F4EC),
      surface: Color(0xFFFFFDF7),
      surfaceMuted: Color(0xFFEDEADD),
      primary: Color(0xFF527958),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFDCEBD6),
      onPrimaryContainer: Color(0xFF203C27),
      secondary: Color(0xFFB59F64),
      secondaryContainer: Color(0xFFF1E8CC),
      onSecondaryContainer: Color(0xFF473A12),
      tertiary: Color(0xFF7FAE9C),
      tertiaryContainer: Color(0xFFD8EDE5),
      textPrimary: Color(0xFF26332A),
      textSecondary: Color(0xFF4F5D51),
      outline: Color(0xFFDAD6C6),
      partnerA: Color(0xFF6E9C74),
      partnerB: Color(0xFFC59B6A),
      joint: Color(0xFF7FA8B5),
      heroGradient: [Color(0xFFCFE3C8), Color(0xFFEFE6C8)],
    ),
    dark: PaletteColors(
      background: Color(0xFF141A15),
      surface: Color(0xFF1D251E),
      surfaceMuted: Color(0xFF273128),
      primary: Color(0xFFA9CFA4),
      onPrimary: Color(0xFF12261A),
      primaryContainer: Color(0xFF34503A),
      onPrimaryContainer: Color(0xFFD5EDD0),
      secondary: Color(0xFFD9CB9E),
      secondaryContainer: Color(0xFF4A4127),
      onSecondaryContainer: Color(0xFFF1E8CC),
      tertiary: Color(0xFF9CCDBB),
      tertiaryContainer: Color(0xFF2B4A40),
      textPrimary: Color(0xFFE6EEE3),
      textSecondary: Color(0xFFA2B1A3),
      outline: Color(0xFF364237),
      partnerA: Color(0xFFA9CFA4),
      partnerB: Color(0xFFE5C298),
      joint: Color(0xFF9FC6D2),
      heroGradient: [Color(0xFF2C4232), Color(0xFF3D3A28)],
    ),
  ),
  lavenderMist(
    'Lavender Mist',
    PhDuotone.flowerLotus,
    light: PaletteColors(
      background: Color(0xFFF7F5FC),
      surface: Color(0xFFFFFFFF),
      surfaceMuted: Color(0xFFEEEAF7),
      primary: Color(0xFF7863B8),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFE7E0F8),
      onPrimaryContainer: Color(0xFF30245A),
      secondary: Color(0xFFA48FD6),
      secondaryContainer: Color(0xFFF0EAFB),
      onSecondaryContainer: Color(0xFF3B2D66),
      tertiary: Color(0xFFD99BBE),
      tertiaryContainer: Color(0xFFF8E3EE),
      textPrimary: Color(0xFF2D2740),
      textSecondary: Color(0xFF5A536D),
      outline: Color(0xFFE0DBEC),
      partnerA: Color(0xFF8C79C9),
      partnerB: Color(0xFFD996B8),
      joint: Color(0xFF86A9D6),
      heroGradient: [Color(0xFFE3DAF8), Color(0xFFF7E1EE)],
    ),
    dark: PaletteColors(
      background: Color(0xFF16141E),
      surface: Color(0xFF201D2B),
      surfaceMuted: Color(0xFF2A2637),
      primary: Color(0xFFC5B6F0),
      onPrimary: Color(0xFF291E4C),
      primaryContainer: Color(0xFF45396B),
      onPrimaryContainer: Color(0xFFE9E2FF),
      secondary: Color(0xFFB9A8E6),
      secondaryContainer: Color(0xFF3B3159),
      onSecondaryContainer: Color(0xFFEDE6FF),
      tertiary: Color(0xFFEDB6D3),
      tertiaryContainer: Color(0xFF5A3449),
      textPrimary: Color(0xFFECE8F6),
      textSecondary: Color(0xFFAAA3BC),
      outline: Color(0xFF3A3549),
      partnerA: Color(0xFFC5B6F0),
      partnerB: Color(0xFFEDB6D3),
      joint: Color(0xFFA9C4EC),
      heroGradient: [Color(0xFF3A3060), Color(0xFF4D2F45)],
    ),
  ),
  peachBlossom(
    'Peach Blossom',
    PhDuotone.orangeSlice,
    light: PaletteColors(
      background: Color(0xFFFFF6F1),
      surface: Color(0xFFFFFFFF),
      surfaceMuted: Color(0xFFFBEBE3),
      primary: Color(0xFFB05A36),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFFFE1D3),
      onPrimaryContainer: Color(0xFF5A2914),
      secondary: Color(0xFFE5A56B),
      secondaryContainer: Color(0xFFFDEBD8),
      onSecondaryContainer: Color(0xFF5B3511),
      tertiary: Color(0xFFDE9AA3),
      tertiaryContainer: Color(0xFFFBE3E6),
      textPrimary: Color(0xFF3C2A24),
      textSecondary: Color(0xFF6B534B),
      outline: Color(0xFFF0DDD3),
      partnerA: Color(0xFFE08E6D),
      partnerB: Color(0xFFD99AA6),
      joint: Color(0xFFE3B567),
      heroGradient: [Color(0xFFFFD9C7), Color(0xFFFDE8CC)],
    ),
    dark: PaletteColors(
      background: Color(0xFF1D1613),
      surface: Color(0xFF28201B),
      surfaceMuted: Color(0xFF332924),
      primary: Color(0xFFF6B79C),
      onPrimary: Color(0xFF4A1F0D),
      primaryContainer: Color(0xFF6B3A26),
      onPrimaryContainer: Color(0xFFFFE1D3),
      secondary: Color(0xFFF2C597),
      secondaryContainer: Color(0xFF5B3D20),
      onSecondaryContainer: Color(0xFFFDEBD8),
      tertiary: Color(0xFFF1B5BD),
      tertiaryContainer: Color(0xFF5C3338),
      textPrimary: Color(0xFFF6EAE4),
      textSecondary: Color(0xFFC4AEA6),
      outline: Color(0xFF433530),
      partnerA: Color(0xFFF6B79C),
      partnerB: Color(0xFFF1B5BD),
      joint: Color(0xFFF2D08F),
      heroGradient: [Color(0xFF5A3324), Color(0xFF574022)],
    ),
  ),
  skySerene(
    'Sky Serene',
    PhDuotone.cloud,
    light: PaletteColors(
      background: Color(0xFFF3F7FA),
      surface: Color(0xFFFFFFFF),
      surfaceMuted: Color(0xFFE6EEF4),
      primary: Color(0xFF46759B),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFDAE9F5),
      onPrimaryContainer: Color(0xFF173652),
      secondary: Color(0xFF8DB0C9),
      secondaryContainer: Color(0xFFE6EFF6),
      onSecondaryContainer: Color(0xFF22394C),
      tertiary: Color(0xFF8CC2BE),
      tertiaryContainer: Color(0xFFDDF0EE),
      textPrimary: Color(0xFF22303C),
      textSecondary: Color(0xFF4C5B68),
      outline: Color(0xFFDAE3EB),
      partnerA: Color(0xFF6C9DC6),
      partnerB: Color(0xFFE0A88F),
      joint: Color(0xFF86C1B6),
      heroGradient: [Color(0xFFD5E6F4), Color(0xFFDDF0EE)],
    ),
    dark: PaletteColors(
      background: Color(0xFF11171E),
      surface: Color(0xFF1A222C),
      surfaceMuted: Color(0xFF242E3B),
      primary: Color(0xFFA8CBE8),
      onPrimary: Color(0xFF10283D),
      primaryContainer: Color(0xFF2F4D69),
      onPrimaryContainer: Color(0xFFDCEAF5),
      secondary: Color(0xFFB4CDE0),
      secondaryContainer: Color(0xFF2E4153),
      onSecondaryContainer: Color(0xFFE6EFF6),
      tertiary: Color(0xFFA9DBD6),
      tertiaryContainer: Color(0xFF284A47),
      textPrimary: Color(0xFFE5EDF4),
      textSecondary: Color(0xFF9EAFBE),
      outline: Color(0xFF313D4B),
      partnerA: Color(0xFFA8CBE8),
      partnerB: Color(0xFFF0C2AE),
      joint: Color(0xFFA9DBD6),
      heroGradient: [Color(0xFF26405A), Color(0xFF244545)],
    ),
  ),
  buttercreamSand(
    'Buttercream Sand',
    PhDuotone.sun,
    light: PaletteColors(
      background: Color(0xFFFBF7EE),
      surface: Color(0xFFFFFFFF),
      surfaceMuted: Color(0xFFF3ECDC),
      primary: Color(0xFF8C6D27),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFF8EBC4),
      onPrimaryContainer: Color(0xFF473710),
      secondary: Color(0xFFCDAE7D),
      secondaryContainer: Color(0xFFF3E7D2),
      onSecondaryContainer: Color(0xFF4B3818),
      tertiary: Color(0xFF9DBB8E),
      tertiaryContainer: Color(0xFFE5F0DD),
      textPrimary: Color(0xFF38311F),
      textSecondary: Color(0xFF615743),
      outline: Color(0xFFEBE2CC),
      partnerA: Color(0xFFD4AE52),
      partnerB: Color(0xFFC79A7A),
      joint: Color(0xFF9DBB8E),
      heroGradient: [Color(0xFFF8E7B5), Color(0xFFF1E3CC)],
    ),
    dark: PaletteColors(
      background: Color(0xFF1B1812),
      surface: Color(0xFF26221A),
      surfaceMuted: Color(0xFF312C22),
      primary: Color(0xFFEBD08A),
      onPrimary: Color(0xFF3C2E08),
      primaryContainer: Color(0xFF5E4D1F),
      onPrimaryContainer: Color(0xFFF8EBC4),
      secondary: Color(0xFFE2C9A0),
      secondaryContainer: Color(0xFF524229),
      onSecondaryContainer: Color(0xFFF3E7D2),
      tertiary: Color(0xFFB9D3AB),
      tertiaryContainer: Color(0xFF384A2F),
      textPrimary: Color(0xFFF3EDDF),
      textSecondary: Color(0xFFBCB29B),
      outline: Color(0xFF403A2D),
      partnerA: Color(0xFFEBD08A),
      partnerB: Color(0xFFE6B898),
      joint: Color(0xFFB9D3AB),
      heroGradient: [Color(0xFF51431B), Color(0xFF4A3B28)],
    ),
  );

  const PastelPalette(
    this.label,
    this.icon, {
    required this.light,
    required this.dark,
  });

  /// Nome della palette (uguale in tutte le lingue).
  final String label;

  /// Descrizione dei colori nella lingua attiva.
  String get description {
    final l10n = L10n.current;
    return switch (this) {
      matchaSage => l10n.paletteMatchaSageDesc,
      lavenderMist => l10n.paletteLavenderMistDesc,
      peachBlossom => l10n.palettePeachBlossomDesc,
      skySerene => l10n.paletteSkySereneDesc,
      buttercreamSand => l10n.paletteButtercreamSandDesc,
    };
  }

  /// Icona vettoriale che rappresenta la palette nei selettori.
  final IconData icon;
  final PaletteColors light;
  final PaletteColors dark;

  PaletteColors colors(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static PastelPalette fromName(String? name) =>
      PastelPalette.values.firstWhere(
        (p) => p.name == name,
        orElse: () => PastelPalette.matchaSage,
      );
}

/// Colori per avatar e obiettivi (indice salvato su database).
const List<Color> kAccentSwatches = [
  Color(0xFF8FB8A8),
  Color(0xFFE8A27C),
  Color(0xFFA996D6),
  Color(0xFF7FA7C9),
  Color(0xFFE59AA8),
  Color(0xFFD9B26F),
  Color(0xFF6FBFC4),
  Color(0xFF9CC58A),
];

Color accentSwatch(int index) =>
    kAccentSwatches[index.abs() % kAccentSwatches.length];
