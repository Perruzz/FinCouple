import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/utils/haptics.dart';

/// Struttura principale con la barra di navigazione inferiore.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _destinations = [
    NavigationDestination(
      icon: Icon(AppIcons.dashboard),
      selectedIcon: Icon(AppIcons.dashboardActive),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(AppIcons.transactions),
      selectedIcon: Icon(AppIcons.transactionsActive),
      label: 'Movimenti',
    ),
    NavigationDestination(
      icon: Icon(AppIcons.calendar),
      selectedIcon: Icon(AppIcons.calendarActive),
      label: 'Calendario',
    ),
    NavigationDestination(
      icon: Icon(AppIcons.goals),
      selectedIcon: Icon(AppIcons.goalsActive),
      label: 'Obiettivi',
    ),
    NavigationDestination(
      icon: Icon(AppIcons.couple),
      selectedIcon: Icon(AppIcons.coupleActive),
      label: 'Coppia',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: _destinations,
        onDestinationSelected: (index) {
          Haptics.selection();
          shell.goBranch(index, initialLocation: index == shell.currentIndex);
        },
      ),
    );
  }
}
