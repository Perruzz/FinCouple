import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/amount_keypad.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../application/salary_service.dart';
import '../domain/salary_engine.dart';

/// Card prioritaria in cima alla Home nel giorno di stipendio: conferma in
/// un tocco l'importo atteso oppure modificalo.
class SalaryConfirmCard extends ConsumerWidget {
  const SalaryConfirmCard({super.key, required this.occurrence});

  final SalaryOccurrence occurrence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final o = occurrence;
    final fin = context.fin;
    final waiting = o.daysWaiting(data.today);
    final title = o.partner.id == data.me.id
        ? l10n.salaryDayTitle
        : l10n.salaryDayTitleOf(o.partner.displayName);

    return AppCard(
      padding: const EdgeInsets.all(14),
      border: Border.all(
        color: fin.positive.withValues(alpha: 0.45),
        width: 1.4,
      ),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          fin.positive.withValues(alpha: 0.14),
          context.colors.surface.withValues(alpha: 0),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (o.partner.id == data.me.id)
                IconBadge(icon: AppIcons.duoCash, tint: fin.positive, size: 36)
              else
                PartnerAvatar(partner: o.partner, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.text.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${o.income.label} · ${data.accountLabel(o.income.accountId)}',
                      style: context.text.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () {
                  Haptics.selection();
                  ref.read(salarySnoozeProvider.notifier).snooze(o.key);
                },
                child: Text(l10n.salaryLater),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MoneyText(
                o.expectedCents,
                style: context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (waiting > 0)
                StatusPill(
                  l10n.salaryWaiting(waiting),
                  color: fin.warning,
                  icon: AppIcons.pending,
                ),
            ],
          ),
          if (o.extras.isNotEmpty || o.isAnticipated) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (o.extras.isNotEmpty)
                  l10n.salaryExtrasIncluded(
                    o.extras.map((e) => e.label).join(' + '),
                  ),
                if (o.isAnticipated)
                  l10n.salaryAnticipated(Dates.day(o.creditDate)),
              ].join(' · '),
              style: context.text.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton(
                  onPressed: () => confirmSalary(
                    context,
                    ref,
                    occurrence: o,
                    data: data,
                    amountCents: o.expectedCents,
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  // L'etichetta si riduce sugli schermi stretti (320 pt).
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(AppIcons.check, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          l10n.salaryConfirmAmount(
                            context.money(o.expectedCents),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: () => showSalaryConfirmSheet(context, o),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l10n.commonEdit),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Conferma (o segna come non arrivato) e mostra lo snackbar con "Annulla".
Future<void> confirmSalary(
  BuildContext context,
  WidgetRef ref, {
  required SalaryOccurrence occurrence,
  required FinanceData data,
  required int amountCents,
  String? accountId,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final service = ref.read(salaryServiceProvider);
  final result = await service.confirm(
    occurrence,
    data: data,
    amountCents: amountCents,
    accountId: accountId,
  );
  await Haptics.success();
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          amountCents > 0 ? l10n.salaryConfirmed : l10n.salaryMarkedMissing,
        ),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () => service.undo(result),
        ),
      ),
    );
}

/// Foglio di conferma con modifica libera dell'importo e del conto.
Future<void> showSalaryConfirmSheet(
  BuildContext context,
  SalaryOccurrence occurrence,
) => showAppSheet<void>(
  context,
  expand: true,
  builder: (_) => _SalaryConfirmSheet(occurrence: occurrence),
);

class _SalaryConfirmSheet extends ConsumerStatefulWidget {
  const _SalaryConfirmSheet({required this.occurrence});

  final SalaryOccurrence occurrence;

  @override
  ConsumerState<_SalaryConfirmSheet> createState() =>
      _SalaryConfirmSheetState();
}

class _SalaryConfirmSheetState extends ConsumerState<_SalaryConfirmSheet> {
  late AmountInput _amount = AmountInput.fromCents(
    widget.occurrence.expectedCents,
  );
  late String? _accountId = widget.occurrence.income.accountId;
  bool _saving = false;
  bool _touched = false;

