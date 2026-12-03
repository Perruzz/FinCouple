import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/sheets.dart';

/// Spese fisse e ricorrenti (anche PAC automatici e rate dei debiti).
class RecurringSettingsScreen extends ConsumerWidget {
  const RecurringSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spese ricorrenti')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-recurring',
        onPressed: () => showRecurringForm(context),
        icon: const Icon(AppIcons.add),
        label: const Text('Ricorrenza'),
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final expenses = data.recurring
              .where((r) => r.kind == RecurringKind.expense)
              .toList();
          final transfers = data.recurring
              .where((r) => r.kind == RecurringKind.transfer)
              .toList();
          final monthlyTotal = expenses
              .where((r) => !r.isPaused)
              .fold<int>(0, (s, r) => s + r.monthlyEquivalentCents);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
            children: [
              MutedBox(
                child: Row(
                  children: [
                    const Icon(AppIcons.duoCalculator),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Equivalente mensile delle spese ricorrenti',
                        style: context.text.bodySmall,
                      ),
                    ),
                    Text(
                      Money.format(monthlyTotal),
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
              const SectionHeader('Spese'),
              if (expenses.isEmpty)
                EmptyState(
                  icon: AppIcons.duoRecurring,
                  title: 'Nessuna spesa ricorrente',
                  message:
                      'Affitto, bollette e abbonamenti si registrano da soli.',
                  actionLabel: 'Aggiungi ricorrenza',
                  onAction: () => showRecurringForm(context),
                  compact: true,
                ),
              for (final r in expenses) _RuleCard(rule: r, data: data),
              const SectionHeader('Trasferimenti automatici'),
              if (transfers.isEmpty)
                Text(
                  'Quote verso il conto cointestato, PAC, rate dei finanziamenti…',
                  style: context.text.bodySmall,
                ),
              for (final r in transfers) _RuleCard(rule: r, data: data),
            ],
          );
        },
      ),
    );
  }
}

class _RuleCard extends ConsumerWidget {
  const _RuleCard({required this.rule, required this.data});

