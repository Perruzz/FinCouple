import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';

/// Pianifica una spesa futura certa o "Da Definire" (range min–max).
Future<ScheduledExpense?> showScheduledExpenseSheet(
  BuildContext context, {
  ScheduledExpense? expense,
  DateTime? initialDate,
}) {
  return showAppSheet<ScheduledExpense>(
    context,
    expand: true,
    builder: (_) => _ScheduledForm(expense: expense, initialDate: initialDate),
  );
}

class _ScheduledForm extends ConsumerStatefulWidget {
  const _ScheduledForm({this.expense, this.initialDate});

  final ScheduledExpense? expense;
  final DateTime? initialDate;

  @override
  ConsumerState<_ScheduledForm> createState() => _ScheduledFormState();
}

class _ScheduledFormState extends ConsumerState<_ScheduledForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.expense?.title ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.expense?.note ?? '',
  );
  late bool _uncertain = widget.expense?.isUncertain ?? false;
  late int _amount = widget.expense?.isUncertain == true
      ? 0
      : (widget.expense?.amountCents ?? 0);
  late RangeValues _range = RangeValues(
    (widget.expense?.minAmountCents ?? 50000) / 100,
    (widget.expense?.maxAmountCents ?? 100000) / 100,
  );
  late double _rangeMax = (_range.end * 2).clamp(500, 20000).toDouble();
  late DateTime _date =
      widget.expense?.dueDate ??
      widget.initialDate ??
      Dates.addDays(Dates.today(), 30);
  late bool _wholeMonth = widget.expense?.periodEnd != null;
  late Macroarea? _category = widget.expense?.macroarea;
  late String? _accountId = widget.expense?.accountId;
  late bool _shared = widget.expense?.isShared ?? false;
  late int _reminder = widget.expense?.reminderDaysBefore ?? 14;

  bool get _isEdit => widget.expense != null;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(FinanceData data) async {
    final title = _title.text.trim();
    final min = (_range.start * 100).round();
    final max = (_range.end * 100).round();
    if (title.isEmpty || (!_uncertain && _amount <= 0)) {
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.scheduledFormRequired);
      return;
    }
    final now = DateTime.now();
    final account = data.accountById[_accountId];
    final ownerId = _shared ? null : (account?.ownerId ?? data.me.id);
    final due = _wholeMonth ? Dates.startOfMonth(_date) : _date;
    final periodEnd = _wholeMonth ? Dates.endOfMonth(_date) : null;
    final base = widget.expense;
    final expense = base == null
        ? ScheduledExpense(
            id: Ids.newId(),
            coupleId: data.couple.id,
            ownerId: ownerId,
            accountId: _accountId,
            title: title,
            category: _category?.name,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            dueDate: due,
            periodEnd: periodEnd,
            isUncertain: _uncertain,
            amountCents: _uncertain ? max : _amount,
            minAmountCents: _uncertain ? min : null,
            maxAmountCents: _uncertain ? max : null,
            status: ScheduledStatus.planned,
            reminderDaysBefore: _reminder,
            isShared: _shared,
            splitMode: _shared ? data.couple.splitMode : null,
            createdAt: now,
            updatedAt: now,
          )
        : base.copyWith(
            ownerId: ownerId,
            accountId: _accountId,
            title: title,
            category: _category?.name,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            dueDate: due,
            periodEnd: periodEnd,
            isUncertain: _uncertain,
            amountCents: _uncertain ? max : _amount,
            minAmountCents: _uncertain ? min : null,
            maxAmountCents: _uncertain ? max : null,
            reminderDaysBefore: _reminder,
            isShared: _shared,
            splitMode: _shared ? data.couple.splitMode : null,
          );
    await ref.read(financeRepositoryProvider).saveScheduled(expense);
    await Haptics.success();
    if (mounted) Navigator.of(context).pop(expense);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: _isEdit
                ? context.l10n.scheduledFormEdit
                : context.l10n.scheduledFormNew,
            subtitle: context.l10n.scheduledFormHint,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: context.l10n.scheduledFormWhat,
                      hintText: context.l10n.scheduledFormWhatHint,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(context.l10n.scheduledFixedAmount),
                        icon: const Icon(AppIcons.euro),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(context.l10n.eventToDefine),
                        icon: const Icon(AppIcons.help),
                      ),
                    ],
                    selected: {_uncertain},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) {
                      Haptics.selection();
                      setState(() => _uncertain = s.first);
                    },
                  ),
                  const SizedBox(height: 14),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    child: _uncertain
                        ? () {
                            final step = _rangeMax <= 1000
                                ? 10.0
                                : (_rangeMax <= 5000 ? 50.0 : 100.0);
                            final divisions = (_rangeMax / step).round().clamp(
                              10,
                              100,
                            );
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.scheduledFormRange(
                                    context.moneyRounded(
                                      (_range.start * 100).round(),
                                    ),
                                    context.moneyRounded(
                                      (_range.end * 100).round(),
                                    ),
                                  ),
                                  style: context.text.titleMedium,
                                ),
                                RangeSlider(
                                  values: _range,
                                  min: 0,
                                  max: _rangeMax,
                                  divisions: divisions,
                                  labels: RangeLabels(
                                    context.moneyRounded(
                                      (_range.start * 100).round(),
                                    ),
                                    context.moneyRounded(
                                      (_range.end * 100).round(),
                                    ),
                                  ),
                                  onChanged: (v) => setState(
                                    () => _range = RangeValues(
                                      (v.start / step).round() * step,
                                      (v.end / step).round() * step,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        context.l10n.scheduledFormScale(
                                          context.moneyRounded(
                                            (_rangeMax * 100).round(),
                                          ),
                                        ),
                                        style: context.text.labelSmall,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () {
                                        Haptics.selection();
                                        setState(
                                          () => _rangeMax = (_rangeMax * 2)
                                              .clamp(500, 50000)
                                              .toDouble(),
                                        );
                                      },
                                      child: Text(
                                        context
                                            .l10n
                                            .scheduledFormIncreaseScale,
                                      ),
                                    ),
                                  ],
                                ),
                                MutedBox(
                                  child: Text(
                                    context.l10n.scheduledFormEngineHint(
                                      context.moneyRounded(
                                        (_range.end * 100).round(),
                                      ),
                                    ),
                                    style: context.text.bodySmall,
                                  ),
                                ),
                              ],
                            );
                          }()
                        : EuroField(
                            label: context.l10n.commonAmount,
                            initialCents: _amount,
                            onChanged: (c) => _amount = c ?? 0,
                          ),
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const AppIcon(AppIcons.duoCalendar),
                    title: Text(
                      _wholeMonth
                          ? context.l10n.scheduledInMonth(Dates.month(_date))
                          : Dates.full(_date),
                    ),
                    subtitle: Text(Dates.countdown(_date)),
                    trailing: const Icon(AppIcons.eventPlan),
                    onTap: () async {
                      final picked = _wholeMonth
                          ? await pickMonth(context, initial: _date)
                          : await pickDate(
                              context,
                              initial: _date,
                              first: Dates.today(),
                            );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                  AppSwitchTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.scheduledFormWholeMonth),
                    subtitle: Text(context.l10n.scheduledFormWholeMonthHint),
                    value: _wholeMonth,
                    onChanged: (v) => setState(() => _wholeMonth = v),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.commonMacroarea,
                    style: context.text.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in Macroarea.values)
                        ChoiceChip(
                          avatar: AppIcon(m.icon, size: 16),
                          label: Text(m.shortLabel),
                          selected: _category == m,
                          onSelected: (v) {
                            Haptics.selection();
                            setState(() => _category = v ? m : null);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.l10n.scheduledFormAccount,
                    style: context.text.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: Text(context.l10n.scheduledFormDontKnow),
                        selected: _accountId == null,
                        onSelected: (_) => setState(() => _accountId = null),
                      ),
                      for (final a in data.writableAccounts.where(
                        (a) => a.type.isCashLike,
                      ))
                        ChoiceChip(
                          label: Text(
                            a.isJoint
                                ? '${a.name} · ${context.l10n.commonOurs}'
                                : '${a.name} · ${data.nameOf(a.ownerId)}',
                          ),
                          selected: _accountId == a.id,
                          onSelected: (_) => setState(() {
                            _accountId = a.id;
                            if (a.isJoint) _shared = true;
                          }),
                        ),
                    ],
                  ),
                  if (data.isPaired)
                    AppSwitchTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.recurringCoupleExpense),
                      subtitle: Text(
                        context.l10n.scheduledFormSplitRule(
                          data.splitModeLabel(data.couple.splitMode),
                        ),
                      ),
                      value: _shared,
                      onChanged: (v) => setState(() => _shared = v),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.recurringReminder(_reminder),
                    style: context.text.labelLarge,
                  ),
                  Slider(
                    value: _reminder.toDouble(),
                    min: 0,
                    max: 60,
                    divisions: 12,
                    label: context.l10n.liquidityDays(_reminder),
                    onChanged: (v) => setState(() => _reminder = v.round()),
                  ),
                  TextField(
                    controller: _note,
                    decoration: InputDecoration(
                      labelText: context.l10n.scheduledFormNotes,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _save(data),
                child: Text(
                  _isEdit ? context.l10n.commonSave : context.l10n.calendarPlan,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
