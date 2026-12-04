import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/finance_data.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/sheets.dart';
import '../../domain/forecast_engine.dart';
import '../scheduled_expense_sheet.dart';
import 'event_tile.dart';

/// Evento del calendario; le spese programmate si gestiscono a scorrimento:
/// a destra "Modifica", a sinistra "Elimina" (con "Annulla").
class SwipeableEventTile extends ConsumerWidget {
  const SwipeableEventTile({
    super.key,
    required this.event,
    required this.data,
    this.showDate = false,
  });

  final CalendarEvent event;
  final FinanceData data;
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tile = EventTile(event: event, data: data, showDate: showDate);
    final isScheduled =
        event.type == CalendarEventType.scheduled ||
        event.type == CalendarEventType.uncertain;
    final expense = isScheduled
        ? data.scheduled.where((s) => s.id == event.refId).firstOrNull
        : null;
    final writable =
        expense != null &&
        (data.mode != DataMode.cloud ||
            expense.ownerId == null ||
            expense.ownerId == data.me.id);
    if (!writable) return tile;
    final radius = BorderRadius.circular(16);
    final l10n = context.l10n;
    return Dismissible(
      key: ValueKey('scheduled-${expense.id}-${event.date}'),
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.4,
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: context.colors.primaryContainer,
          borderRadius: radius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.editLine, color: context.colors.onPrimaryContainer),
            const SizedBox(width: 8),
            Text(
              l10n.commonEdit,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: context.colors.errorContainer,
          borderRadius: radius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.commonDelete,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onErrorContainer,
              ),
            ),
            const SizedBox(width: 8),
            Icon(AppIcons.delete, color: context.colors.onErrorContainer),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        await Haptics.medium();
        if (direction == DismissDirection.startToEnd) {
          if (context.mounted) {
            await showScheduledExpenseSheet(context, expense: expense);
          }
          return false;
        }
        return true;
      },
      onDismissed: (_) {
        final repo = ref.read(financeRepositoryProvider);
        repo.deleteScheduled(expense);
        showSnack(
          context,
          l10n.scheduledDeleted,
          actionLabel: l10n.commonUndo,
          onAction: () => repo.saveScheduled(expense.copyWith(deletedAt: null)),
        );
      },
      child: tile,
    );
  }
}