  static bool _compact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 700;

  void _press(String key) {
    setState(() {
      // Al primo tasto si riparte da zero: si digita l'importo reale.
      if (!_touched && key != AmountInput.backspace && key != ',') {
        _amount = AmountInput.empty;
      }
      _touched = true;
      _amount = _amount.press(key);
    });
  }

  Future<void> _confirm(FinanceData data, {bool missing = false}) async {
    final l10n = context.l10n;
    if (!missing && _accountId == null) {
      showSnack(context, l10n.salaryErrorAccount, icon: AppIcons.info);
      return;
    }
    if (missing) {
      final ok = await confirmAction(
        context,
        title: l10n.salaryNotReceivedConfirm,
        message: l10n.salaryNotReceivedMessage,
        confirmLabel: l10n.salaryNotReceived,
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    await confirmSalary(
      context,
      ref,
      occurrence: widget.occurrence,
      data: data,
      amountCents: missing ? 0 : _amount.cents,
      accountId: _accountId,
    );
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 240, child: LoadingView());
    final l10n = context.l10n;
    final o = widget.occurrence;
    final delta = _amount.cents - o.expectedCents;
    final accounts = data.writableAccounts
        .where((a) => !a.type.isLiability)
        .toList();
    final compact = _compact(context);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: l10n.salarySheetTitle(Dates.monthName(o.month)),
            subtitle: '${o.income.label} · ${o.partner.displayName}',
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 4 : 10),
            child: Column(
              children: [
                Text(
                  l10n.salaryAmountLabel,
                  style: context.text.labelMedium?.copyWith(
                    color: context.fin.textSecondary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${L10n.isEnglish ? '€' : '€ '}${_amount.display}',
                      style: context.text.displaySmall?.copyWith(
                        color: context.fin.positive,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (delta != 0)
                  Text(
                    l10n.salaryDelta(context.money(delta, showSign: true)),
                    style: context.text.labelMedium?.copyWith(
                      color: delta > 0
                          ? context.fin.positive
                          : context.fin.negative,
                    ),
                  ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.salaryDeltaHint, style: context.text.bodySmall),
                  const SizedBox(height: 10),
                  InfoRow(
                    label: l10n.salaryExpected,
                    value: MoneyText(o.expectedCents),
                  ),
                  InfoRow(
                    label: l10n.commonDate,
                    value: Text(l10n.salaryCreditDate(Dates.day(o.creditDate))),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.salaryAccountLabel,
                    style: context.text.labelLarge?.copyWith(
                      color: context.fin.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final a in accounts)
                        ChoiceChip(
                          avatar: AppIcon(a.type.icon, size: 18),
                          label: Text(data.accountLabel(a.id)),
                          selected: _accountId == a.id,
                          onSelected: (_) {
                            Haptics.selection();
                            setState(() => _accountId = a.id);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () => _confirm(data, missing: true),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.error,
                    ),
                    icon: const Icon(AppIcons.close),
                    label: Text(l10n.salaryNotReceived),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: _saving
                ? SizedBox(
                    height: 180,
                    child: LoadingView(message: l10n.commonSaving),
                  )
                : AmountKeypad(
                    onKey: _press,
                    onClear: () => setState(() {
                      _touched = true;
                      _amount = AmountInput.empty;
                    }),
                    submitEnabled: _amount.cents > 0,
                    onSubmit: () => _confirm(data),
                    keyHeight: compact ? 40 : 48,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Elenco delle card di conferma (vuoto se non c'è nulla da confermare).
class PendingSalaries extends ConsumerWidget {
  const PendingSalaries({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingSalariesProvider);
    if (pending.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final o in pending)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SalaryConfirmCard(
              key: ValueKey('salary-${o.key}'),
              occurrence: o,
            ),
          ),
      ],
    );
  }
}
