import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/finance_data.dart';
import '../../../../core/domain/macroarea.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/forecast_engine.dart';

/// Colore e icona di un tipo di evento del calendario.
(Color, IconData) eventStyle(BuildContext context, CalendarEventType type) {
  final fin = context.fin;
  return switch (type) {
    CalendarEventType.salary => (fin.positive, Icons.payments_rounded),
    CalendarEventType.extraSalary => (
      fin.positive,
      Icons.card_giftcard_rounded,
    ),
    CalendarEventType.recurring => (
      Macroarea.abbonamenti.colorFor(Theme.of(context).brightness),
      Icons.autorenew_rounded,
    ),
    CalendarEventType.transfer => (fin.info, Icons.swap_horiz_rounded),
    CalendarEventType.scheduled => (fin.warning, Icons.event_rounded),
    CalendarEventType.uncertain => (fin.warning, Icons.help_outline_rounded),
    CalendarEventType.goalDeadline => (fin.joint, Icons.flag_rounded),
    CalendarEventType.warranty => (fin.partnerB, Icons.verified_user_rounded),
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
      if (event.periodEnd != null) 'entro ${Dates.day(event.periodEnd!)}',
      if (event.accountId != null)
        data.accountLabel(event.accountId)
      else if (event.isShared)
        'Di coppia'
      else if (owner != null)
        owner.displayName,
    ];
    final amountText = event.isUncertain
        ? '${Money.formatRounded(event.optimisticCents)} – ${Money.formatRounded(event.amountCents)}'
        : (event.type == CalendarEventType.warranty
              ? ''
              : Money.format(event.amountCents, showSign: event.type.isIncome));

    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(13),
                border: event.isUncertain
                    ? Border.all(
                        color: color,
                        width: 1.4,
                        strokeAlign: BorderSide.strokeAlignInside,
                      )
                    : null,
              ),
              child: Icon(icon, color: color, size: 22),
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
                    'Registrato',
                    color: context.fin.positive,
                    icon: Icons.check_rounded,
                  ),
                if (event.isUncertain) StatusPill('Da definire', color: color),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