  final RecurringRule rule;
  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = rule.nextOccurrence(data.today);
    final editable =
        data.mode != DataMode.cloud ||
        rule.ownerId == null ||
        rule.ownerId == data.me.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        onTap: editable ? () => showRecurringForm(context, rule: rule) : null,
        child: Opacity(
          opacity: rule.isPaused ? 0.5 : 1,
          child: Row(
            children: [
              MacroareaIcon(
                macroarea: rule.macroarea,
                icon: rule.kind == RecurringKind.transfer
                    ? AppIcons.swap
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rule.title, style: context.text.titleSmall),
                    Text(
                      [
                        rule.frequency.label,
                        if (rule.kind == RecurringKind.transfer)
                          '${data.accountLabel(rule.accountId)} → ${data.accountLabel(rule.toAccountId)}'
                        else
                          data.accountLabel(rule.accountId),
                        if (rule.isShared) 'di coppia',
                        if (rule.isPaused)
                          'in pausa'
                        else if (next != null)
                          'prossima ${Dates.relative(next)}',
                      ].join(' · '),
                      style: context.text.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Money.format(rule.amountCents),
                    style: context.text.titleSmall,
                  ),
                  if (rule.frequency != Frequency.monthly)
                    Text(
                      '${Money.formatRounded(rule.monthlyEquivalentCents)}/mese',
                      style: context.text.labelSmall,
                    ),
                ],
              ),
              if (editable)
                IconButton(
                  tooltip: rule.isPaused ? 'Riattiva' : 'Metti in pausa',
                  onPressed: () => ref
                      .read(financeRepositoryProvider)
                      .saveRecurring(rule.copyWith(isPaused: !rule.isPaused)),
                  icon: Icon(rule.isPaused ? AppIcons.play : AppIcons.pause),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form di creazione/modifica di una ricorrenza.
Future<void> showRecurringForm(BuildContext context, {RecurringRule? rule}) {
  return showAppSheet<void>(
    context,
    expand: true,
    builder: (_) => _RecurringForm(rule: rule),
  );
}

class _RecurringForm extends ConsumerStatefulWidget {
  const _RecurringForm({this.rule});

  final RecurringRule? rule;

  @override
  ConsumerState<_RecurringForm> createState() => _RecurringFormState();
}

class _RecurringFormState extends ConsumerState<_RecurringForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.rule?.title ?? '',
  );
  late RecurringKind _kind = widget.rule?.kind ?? RecurringKind.expense;
  late int _amount = widget.rule?.amountCents ?? 0;
  late Frequency _frequency = widget.rule?.frequency ?? Frequency.monthly;
  late int _day = widget.rule?.dayOfMonth ?? 1;
  late String? _accountId = widget.rule?.accountId;
  late String? _toAccountId = widget.rule?.toAccountId;
  late Macroarea? _category = widget.rule?.macroarea ?? Macroarea.casa;
  late bool _shared = widget.rule?.isShared ?? false;
  late bool _fixed = widget.rule?.isFixed ?? true;
  late bool _autoPost = widget.rule?.autoPost ?? true;
  late int _reminder = widget.rule?.reminderDaysBefore ?? 2;
  late DateTime _start = widget.rule?.startDate ?? Dates.today();

  bool get _isEdit => widget.rule != null;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save(FinanceData data) async {
    if (_title.text.trim().isEmpty || _amount <= 0 || _accountId == null) {
      showSnack(context, 'Titolo, importo e conto sono obbligatori');
      return;
    }
    if (_kind == RecurringKind.transfer &&
        (_toAccountId == null || _toAccountId == _accountId)) {
      showSnack(context, 'Scegli un conto di destinazione diverso');
      return;
    }
    final account = data.accountById[_accountId];
    final ownerId = account?.isJoint == true ? null : account?.ownerId;
    final now = DateTime.now();
    final start = Dates.clampedDay(_start.year, _start.month, _day);
    final repo = ref.read(financeRepositoryProvider);
    final base = widget.rule;
    final rule = base == null
        ? RecurringRule(
            id: Ids.newId(),
            coupleId: data.couple.id,
            ownerId: ownerId,
            accountId: _accountId!,
            toAccountId: _kind == RecurringKind.transfer ? _toAccountId : null,
            kind: _kind,
            title: _title.text.trim(),
            amountCents: _amount,
            category: _kind == RecurringKind.expense ? _category?.name : null,
            frequency: _frequency,
            dayOfMonth: _day,
            startDate: start,
            isShared:
                _kind == RecurringKind.expense && (_shared || ownerId == null),
            splitMode:
                _kind == RecurringKind.expense && (_shared || ownerId == null)
                ? data.couple.splitMode
                : null,
            isFixed: _fixed,
            autoPost: _autoPost,
            isPaused: false,
            reminderDaysBefore: _reminder,
            createdAt: now,
            updatedAt: now,
          )
        : base.copyWith(
            ownerId: ownerId,
            accountId: _accountId,
            toAccountId: _kind == RecurringKind.transfer ? _toAccountId : null,
            kind: _kind,
            title: _title.text.trim(),
            amountCents: _amount,
            category: _kind == RecurringKind.expense ? _category?.name : null,
            frequency: _frequency,
            dayOfMonth: _day,
            startDate: start,
            isShared:
                _kind == RecurringKind.expense && (_shared || ownerId == null),
            splitMode:
                _kind == RecurringKind.expense && (_shared || ownerId == null)
                ? (base.splitMode ?? data.couple.splitMode)
                : null,
            isFixed: _fixed,
            autoPost: _autoPost,
            reminderDaysBefore: _reminder,
          );
    await repo.saveRecurring(rule);
    await Haptics.success();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final sources = data.writableAccounts;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: _isEdit ? 'Modifica ricorrenza' : 'Nuova ricorrenza',
            subtitle: 'Le modifiche valgono per le prossime scadenze: i movimenti già registrati non cambiano.',
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<RecurringKind>(
                    segments: const [
                      ButtonSegment(
                        value: RecurringKind.expense,
                        label: Text('Spesa'),
                        icon: Icon(AppIcons.duoReceipt),
                      ),
                      ButtonSegment(
                        value: RecurringKind.transfer,
                        label: Text('Trasferimento'),
                        icon: Icon(AppIcons.swap),
                      ),
                    ],
                    selected: {_kind},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() => _kind = s.first),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _title,
                    decoration: const InputDecoration(
                      labelText: 'Titolo',
                      hintText: 'es. Affitto, Netflix, PAC ETF',
                    ),
                  ),
                  const SizedBox(height: 12),
                  EuroField(
                    label: 'Importo per scadenza',
                    initialCents: _amount,
                    onChanged: (c) => _amount = c ?? 0,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final f in Frequency.values)
                        ChoiceChip(
                          label: Text(f.label),
                          selected: _frequency == f,
                          onSelected: (_) => setState(() => _frequency = f),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_frequency != Frequency.weekly)
                    DayOfMonthField(
                      label: 'Giorno di addebito',
                      value: _day,
                      onChanged: (d) => setState(() => _day = d),
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(AppIcons.playCircle),
                    title: Text('Dal ${Dates.month(_start)}'),
                    subtitle: const Text('Mese della prima scadenza'),
                    onTap: () async {
                      final picked = await pickMonth(context, initial: _start);
                      if (picked != null) setState(() => _start = picked);
                    },
                  ),
                  Text(
                    _kind == RecurringKind.transfer
                        ? 'Da conto'
                        : 'Conto addebitato',
                    style: context.text.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final a in sources)
                        ChoiceChip(
                          label: Text(
                            a.isJoint
                                ? '${a.name} · Nostro'
                                : '${a.name} · ${data.nameOf(a.ownerId)}',
                          ),
                          selected: _accountId == a.id,
                          onSelected: (_) => setState(() => _accountId = a.id),
                        ),
                    ],
                  ),
                  if (_kind == RecurringKind.transfer) ...[
                    const SizedBox(height: 12),
                    Text('Verso conto', style: context.text.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final a in data.activeAccounts.where(
                          (a) => a.id != _accountId,
                        ))
                          ChoiceChip(
                            avatar: Icon(a.type.icon, size: 16),
                            label: Text(
                              a.isJoint
                                  ? '${a.name} · Nostro'
                                  : '${a.name} · ${data.nameOf(a.ownerId)}',
                            ),
                            selected: _toAccountId == a.id,
                            onSelected: (_) =>
                                setState(() => _toAccountId = a.id),
                          ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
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
                            onSelected: (_) => setState(() => _category = m),
                          ),
                      ],
                    ),
                    if (data.isPaired)
                      AppSwitchTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Spesa di coppia'),
                        subtitle: Text(
                          'Ripartita ${data.splitModeLabel(data.couple.splitMode)}',
                        ),
                        value:
                            _shared ||
                            data.accountById[_accountId]?.isJoint == true,
                        onChanged: data.accountById[_accountId]?.isJoint == true
                            ? null
                            : (v) => setState(() => _shared = v),
                      ),
                    AppSwitchTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Spesa fissa'),
                      subtitle: const Text(
                        'Esclusa dal budget variabile (affitto, bollette…)',
                      ),
                      value: _fixed,
                      onChanged: (v) => setState(() => _fixed = v),
                    ),
                  ],
                  AppSwitchTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Registra automaticamente alla scadenza'),
                    value: _autoPost,
                    onChanged: (v) => setState(() => _autoPost = v),
                  ),
                  Text(
                    'Promemoria $_reminder giorni prima',
                    style: context.text.labelLarge,
                  ),
                  Slider(
                    value: _reminder.toDouble(),
                    max: 14,
                    divisions: 14,
                    label: '$_reminder',
                    onChanged: (v) => setState(() => _reminder = v.round()),
                  ),
                  if (_isEdit)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: context.colors.error,
                      ),
                      onPressed: () async {
                        final ok = await confirmAction(
                          context,
                          title: 'Eliminare la ricorrenza?',
                          message: 'I movimenti già registrati restano nello storico.',
                          destructive: true,
                          confirmLabel: 'Elimina',
                        );
                        if (!ok) return;
                        await ref
                            .read(financeRepositoryProvider)
                            .deleteRecurring(widget.rule!);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: const Icon(AppIcons.delete),
                      label: const Text('Elimina ricorrenza'),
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
                child: const Text('Salva'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
