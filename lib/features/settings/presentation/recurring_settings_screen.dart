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
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/sheets.dart';
import '../../analytics/application/analytics_providers.dart';
import '../../analytics/domain/analytics_engine.dart';

/// Spese fisse e ricorrenti (anche PAC automatici e rate dei debiti).
class RecurringSettingsScreen extends ConsumerWidget {
  const RecurringSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.recurringTitle),
        actions: const [PrivacyEyeButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-recurring',
        onPressed: () => showRecurringForm(context),
        icon: const Icon(AppIcons.add),
        label: Text(context.l10n.recurringFab),
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final l10n = context.l10n;
          final summary = ref.watch(
            recurringSummaryProvider(BudgetScope.couple),
          );
          final expenses = data.recurring
              .where((r) => r.kind == RecurringKind.expense)
              .toList();
          final transfers = data.recurring
              .where((r) => r.kind == RecurringKind.transfer)
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
            children: [
              if (summary != null && summary.totalMonthlyCents > 0)
                _RecurringSummaryCard(summary: summary),
              SectionHeader(l10n.recurringExpenses),
              if (expenses.isEmpty)
                EmptyState(
                  icon: AppIcons.duoRecurring,
                  title: l10n.recurringEmptyTitle,
                  message: l10n.recurringEmptyMessage,
                  actionLabel: l10n.recurringAdd,
                  onAction: () => showRecurringForm(context),
                  compact: true,
                ),
              for (final r in expenses) _RuleCard(rule: r, data: data),
              SectionHeader(l10n.recurringTransfers),
              if (transfers.isEmpty)
                Text(
                  l10n.recurringTransfersHint,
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

class _RecurringSummaryCard extends StatelessWidget {
  const _RecurringSummaryCard({required this.summary});

  final RecurringSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fin = context.fin;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(icon: AppIcons.duoCalculator, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.recurringSummaryTitle,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      l10n.recurringAnnualTotal(
                        context.moneyRounded(summary.totalAnnualCents),
                      ),
                      style: context.text.labelSmall?.copyWith(
                        color: fin.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: MoneyText(
                  summary.totalMonthlyCents,
                  decimals: false,
                  style: context.text.headlineSmall,
                ),
              ),
            ],
          ),
          if (summary.monthlyIncomeCents > 0 &&
              summary.totalExpensesMonthlyCents > 0) ...[
            const SizedBox(height: 8),
            StatusPill(
              l10n.recurringIncomeShare(Money.percent(summary.burdenRatio)),
              color: summary.burdenRatio > 0.65
                  ? fin.warning
                  : context.colors.primary,
            ),
          ],
          const SizedBox(height: 12),
          SegmentedBar(
            height: 8,
            segments: [
              (summary.fixedMonthlyCents.toDouble(), fin.negative),
              (summary.subscriptionsMonthlyCents.toDouble(), fin.warning),
              (summary.autoInvestMonthlyCents.toDouble(), fin.positive),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              if (summary.fixedMonthlyCents > 0)
                _SummaryLegend(
                  color: fin.negative,
                  label: l10n.recurringFixedBills,
                  cents: summary.fixedMonthlyCents,
                ),
              if (summary.subscriptionsMonthlyCents > 0)
                _SummaryLegend(
                  color: fin.warning,
                  label: l10n.recurringSubscriptions,
                  cents: summary.subscriptionsMonthlyCents,
                ),
              if (summary.autoInvestMonthlyCents > 0)
                _SummaryLegend(
                  color: fin.positive,
                  label: l10n.recurringAutoPac,
                  cents: summary.autoInvestMonthlyCents,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryLegend extends StatelessWidget {
  const _SummaryLegend({
    required this.color,
    required this.label,
    required this.cents,
  });

  final Color color;
  final String label;
  final int cents;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LegendDot(color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '$label · ${context.moneyRounded(cents)}',
            style: context.text.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _RuleCard extends ConsumerWidget {
  const _RuleCard({required this.rule, required this.data});

  final RecurringRule rule;
  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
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
                        if (rule.isShared) l10n.recurringShared,
                        if (rule.isPaused)
                          l10n.recurringPaused
                        else if (next != null)
                          l10n.recurringNext(Dates.relativeInline(next)),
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
                    context.money(rule.amountCents),
                    style: context.text.titleSmall,
                  ),
                  if (rule.frequency != Frequency.monthly)
                    Text(
                      l10n.recurringPerMonth(
                        context.moneyRounded(rule.monthlyEquivalentCents),
                      ),
                      style: context.text.labelSmall,
                    ),
                ],
              ),
              if (editable)
                IconButton(
                  tooltip: rule.isPaused
                      ? l10n.recurringResume
                      : l10n.recurringPause,
                  onPressed: () {
                    Haptics.selection();
                    ref
                        .read(financeRepositoryProvider)
                        .saveRecurring(rule.copyWith(isPaused: !rule.isPaused));
                  },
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
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.recurringRequired);
      return;
    }
    if (_kind == RecurringKind.transfer &&
        (_toAccountId == null || _toAccountId == _accountId)) {
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.recurringDifferentTarget);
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
    final l10n = context.l10n;
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final sources = data.writableAccounts;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: _isEdit ? l10n.recurringEdit : l10n.recurringNew,
            subtitle: l10n.recurringEditHint,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<RecurringKind>(
                    segments: [
                      ButtonSegment(
                        value: RecurringKind.expense,
                        label: Text(RecurringKind.expense.label),
                        icon: const AppIcon(AppIcons.duoReceipt, size: 18),
                      ),
                      ButtonSegment(
                        value: RecurringKind.transfer,
                        label: Text(RecurringKind.transfer.label),
                        icon: const Icon(AppIcons.swap),
                      ),
                    ],
                    selected: {_kind},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) {
                      Haptics.selection();
                      setState(() => _kind = s.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _title,
                    decoration: InputDecoration(
                      labelText: l10n.commonTitle,
                      hintText: l10n.recurringTitleHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  EuroField(
                    label: l10n.recurringAmount,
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
                          onSelected: (_) {
                            Haptics.selection();
                            setState(() => _frequency = f);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_frequency != Frequency.weekly)
                    DayOfMonthField(
                      label: l10n.recurringDay,
                      value: _day,
                      onChanged: (d) => setState(() => _day = d),
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(AppIcons.playCircle),
                    title: Text(l10n.recurringFromMonth(Dates.month(_start))),
                    subtitle: Text(l10n.recurringFirstMonth),
                    onTap: () async {
                      final picked = await pickMonth(context, initial: _start);
                      if (picked != null) setState(() => _start = picked);
                    },
                  ),
                  Text(
                    _kind == RecurringKind.transfer
                        ? l10n.recurringFromAccount
                        : l10n.recurringChargedAccount,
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
                                ? '${a.name} · ${l10n.commonOurs}'
                                : '${a.name} · ${data.nameOf(a.ownerId)}',
                          ),
                          selected: _accountId == a.id,
                          onSelected: (_) {
                            Haptics.selection();
                            setState(() => _accountId = a.id);
                          },
                        ),
                    ],
                  ),
                  if (_kind == RecurringKind.transfer) ...[
                    const SizedBox(height: 12),
                    Text(l10n.recurringToAccount, style: context.text.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final a in data.activeAccounts.where(
                          (a) => a.id != _accountId,
                        ))
                          ChoiceChip(
                            avatar: AppIcon(
                              a.type.icon,
                              size: 16,
                              color: accountColor(context, a, data),
                            ),
                            label: Text(
                              a.isJoint
                                  ? '${a.name} · ${l10n.commonOurs}'
                                  : '${a.name} · ${data.nameOf(a.ownerId)}',
                            ),
                            selected: _toAccountId == a.id,
                            onSelected: (_) {
                              Haptics.selection();
                              setState(() => _toAccountId = a.id);
                            },
                          ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    Text(l10n.commonMacroarea, style: context.text.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final m in Macroarea.values)
                          ChoiceChip(
                            avatar: AppIcon(
                              m.icon,
                              size: 16,
                              color: m.colorFor(Theme.of(context).brightness),
                            ),
                            label: Text(m.shortLabel),
                            selected: _category == m,
                            onSelected: (_) {
                              Haptics.selection();
                              setState(() => _category = m);
                            },
                          ),
                      ],
                    ),
                    if (data.isPaired)
                      AppSwitchTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.recurringCoupleExpense),
                        subtitle: Text(
                          l10n.recurringSplitAs(
                            data.splitModeLabel(data.couple.splitMode),
                          ),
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
                      title: Text(l10n.recurringFixed),
                      subtitle: Text(l10n.recurringFixedHint),
                      value: _fixed,
                      onChanged: (v) => setState(() => _fixed = v),
                    ),
                  ],
                  AppSwitchTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.recurringAutoPost),
                    value: _autoPost,
                    onChanged: (v) => setState(() => _autoPost = v),
                  ),
                  Text(
                    l10n.recurringReminder(_reminder),
                    style: context.text.labelLarge,
                  ),
                  Slider(
                    value: _reminder.toDouble(),
                    max: 14,
                    divisions: 14,
                    label: '$_reminder',
                    onChanged: (v) {
                      final next = v.round();
                      if (next != _reminder) {
                        Haptics.selection();
                        setState(() => _reminder = next);
                      }
                    },
                  ),
                  if (_isEdit)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: context.colors.error,
                      ),
                      onPressed: () async {
                        final ok = await confirmAction(
                          context,
                          title: l10n.recurringDeleteConfirm,
                          message: l10n.recurringDeleteMessage,
                          destructive: true,
                          confirmLabel: l10n.commonDelete,
                        );
                        if (!ok) return;
                        await ref
                            .read(financeRepositoryProvider)
                            .deleteRecurring(widget.rule!);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: const Icon(AppIcons.delete),
                      label: Text(l10n.recurringDelete),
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
                child: Text(l10n.commonSave),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
