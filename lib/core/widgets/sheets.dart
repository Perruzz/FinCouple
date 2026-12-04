import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/haptics.dart';

/// Apre un bottom sheet morbido che si adatta alla tastiera.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool expand = false,
  bool useRootNavigator = true,
}) {
  Haptics.light();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: useRootNavigator,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * (expand ? 0.94 : 0.9),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: builder(context),
    ),
  );
}

/// Dialog di conferma (true se l'utente conferma).
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: context.colors.error,
                  foregroundColor: context.colors.onError,
                )
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel ?? context.l10n.commonConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Snackbar coerente con il design system (con azione opzionale, es. "Annulla").
void showSnack(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  IconData? icon,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: context.colors.surface, size: 20),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
        duration: const Duration(seconds: 3),
      ),
    );
}

/// Intestazione standard dei bottom sheet.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleLarge),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, style: context.text.bodySmall),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Selettore di data compatto ("Oggi", "Ieri", calendario).
Future<DateTime?> pickDate(
  BuildContext context, {
  DateTime? initial,
  DateTime? first,
  DateTime? last,
}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: first ?? DateTime(now.year - 10),
    lastDate: last ?? DateTime(now.year + 15),
  );
}

/// Selettore di mese (per spese "ad Agosto" e obiettivi).
Future<DateTime?> pickMonth(BuildContext context, {DateTime? initial}) {
  return showAppSheet<DateTime>(
    context,
    builder: (context) => _MonthPicker(initial: initial ?? DateTime.now()),
  );
}

class _MonthPicker extends StatefulWidget {
  const _MonthPicker({required this.initial});

  final DateTime initial;

  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int _year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: context.l10n.calendarPrevMonth,
                  onPressed: () {
                    Haptics.selection();
                    setState(() => _year--);
                  },
                  icon: const Icon(AppIcons.chevronLeft),
                ),
                Expanded(
                  child: Text(
                    '$_year',
                    textAlign: TextAlign.center,
                    style: context.text.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.calendarNextMonth,
                  onPressed: () {
                    Haptics.selection();
                    setState(() => _year++);
                  },
                  icon: const Icon(AppIcons.chevronRight),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 46,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final m = index + 1;
                return ChoiceChip(
                  label: Center(
                    child: Text(
                      Dates.monthOnly(DateTime(_year, m)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  selected:
                      widget.initial.year == _year &&
                      widget.initial.month == m,
                  onSelected: (_) {
                    Haptics.selection();
                    Navigator.pop(context, DateTime(_year, m));
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
