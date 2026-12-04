import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/finance_data.dart';
import '../../../../core/domain/macroarea.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/forecast_engine.dart';

/// Colore e icona di un tipo di evento del calendario.
(Color, IconData) eventStyle(BuildContext context, CalendarEventType type) {
  final fin = context.fin;
  return switch (type) {
    CalendarEventType.salary => (fin.positive, AppIcons.duoCash),
    CalendarEventType.extraSalary => (fin.positive, AppIcons.duoGift),
    CalendarEventType.recurring => (
      Macroarea.abbonamenti.colorFor(Theme.of(context).brightness),
      AppIcons.duoRecurring,
    ),
    CalendarEventType.transfer => (fin.info, AppIcons.swap),
    CalendarEventType.scheduled => (fin.warning, AppIcons.duoCalendar),
    CalendarEventType.uncertain => (fin.warning, AppIcons.help),
    CalendarEventType.goalDeadline => (fin.joint, AppIcons.flag),
    CalendarEventType.warranty => (fin.partnerB, AppIcons.duoWarranty),
  };
}

/// Riga di un evento (giorno selezionato e timeline).
class EventTile extends StatelessWidget {
  const EventTile({
    super.key,
    required this.event,
    required this.data,
    this.showDate = false,
  });

  final CalendarEvent event;
  final FinanceData data;
  final bool showDate;

  void _open(BuildContext context) {
    final id = event.refId;
    if (id == null) return;
    switch (event.type) {
      case CalendarEventType.scheduled:
      case CalendarEventType.uncertain:
        context.push('/calendar/scheduled/$id');
      case CalendarEventType.goalDeadline:
        context.push('/goals/$id');
      case CalendarEventType.warranty:
        context.push('/receipts/$id');
      case CalendarEventType.recurring:
      case CalendarEventType.transfer:
        context.push('/settings/recurring');
      case CalendarEventType.salary:
      case CalendarEventType.extraSalary:
        context.push('/settings/incomes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final (color, icon) = eventStyle(context, event.type);
    final owner = data.partnerById(event.ownerId);
    final subtitle = <String>[
      if (showDate) Dates.relative(event.date),
      event.type.label,
      if (event.periodEnd != null)
        context.l10n.eventBy(Dates.day(event.periodEnd!)),
      if (event.accountId != null)
        data.accountLabel(event.accountId)
      else if (event.isShared)
        context.l10n.txShared
      else if (owner != null)
        owner.displayName,
    ];
    final amountText = event.isUncertain
        ? (context.amountsHidden
              ? Money.maskedShort
              : '${context.moneyRounded(event.optimisticCents)} – ${context.moneyRounded(event.amountCents)}')
        : (event.type == CalendarEventType.warranty
              ? ''
              : context.money(event.amountCents, showSign: event.type.isIncome));

    return InkWell(
      onTap: () {
        Haptics.light();
        _open(context);
      },
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          children: [
            Container(
              decoration: event.isUncertain
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: color,
                        width: 1.4,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    )
                  : null,
              child: IconBadge(icon: icon, tint: color, size: 42),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: context.text.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle.join(' · '),
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (amountText.isNotEmpty)
                  Text(
                    amountText,
                    style: context.text.titleSmall?.copyWith(
                      color: event.type.isIncome ? context.fin.positive : null,
                    ),
                  ),
                if (event.isPaid)
                  StatusPill(
                    context.l10n.eventRecorded,
                    color: context.fin.positive,
                    icon: AppIcons.check,
                  ),
                if (event.isUncertain)
                  StatusPill(context.l10n.eventToDefine, color: color),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
