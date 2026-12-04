import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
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
import '../../salary/domain/salary_engine.dart';

/// Stipendi ed entrate versionati: un aumento crea una nuova versione dalla
/// data scelta, i mesi passati restano invariati.
class IncomesSettingsScreen extends ConsumerWidget {
  const IncomesSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settingsIncomes),
        actions: const [PrivacyEyeButton()],
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              for (final p in data.partners) ...[
                SectionHeader(
                  p.displayName,
                  leading: PartnerAvatar(partner: p, size: 30, ring: false),
                  action: _canEdit(data, p.id) ? context.l10n.commonAdd : null,
                  onAction: () => showIncomeForm(context, partnerId: p.id),
                ),
                _PartnerIncomes(data: data, partnerId: p.id),
              ],
            ],
          );
        },
      ),
    );
  }

  static bool _canEdit(FinanceData data, String partnerId) =>
      data.mode != DataMode.cloud || partnerId == data.me.id;
}

class _PartnerIncomes extends StatelessWidget {
  const _PartnerIncomes({required this.data, required this.partnerId});

  final FinanceData data;
  final String partnerId;

  @override
  Widget build(BuildContext context) {
    final bySeries = groupBy(
      data.incomesOf(partnerId),
      (Income i) => i.seriesId,
    );
    if (bySeries.isEmpty) {
      return Text(context.l10n.incomesNone, style: context.text.bodySmall);
    }
    final canEdit = IncomesSettingsScreen._canEdit(data, partnerId);
    return Column(
      children: [
        for (final versions in bySeries.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SeriesCard(
              versions: versions.sorted(
                (a, b) => b.validFrom.compareTo(a.validFrom),
              ),
              canEdit: canEdit,
              data: data,
            ),
          ),
      ],
    );
  }
}

class _SeriesCard extends ConsumerWidget {
  const _SeriesCard({
    required this.versions,
    required this.canEdit,
    required this.data,
  });

