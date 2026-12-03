import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/haptics.dart';

/// Struttura principale con la barra di navigazione inferiore.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  List<NavigationDestination> _destinations(AppLocalizations l10n) => [
    NavigationDestination(
      icon: const Icon(AppIcons.dashboard),
      selectedIcon: const Icon(AppIcons.dashboardActive),
      label: l10n.navHome,
    ),
    NavigationDestination(
      icon: const Icon(AppIcons.transactions),
      selectedIcon: const Icon(AppIcons.transactionsActive),
      label: l10n.navTransactionsTab,
    ),
    NavigationDestination(
      icon: const Icon(AppIcons.calendar),
      selectedIcon: const Icon(AppIcons.calendarActive),
      label: l10n.navCalendar,
    ),
    NavigationDestination(
      icon: const Icon(AppIcons.goals),
      selectedIcon: const Icon(AppIcons.goalsActive),
      label: l10n.navGoals,
    ),
    NavigationDestination(
      icon: const Icon(AppIcons.couple),
      selectedIcon: const Icon(AppIcons.coupleActive),
      label: l10n.navCouple,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destinations = _destinations(context.l10n);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBarTheme(
        data: fittedNavigationBarTheme(context, [
          for (final destination in destinations) destination.label,
        ]),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: destinations,
          onDestinationSelected: (index) {
            Haptics.selection();
            shell.goBranch(index, initialLocation: index == shell.currentIndex);
          },
        ),
      ),
    );
  }
}

/// Fattore massimo di ingrandimento del testo che [NavigationBar] concede
/// alle etichette (lo stesso valore usato internamente dal widget).
const double _maxLabelTextScale = 1.3;

/// Spazio minimo lasciato tra due etichette affiancate.
const double _labelGap = 6;

/// Tema della barra inferiore con le etichette sempre su una riga: se la più
/// lunga non entra nella sua voce (schermo stretto, lingua, testo di sistema
/// ingrandito) il carattere si riduce quanto basta, per tutte le voci.
NavigationBarThemeData fittedNavigationBarTheme(
  BuildContext context,
  List<String> labels,
) {
  final barTheme = NavigationBarTheme.of(context);
  final labelStyle = barTheme.labelTextStyle;
  if (labelStyle == null || labels.isEmpty) return barTheme;

  // Le etichette ereditano lo stile di testo del Material della barra.
  final inherited =
      Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 14);
  final scaler = MediaQuery.textScalerOf(
    context,
  ).clamp(maxScaleFactor: _maxLabelTextScale);
  final direction = Directionality.of(context);
  var widest = 0.0;
  for (final states in const [
    <WidgetState>{WidgetState.selected},
    <WidgetState>{},
  ]) {
    final style = inherited.merge(labelStyle.resolve(states));
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
  }

  final insets = MediaQuery.paddingOf(context);
  final slot =
      (MediaQuery.sizeOf(context).width - insets.horizontal) / labels.length -
      _labelGap;
  if (widest <= slot || slot <= 0) return barTheme;

  final factor = slot / widest;
  return barTheme.copyWith(
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      final style = inherited.merge(labelStyle.resolve(states));
      return style.copyWith(
        fontSize: (style.fontSize ?? 12) * factor,
        letterSpacing: (style.letterSpacing ?? 0) * factor,
      );
    }),
  );
}
