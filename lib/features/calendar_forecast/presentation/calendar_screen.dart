import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/charts.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../application/forecast_providers.dart';
import '../domain/forecast_engine.dart';
import 'scheduled_expense_sheet.dart';
import 'widgets/event_tile.dart';
import 'widgets/swipeable_event_tile.dart';

enum _View { day, timeline, forecast }

/// Calendario finanziario: stipendi, addebiti, spese programmate (anche "da
/// definire"), scadenze degli obiettivi e garanzie, con previsione di liquidità.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focused = Dates.today();
  DateTime _selected = Dates.today();
  CalendarFormat _format = CalendarFormat.month;
  _View _view = _View.day;
  LiquidityScopeKind _projectionScope = LiquidityScopeKind.joint;

  static DateTime _local(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-calendar',
        onPressed: () => showScheduledExpenseSheet(
          context,
          initialDate: _selected.isBefore(Dates.today()) ? null : _selected,
        ),
        icon: const Icon(AppIcons.eventPlan),
        label: Text(context.l10n.calendarPlan),
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final events = ref.watch(
            calendarEventsProvider(Dates.startOfMonth(_focused)),
          );
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(syncControllerProvider.notifier).syncNow(),
            edgeOffset: 72,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  title: Text(context.l10n.navCalendar),
                  actions: [
                    const PrivacyEyeButton(),
                    IconButton(
                      tooltip: context.l10n.dateToday,
                      icon: const Icon(AppIcons.today),
                      onPressed: () {
                        Haptics.selection();
                        setState(() {
                          _focused = Dates.today();
                          _selected = Dates.today();
                        });
                      },
                    ),
                    IconButton(
                      tooltip: _format == CalendarFormat.month
                          ? context.l10n.calendarWeekView
                          : context.l10n.calendarMonthView,
                      icon: Icon(
                        _format == CalendarFormat.month
                            ? AppIcons.viewWeek
                            : AppIcons.viewMonth,
                      ),
                      onPressed: () {
                        Haptics.selection();
                        setState(() {
                          _format = _format == CalendarFormat.month
                              ? CalendarFormat.week
                              : CalendarFormat.month;
                        });
                      },
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: AppCard(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                      child: Column(
                        children: [
                          _MonthHeader(
                            month: _focused,
                            onPickMonth: () async {
                              final picked = await pickMonth(
                                context,
                                initial: _focused,
                              );
                              if (picked != null && mounted) {
                                setState(() => _focused = picked);
                              }
                            },
                            onPrevious: () {
                              Haptics.selection();
                              setState(
                                () => _focused = Dates.addMonths(
                                  _focused,
                                  -1,
                                  preferredDay: 1,
                                ),
                              );
                            },
                            onNext: () {
                              Haptics.selection();
                              setState(
                                () => _focused = Dates.addMonths(
                                  _focused,
                                  1,
                                  preferredDay: 1,
                                ),
                              );
                            },
                          ),
                          _Calendar(
                            focused: _focused,
                            selected: _selected,
                            format: _format,
                            events: events,
                            onSelected: (day) => setState(() {
                              _selected = day;
                              _view = _View.day;
                            }),
                            onPageChanged: (day) =>
                                setState(() => _focused = day),
                            onFormatChanged: (f) => setState(() => _format = f),
                          ),
                          const SizedBox(height: 6),
                          const _Legend(),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: SegmentedButton<_View>(
                      segments: [
                        ButtonSegment(
                          value: _View.day,
                          label: Text(context.l10n.calendarDay),
                        ),
                        ButtonSegment(
                          value: _View.timeline,
                          label: Text(context.l10n.calendarUpcoming),
                        ),
                        ButtonSegment(
                          value: _View.forecast,
                          label: Text(context.l10n.calendarForecast),
                        ),
                      ],
                      selected: {_view},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) {
                        Haptics.selection();
                        setState(() => _view = s.first);
                      },
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  sliver: SliverToBoxAdapter(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: switch (_view) {
                        _View.day => _DayView(
                          key: ValueKey(_selected),
                          day: _selected,
                          events: events[_selected] ?? const [],
                          data: data,
                        ),
                        _View.timeline => _TimelineView(
                          key: const ValueKey('timeline'),
                          data: data,
                        ),
                        _View.forecast => _ForecastView(
                          key: const ValueKey('forecast'),
                          data: data,
                          scope:
                              data.jointAccounts.isEmpty &&
                                  _projectionScope == LiquidityScopeKind.joint
                              ? LiquidityScopeKind.me
                              : _projectionScope,
                          onScope: (s) => setState(() => _projectionScope = s),
                        ),
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    required this.onPickMonth,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPickMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        IconButton(
          tooltip: l10n.calendarPrevMonth,
          onPressed: onPrevious,
          icon: const Icon(AppIcons.chevronLeft),
        ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onPickMonth,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                Dates.month(month),
                style: context.text.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.calendarNextMonth,
          onPressed: onNext,
          icon: const Icon(AppIcons.chevronRight),
        ),
      ],
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.focused,
    required this.selected,
    required this.format,
    required this.events,
    required this.onSelected,
    required this.onPageChanged,
    required this.onFormatChanged,
  });

  final DateTime focused;
  final DateTime selected;
  final CalendarFormat format;
  final Map<DateTime, List<CalendarEvent>> events;
  final ValueChanged<DateTime> onSelected;
  final ValueChanged<DateTime> onPageChanged;
  final ValueChanged<CalendarFormat> onFormatChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fin = context.fin;

    Widget cell(
      DateTime day, {
      required bool isSelected,
      required bool isToday,
      bool outside = false,
    }) {
      final local = _CalendarScreenState._local(day);
      final dayEvents = events[local] ?? const <CalendarEvent>[];
      final hasSalary = dayEvents.any((e) => e.type.isIncome);
      return AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.fromLTRB(4, 2, 4, 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary
              : (isToday ? colors.primaryContainer : null),
          borderRadius: BorderRadius.circular(12),
          border: hasSalary && !isSelected && !outside
              ? Border.all(color: fin.positive, width: 1.6)
              : null,
        ),
        child: Text(
          '${day.day}',
          style: context.text.bodyMedium?.copyWith(
            fontWeight: isSelected || isToday
                ? FontWeight.w700
                : FontWeight.w500,
            color: isSelected
                ? colors.onPrimary
                : (outside
                      ? fin.textSecondary.withValues(alpha: 0.45)
                      : colors.onSurface),
          ),
        ),
      );
    }

    return TableCalendar<CalendarEvent>(
      locale: L10n.intlLocale,
      firstDay: DateTime.utc(2018),
      lastDay: DateTime.utc(2040, 12, 31),
      focusedDay: focused,
      calendarFormat: format,
      availableCalendarFormats: {
        CalendarFormat.month: context.l10n.calendarFormatMonth,
        CalendarFormat.twoWeeks: context.l10n.calendarFormatTwoWeeks,
        CalendarFormat.week: context.l10n.calendarFormatWeek,
      },
      headerVisible: false,
      startingDayOfWeek: StartingDayOfWeek.monday,
      rowHeight: 54,
      daysOfWeekHeight: 22,
      selectedDayPredicate: (d) => Dates.isSameDay(d, selected),
      eventLoader: (d) => events[_CalendarScreenState._local(d)] ?? const [],
      onDaySelected: (day, focusedDay) {
        Haptics.selection();
        onSelected(_CalendarScreenState._local(day));
        onPageChanged(_CalendarScreenState._local(focusedDay));
      },
      onPageChanged: (d) => onPageChanged(_CalendarScreenState._local(d)),
      onFormatChanged: onFormatChanged,
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: context.text.labelSmall!.copyWith(
          color: fin.textSecondary,
        ),
        weekendStyle: context.text.labelSmall!.copyWith(
          color: fin.textSecondary.withValues(alpha: 0.7),
        ),
      ),
      calendarBuilders: CalendarBuilders<CalendarEvent>(
        defaultBuilder: (context, day, _) =>
            cell(day, isSelected: false, isToday: false),
        todayBuilder: (context, day, _) =>
            cell(day, isSelected: false, isToday: true),
        selectedBuilder: (context, day, _) => cell(
          day,
          isSelected: true,
          isToday: Dates.isSameDay(day, DateTime.now()),
        ),
        outsideBuilder: (context, day, _) =>
            cell(day, isSelected: false, isToday: false, outside: true),
        dowBuilder: (context, day) {
          final label = Dates.weekdayShort(day);
          return Center(
            child: Text(
              label,
              style: context.text.labelSmall?.copyWith(
                color: fin.textSecondary,
              ),
            ),
          );
        },
        markerBuilder: (context, day, dayEvents) {
          if (dayEvents.isEmpty) return null;
          final types = dayEvents.map((e) => e.type).toSet().take(4).toList();
          return Positioned(
            bottom: 3,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final t in types)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: eventStyle(context, t).$1,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final items = [
      CalendarEventType.salary,
      CalendarEventType.recurring,
      CalendarEventType.scheduled,
      CalendarEventType.goalDeadline,
      CalendarEventType.warranty,
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: [
        for (final t in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LegendDot(color: eventStyle(context, t).$1, size: 8),
              const SizedBox(width: 4),
              Text(t.label, style: context.text.labelSmall),
            ],
          ),
      ],
    );
  }
}

class _DayView extends StatelessWidget {
  const _DayView({
    super.key,
    required this.day,
    required this.events,
    required this.data,
  });

  final DateTime day;
  final List<CalendarEvent> events;
  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final transactions = data.transactions
        .where((t) => Dates.isSameDay(t.occurredOn, day))
        .toList();
    final spent = transactions
        .where((t) => t.kind == TxKind.expense)
        .fold<int>(0, (s, t) => s + t.amountCents);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(Dates.full(day), style: context.text.titleMedium),
            ),
            if (spent > 0)
              MoneyText(-spent, animate: false, style: context.text.titleSmall),
          ],
        ),
        const SizedBox(height: 10),
        if (events.isEmpty && transactions.isEmpty)
          EmptyState(
            icon: AppIcons.duoSun,
            title: context.l10n.calendarQuietDay,
            message: context.l10n.calendarQuietDayHint,
            compact: true,
          ),
        if (events.isNotEmpty)
          AppCard(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final e in events)
                  SwipeableEventTile(event: e, data: data),
              ],
            ),
          ),
        if (transactions.isNotEmpty) ...[
          SectionHeader(context.l10n.calendarRecorded),
          AppCard(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final t in transactions)
                  TransactionTile(
                    tx: t,
                    data: data,
                    showDate: false,
                    onTap: () => context.push('/transactions/${t.id}'),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TimelineView extends ConsumerWidget {
  const _TimelineView({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref
        .watch(upcomingEventsProvider())
        .where((e) => !e.isPaid)
        .toList();
    if (events.isEmpty) {
      return EmptyState(
        icon: AppIcons.duoCalendar,
        title: context.l10n.calendarNoEvents,
        compact: true,
      );
    }
    final byMonth = groupBy(
      events,
      (CalendarEvent e) => Dates.startOfMonth(e.date),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in byMonth.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    Dates.month(entry.key),
                    style: context.text.titleSmall,
                  ),
                ),
                Text(
                  context.l10n.calendarMonthOutflows(
                    context.moneyRounded(
                      entry.value
                          .where((e) => e.isOutflow)
                          .fold(0, (s, e) => s + e.amountCents),
                    ),
                  ),
                  style: context.text.labelMedium?.copyWith(
                    color: context.fin.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppCard(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final e in entry.value)
                  SwipeableEventTile(event: e, data: data, showDate: true),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ForecastView extends ConsumerWidget {
  const _ForecastView({
    super.key,
    required this.data,
    required this.scope,
    required this.onScope,
  });

  final FinanceData data;
  final LiquidityScopeKind scope;
  final ValueChanged<LiquidityScopeKind> onScope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(liquidityProjectionProvider(scope));
    final lowest = ForecastEngine.lowestPoint(points);
    final scopes = [
      LiquidityScopeKind.me,
      if (data.other != null) LiquidityScopeKind.partner,
      if (data.jointAccounts.isNotEmpty) LiquidityScopeKind.joint,
    ];
    String label(LiquidityScopeKind k) => switch (k) {
      LiquidityScopeKind.me => data.me.displayName,
      LiquidityScopeKind.partner =>
        data.other?.displayName ?? context.l10n.commonPartner,
      LiquidityScopeKind.joint => context.l10n.accountsJointLabel,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in scopes)
              ChoiceChip(
                label: Text(label(k)),
                selected: k == scope,
                onSelected: (_) {
                  Haptics.selection();
                  onScope(k);
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.calendarProjectedTitle,
                style: context.text.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.calendarProjectedHint,
                style: context.text.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LegendDot(color: context.colors.primary, size: 8),
                      const SizedBox(width: 5),
                      Text(
                        context.l10n.calendarPrudentialSeries,
                        style: context.text.labelSmall,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LegendDot(color: context.fin.positive, size: 8),
                      const SizedBox(width: 5),
                      Text(
                        context.l10n.calendarOptimisticSeries,
                        style: context.text.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (points.isEmpty)
                SizedBox(
                  height: 120,
                  child: Center(child: Text(context.l10n.calendarNoLiquid)),
                )
              else
                EuroLineChart(
                  points: [
                    for (final p in points) SeriesPoint(p.date, p.prudential),
                  ],
                  secondary: [
                    for (final p in points) SeriesPoint(p.date, p.optimistic),
                  ],
                  primaryLabel: context.l10n.calendarPrudentialSeries,
                  secondaryLabel: context.l10n.calendarOptimisticSeries,
                  monthlyLabels: false,
                  showZeroLine: true,
                ),
              if (lowest != null) ...[
                const SizedBox(height: 12),
                MutedBox(
                  color: lowest.prudential < 0
                      ? context.colors.errorContainer
                      : null,
                  child: Row(
                    children: [
                      Icon(
                        lowest.prudential < 0
                            ? AppIcons.warning
                            : AppIcons.arrowDown,
                        color: lowest.prudential < 0
                            ? context.colors.onErrorContainer
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.l10n.calendarLowestPoint(
                            context.money(lowest.prudential),
                            Dates.day(lowest.date),
                          ),
                          style: context.text.bodySmall?.copyWith(
                            color: lowest.prudential < 0
                                ? context.colors.onErrorContainer
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
