import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_icons.dart';
import 'pastel_palette.dart';

/// Colori semantici dell'app, disponibili con `context.fin`.
@immutable
class FinColors extends ThemeExtension<FinColors> {
  const FinColors({
    required this.positive,
    required this.negative,
    required this.warning,
    required this.info,
    required this.partnerA,
    required this.partnerB,
    required this.joint,
    required this.surfaceMuted,
    required this.textSecondary,
    required this.cardShadow,
    required this.heroGradient,
    required this.radius,
  });

  final Color positive;
  final Color negative;
  final Color warning;
  final Color info;
  final Color partnerA;
  final Color partnerB;
  final Color joint;
  final Color surfaceMuted;
  final Color textSecondary;
  final Color cardShadow;
  final List<Color> heroGradient;
  final double radius;

  @override
  FinColors copyWith({
    Color? positive,
    Color? negative,
    Color? warning,
    Color? info,
    Color? partnerA,
    Color? partnerB,
    Color? joint,
    Color? surfaceMuted,
    Color? textSecondary,
    Color? cardShadow,
    List<Color>? heroGradient,
    double? radius,
  }) {
    return FinColors(
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      partnerA: partnerA ?? this.partnerA,
      partnerB: partnerB ?? this.partnerB,
      joint: joint ?? this.joint,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textSecondary: textSecondary ?? this.textSecondary,
      cardShadow: cardShadow ?? this.cardShadow,
      heroGradient: heroGradient ?? this.heroGradient,
      radius: radius ?? this.radius,
    );
  }

  @override
  FinColors lerp(covariant ThemeExtension<FinColors>? other, double t) {
    if (other is! FinColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return FinColors(
      positive: c(positive, other.positive),
      negative: c(negative, other.negative),
      warning: c(warning, other.warning),
      info: c(info, other.info),
      partnerA: c(partnerA, other.partnerA),
      partnerB: c(partnerB, other.partnerB),
      joint: c(joint, other.joint),
      surfaceMuted: c(surfaceMuted, other.surfaceMuted),
      textSecondary: c(textSecondary, other.textSecondary),
      cardShadow: c(cardShadow, other.cardShadow),
      heroGradient: [
        for (var i = 0; i < heroGradient.length; i++)
          c(heroGradient[i], other.heroGradient[i % other.heroGradient.length]),
      ],
      radius: lerpDouble(radius, other.radius, t) ?? radius,
    );
  }
}

extension FinThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  FinColors get fin => Theme.of(this).extension<FinColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// Costruisce il ThemeData Material 3 a partire da una palette pastello.
abstract final class AppTheme {
  static const double radius = 20;
  static const double radiusSmall = 14;

  static ThemeData build(PastelPalette palette, Brightness brightness) {
    final p = palette.colors(brightness);
    final isDark = brightness == Brightness.dark;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.secondary,
      onSecondary: isDark ? const Color(0xFF1E1A10) : p.textPrimary,
      secondaryContainer: p.secondaryContainer,
      onSecondaryContainer: p.onSecondaryContainer,
      tertiary: p.tertiary,
      onTertiary: isDark ? const Color(0xFF10201C) : p.textPrimary,
      tertiaryContainer: p.tertiaryContainer,
      onTertiaryContainer: p.textPrimary,
      error: isDark ? const Color(0xFFF2A09D) : const Color(0xFFB6433D),
      onError: isDark ? const Color(0xFF3B0D0B) : Colors.white,
      errorContainer: isDark
          ? const Color(0xFF5C2523)
          : const Color(0xFFFBE0DE),
      onErrorContainer: isDark
          ? const Color(0xFFFBE0DE)
          : const Color(0xFF5C2523),
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.background,
      surfaceContainer: p.surfaceMuted,
      surfaceContainerHigh: p.surfaceMuted,
      surfaceContainerHighest: p.surfaceMuted,
      outline: p.outline,
      outlineVariant: p.outline,
      shadow: Colors.black,
      scrim: Colors.black54,
      inverseSurface: p.textPrimary,
      onInverseSurface: p.surface,
      inversePrimary: p.primaryContainer,
      surfaceTint: Colors.transparent,
    );

    final fin = FinColors(
      positive: isDark ? const Color(0xFF8BD3A5) : const Color(0xFF34764D),
      negative: isDark ? const Color(0xFFF2A09D) : const Color(0xFFB6433D),
      warning: isDark ? const Color(0xFFF2C46D) : const Color(0xFF8E6015),
      info: isDark ? const Color(0xFF9FC2E8) : const Color(0xFF446D95),
      partnerA: p.partnerA,
      partnerB: p.partnerB,
      joint: p.joint,
      surfaceMuted: p.surfaceMuted,
      textSecondary: p.textSecondary,
      cardShadow: isDark
          ? Colors.black.withValues(alpha: 0.28)
          : p.textPrimary.withValues(alpha: 0.06),
      heroGradient: p.heroGradient,
      radius: radius,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );

    final textTheme = base.textTheme
        .apply(bodyColor: p.textPrimary, displayColor: p.textPrimary)
        .copyWith(
          displaySmall: base.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            color: p.textPrimary,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: p.textPrimary,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: p.textPrimary,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: p.textPrimary,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: p.textPrimary,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: p.textPrimary,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(color: p.textSecondary),
        );

    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final roundedSmall = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSmall),
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      textTheme: textTheme,
      extensions: [fin],
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      // Icone di sistema (indietro, chiudi) dallo stesso set Phosphor.
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) => const Icon(AppIcons.back),
        closeButtonIconBuilder: (context) => const Icon(AppIcons.close),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: rounded,
        clipBehavior: Clip.antiAlias,
      ),
      dividerTheme: DividerThemeData(color: p.outline, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: roundedSmall,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: roundedSmall,
          side: BorderSide(color: p.outline, width: 1.4),
          foregroundColor: p.textPrimary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: roundedSmall,
          foregroundColor: p.primary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: p.textPrimary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: p.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        labelStyle: TextStyle(color: p.textSecondary),
        hintStyle: TextStyle(color: p.textSecondary.withValues(alpha: 0.9)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceMuted,
        selectedColor: p.primaryContainer,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: textTheme.labelLarge?.copyWith(color: p.textPrimary),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: p.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: p.surfaceMuted,
          selectedBackgroundColor: p.primaryContainer,
          selectedForegroundColor: p.onPrimaryContainer,
          foregroundColor: p.textSecondary,
          side: BorderSide.none,
          shape: roundedSmall,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.primaryContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? p.onPrimaryContainer
                : p.textSecondary,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: p.surface),
        actionTextColor: p.primaryContainer,
        shape: roundedSmall,
      ),
      listTileTheme: ListTileThemeData(
        shape: roundedSmall,
        iconColor: p.textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? p.onPrimary : p.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.primary : p.surfaceMuted,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.surfaceMuted,
        thumbColor: p.primary,
        overlayColor: p.primary.withValues(alpha: 0.12),
        trackHeight: 6,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primary,
        linearTrackColor: p.surfaceMuted,
        circularTrackColor: p.surfaceMuted,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.textPrimary,
        unselectedLabelColor: p.textSecondary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: textTheme.labelLarge,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: roundedSmall,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
