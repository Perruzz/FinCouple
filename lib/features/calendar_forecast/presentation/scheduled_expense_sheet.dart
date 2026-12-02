import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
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
      if (mounted) showSnack(context, 'Inserisci titolo e importo');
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
                ? 'Modifica spesa programmata'
                : 'Pianifica una spesa',
            subtitle:
                'Verrà accantonata nella previsione di liquidità e nel budget.',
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
                    decoration: const InputDecoration(
                      labelText: 'Cosa?',
                      hintText: 'es. Viaggio estivo, revisione auto…',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Importo certo'),
                        icon: Icon(Icons.euro_rounded),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Da definire'),
                        icon: Icon(Icons.help_outline_rounded),
                      ),
                    ],
                    selected: {_uncertain},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) =>
                        setState(() => _uncertain = s.first),
                  ),
                  const SizedBox(height: 14),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    child: _uncertain
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Range stimato: ${Money.formatRounded((_range.start * 100).round())} – ${Money.formatRounded((_range.end * 100).round())}',
                                style: context.text.titleMedium,
                              ),
                              RangeSlider(
                                values: _range,
                                min: 0,
                                max: _rangeMax,
                                divisions: (_rangeMax / 10).round(),
                                labels: RangeLabels(
                                  Money.formatRounded(
                                    (_range.start * 100).round(),
                                  ),
                                  Money.formatRounded(
                                    (_range.end * 100).round(),
                                  ),
                                ),
                                onChanged: (v) => setState(
                                  () => _range = RangeValues(
                                    (v.start / 10).round() * 10,
                                    (v.end / 10).round() * 10,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Scala fino a ${Money.formatRounded((_rangeMax * 100).round())}',
                                    style: context.text.labelSmall,
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _rangeMax = (_rangeMax * 2)
                                          .clamp(500, 50000)
                                          .toDouble(),
                                    ),
                                    child: const Text('Aumenta scala'),
                                  ),
                                ],
                              ),
                              MutedBox(
                                child: Text(
                                  'Il motore previsionale accantona la stima prudenziale (${Money.formatRounded((_range.end * 100).round())}) e ti ricorderà di convertirla nella spesa reale.',
                                  style: context.text.bodySmall,
                                ),
                              ),
                            ],
                          )
                        : EuroField(
                            label: 'Importo',
                            initialCents: _amount,
                            onChanged: (c) => _amount = c ?? 0,
                          ),
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_rounded),
                    title: Text(
                      _wholeMonth
                          ? 'Nel mese di ${Dates.month(_date)}'
                          : Dates.full(_date),
                    ),
                    subtitle: Text(Dates.countdown(_date)),
                    trailing: const Icon(Icons.edit_calendar_rounded),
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
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Data non precisa (tutto il mese)'),
                    subtitle: const Text(
                      'Es. "ad agosto", senza un giorno preciso',
                    ),
                    value: _wholeMonth,
                    onChanged: (v) => setState(() => _wholeMonth = v),
                  ),
                  const SizedBox(height: 8),
                  Text('Macroarea', style: context.text.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in Macroarea.values)
                        ChoiceChip(
                          avatar: Icon(m.icon, size: 16),
                          label: Text(m.shortLabel),
                          selected: _category == m,
                          onSelected: (v) =>
                              setState(() => _category = v ? m : null),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Conto da cui uscirà (opzionale)',
                    style: context.text.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Non so ancora'),
                        selected: _accountId == null,
                        onSelected: (_) => setState(() => _accountId = null),
                      ),
                      for (final a in data.writableAccounts.where(
                        (a) => a.type.isCashLike,
                      ))
                        ChoiceChip(
                          label: Text(
                            a.isJoint
                                ? '${a.name} · Nostro'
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
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Spesa di coppia'),
                      subtitle: Text(
                        'Ripartita con la regola ${data.splitModeLabel(data.couple.splitMode)}',
                      ),
                      value: _shared,
                      onChanged: (v) => setState(() => _shared = v),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    'Promemoria $_reminder giorni prima',
                    style: context.text.labelLarge,
                  ),
                  Slider(
                    value: _reminder.toDouble(),
                    min: 0,
                    max: 60,
                    divisions: 12,
                    label: '$_reminder giorni',
                    onChanged: (v) => setState(() => _reminder = v.round()),
                  ),
                  TextField(
                    controller: _note,
                    decoration: const InputDecoration(
                      labelText: 'Note (opzionale)',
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
                child: Text(_isEdit ? 'Salva' : 'Pianifica'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