  final List<Income> versions;
  final bool canEdit;
  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current =
        versions.firstWhereOrNull((v) => v.isValidOn(data.today)) ??
        versions.first;
    // Serie interrotta (es. cambio lavoro): resta nello storico ma non vale più.
    final ended =
        current.validTo != null && current.validTo!.isBefore(data.today);
    return AppCard(
      onTap: canEdit
          ? () => showIncomeForm(
              context,
              partnerId: current.partnerId,
              income: current,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                current.kind == IncomeKind.salary
                    ? AppIcons.work
                    : AppIcons.chartUp,
                color: context.colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(current.label, style: context.text.titleSmall),
              ),
              Text(
                context.money(current.amountCents),
                style: context.text.titleMedium?.copyWith(
                  decoration: ended ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (current.kind == IncomeKind.salary && !ended)
            _MonthStatus(data: data, income: current),
          Text(
            [
              if (ended) l10n.incomesEndedOn(Dates.dayYear(current.validTo!)),
              l10n.incomesPayDay(current.payDay),
              if (current.hasThirteenth) l10n.incomesThirteenthShort,
              if (current.hasFourteenth) l10n.incomesFourteenthShort,
              if (current.accountId != null)
                data.accountLabel(current.accountId),
              current.autoPost ? l10n.incomesAutoPost : l10n.incomesManualPost,
            ].join(' · '),
            style: context.text.bodySmall,
          ),
          if (versions.length > 1) ...[
            const Divider(height: 22),
            Text(l10n.incomesHistory, style: context.text.labelLarge),
            for (final v in versions)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        v.validTo != null
                            ? l10n.incomesValidRange(
                                Dates.dayYear(v.validFrom),
                                Dates.dayYear(v.validTo!),
                              )
                            : l10n.incomesValidFrom(Dates.dayYear(v.validFrom)),
                        style: context.text.bodySmall,
                      ),
                    ),
                    Text(
                      context.money(v.amountCents),
                      style: context.text.labelLarge,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Stato dello stipendio del mese: confermato (con l'importo reale), non
/// arrivato o ancora da confermare.
class _MonthStatus extends StatelessWidget {
  const _MonthStatus({required this.data, required this.income});

  final FinanceData data;
  final Income income;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final partner = data.partnerById(income.partnerId);
    if (partner == null || income.accountId == null) {
      return const SizedBox.shrink();
    }
    final o = SalaryEngine(data).currentMonth(partner, income.seriesId);
    if (o == null || data.today.isBefore(o.creditDate)) {
      return const SizedBox.shrink();
    }
    final c = o.confirmation;
    final (label, color, icon) = c == null
        ? (l10n.salaryPendingBadge, context.fin.warning, AppIcons.pending)
        : c.isReceived
        ? (
            '${l10n.salaryConfirmedBadge} · ${context.money(c.amountCents)}',
            context.fin.positive,
            AppIcons.checkCircle,
          )
        : (l10n.salaryMissingBadge, context.fin.negative, AppIcons.close);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: StatusPill(
          l10n.salaryMonthStatus(Dates.monthName(o.month), label),
          color: color,
          icon: icon,
        ),
      ),
    );
  }
}

/// Form entrata: in modifica chiede da quando vale il nuovo importo.
Future<void> showIncomeForm(
  BuildContext context, {
  required String partnerId,
  Income? income,
}) {
  return showAppSheet<void>(
    context,
    expand: true,
    builder: (_) => _IncomeForm(partnerId: partnerId, income: income),
  );
}

class _IncomeForm extends ConsumerStatefulWidget {
  const _IncomeForm({required this.partnerId, this.income});

  final String partnerId;
  final Income? income;

  @override
  ConsumerState<_IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends ConsumerState<_IncomeForm> {
  late final TextEditingController _label = TextEditingController(
    text: widget.income?.label ?? IncomeKind.salary.label,
  );
  late IncomeKind _kind = widget.income?.kind ?? IncomeKind.salary;
  late int _amount = widget.income?.amountCents ?? 0;
  late int _payDay = widget.income?.payDay ?? 27;
  late bool _thirteenth = widget.income?.hasThirteenth ?? true;
  late bool _fourteenth = widget.income?.hasFourteenth ?? false;
  late bool _amortize = widget.income?.amortizeExtras ?? true;
  late bool _autoPost = widget.income?.autoPost ?? true;
  late String? _accountId = widget.income?.accountId;
  late DateTime _effective = Dates.startOfMonth(
    Dates.addMonths(Dates.today(), 1, preferredDay: 1),
  );

  bool get _isEdit => widget.income != null;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _save(FinanceData data) async {
    if (_amount <= 0) {
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.incomesAmountRequired);
      return;
    }
    final repo = ref.read(financeRepositoryProvider);
    final now = DateTime.now();
    final base = widget.income;
    final draft = Income(
      id: base?.id ?? Ids.newId(),
      coupleId: data.couple.id,
      partnerId: widget.partnerId,
      seriesId: base?.seriesId ?? Ids.newId(),
      label: _label.text.trim().isEmpty
          ? TxKind.income.label
          : _label.text.trim(),
      kind: _kind,
      amountCents: _amount,
      payDay: _payDay,
      accountId: _accountId,
      hasThirteenth: _thirteenth,
      thirteenthMonth: 12,
      hasFourteenth: _fourteenth,
      fourteenthMonth: 7,
      amortizeExtras: _amortize,
      autoPost: _autoPost,
      validFrom: base?.validFrom ?? Dates.startOfMonth(Dates.today()),
      validTo: base?.validTo,
      createdAt: base?.createdAt ?? now,
      updatedAt: now,
    );
    if (base == null) {
      await repo.saveIncome(draft);
    } else {
      await repo.reviseIncome(base, draft, _effective);
    }
    await Haptics.success();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final accounts = data
        .accountsOf(widget.partnerId)
        .where((a) => a.type.isCashLike)
        .toList();
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: _isEdit ? l10n.incomesEdit : l10n.incomesNew,
            subtitle: data.nameOf(widget.partnerId),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<IncomeKind>(
                    segments: [
                      for (final k in IncomeKind.values)
                        ButtonSegment(value: k, label: Text(k.label)),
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
                    controller: _label,
                    decoration: InputDecoration(
                      labelText: l10n.commonDescription,
                    ),
                  ),
                  const SizedBox(height: 12),
                  EuroField(
                    label: _kind == IncomeKind.variable
                        ? l10n.incomesVariableAverage
                        : l10n.incomesNetMonthly,
                    initialCents: _amount,
                    onChanged: (c) => _amount = c ?? 0,
                  ),
                  const SizedBox(height: 12),
                  DayOfMonthField(
                    label: l10n.incomesPayDayLabel,
                    value: _payDay,
                    onChanged: (d) => setState(() => _payDay = d),
                  ),
                  if (_kind == IncomeKind.salary) ...[
                    AppSwitchTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.incomesThirteenth),
                      value: _thirteenth,
                      onChanged: (v) => setState(() => _thirteenth = v),
                    ),
                    AppSwitchTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.incomesFourteenth),
                      value: _fourteenth,
                      onChanged: (v) => setState(() => _fourteenth = v),
                    ),
                    AppSwitchTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.incomesAmortize),
                      subtitle: Text(l10n.incomesAmortizeHint),
                      value: _amortize,
                      onChanged: (v) => setState(() => _amortize = v),
                    ),
                  ],
                  AppSwitchTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.incomesAutoPostToggle),
                    value: _autoPost,
                    onChanged: (v) => setState(() => _autoPost = v),
                  ),
                  Text(l10n.incomesAccount, style: context.text.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in accounts)
                          ChoiceChip(
                            label: Text(a.name),
                            selected: _accountId == a.id,
                            onSelected: (_) {
                              Haptics.selection();
                              setState(() => _accountId = a.id);
                            },
                          ),
                      ],
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 16),
                      MutedBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.incomesEffectiveTitle,
                              style: context.text.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.incomesEffectiveHint,
                              style: context.text.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            ActionChip(
                              avatar: const AppIcon(
                                AppIcons.duoCalendar,
                                size: 18,
                              ),
                            label: Text(Dates.month(_effective)),
                            onPressed: () async {
                              final picked = await pickMonth(
                                context,
                                initial: _effective,
                              );
                              if (picked != null) {
                                setState(() => _effective = picked);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: context.colors.error,
                      ),
                      onPressed: () async {
                        final ok = await confirmAction(
                          context,
                          title: l10n.incomesStopConfirm,
                          message: l10n.incomesStopMessage,
                          confirmLabel: l10n.incomesStopAction,
                        );
                        if (!ok) return;
                        final repo = ref.read(financeRepositoryProvider);
                        final income = widget.income!;
                        final yesterday = Dates.addDays(Dates.today(), -1);
                        if (income.validFrom.isAfter(yesterday)) {
                          // Versione mai entrata in vigore: si elimina.
                          await repo.deleteIncome(income);
                        } else {
                          await repo.saveIncome(
                            income.copyWith(validTo: yesterday),
                          );
                        }
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: const Icon(AppIcons.stopCircle),
                      label: Text(l10n.incomesStop),
                    ),
                  ],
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
