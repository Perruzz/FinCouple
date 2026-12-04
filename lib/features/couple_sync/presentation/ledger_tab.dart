import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import '../application/ledger_providers.dart';
import '../domain/ledger_engine.dart';

/// Ledger di coppia: chi deve cosa e "Salda il conto".
class LedgerTab extends ConsumerWidget {
  const LedgerTab({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    final jointFunding = ref.watch(jointFundingProvider);
    if (ledger == null) return const LoadingView();
    if (!data.isPaired) {
      return EmptyState(
        icon: AppIcons.duoEnvelope,
        actionIcon: AppIcons.qrCode,
        title: context.l10n.ledgerNotPaired,
        message: context.l10n.ledgerNotPairedHint,
        actionLabel: context.l10n.ledgerShowCode,
        onAction: () => context.push('/couple/invite'),
      );
    }
    final fin = context.fin;
    final totalPaid = ledger.paidByAThisMonth + ledger.paidByBThisMonth;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final centerIcon = AppIcon(
      ledger.isSettled ? AppIcons.duoHeart : AppIcons.forward,
      color: context.colors.primary,
      size: 30,
    );
    final confettiBadge = IconBadge(
      icon: AppIcons.duoConfetti,
      tint: fin.positive,
      size: 52,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        HeroCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PartnerAvatar(
                    partner: ledger.debtor ?? ledger.partnerA,
                    size: 54,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: reduceMotion
                        ? centerIcon
                        : centerIcon
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .moveX(
                                begin: -3,
                                end: 3,
                                duration: 900.ms,
                                curve: Curves.easeInOut,
                              ),
                  ),
                  PartnerAvatar(
                    partner: ledger.creditor ?? ledger.partnerB,
                    size: 54,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                ledger.isSettled
                    ? context.l10n.ledgerSettled
                    : context.l10n.ledgerOwes(
                        ledger.debtor!.displayName,
                        ledger.creditor!.displayName,
                      ),
                style: context.text.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              if (ledger.isSettled)
                reduceMotion
                    ? confettiBadge
                    : confettiBadge.animate().scale(
                        begin: const Offset(0.6, 0.6),
                        duration: 600.ms,
                        curve: Curves.elasticOut,
                      )
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: MoneyText(
                    ledger.amount,
                    countUp: true,
                    style: context.text.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: ledger.isSettled
                      ? null
                      : () => showSettleSheet(context, data, ledger),
                  icon: const AppIcon(AppIcons.duoHandshake, size: 20),
                  label: Text(context.l10n.ledgerSettleUp),
                ),
              ),
              if (ledger.lastSettlement != null) ...[
                const SizedBox(height: 8),
                Text(
                  context.l10n.ledgerLastSettlement(
                    Dates.relative(ledger.lastSettlement!.occurredOn),
                    context.money(ledger.lastSettlement!.amountCents),
                  ),
                  style: context.text.labelSmall?.copyWith(
                    color: fin.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (jointFunding != null) ...[
          const SizedBox(height: 16),
          _JointFundingCard(data: data, plan: jointFunding),
        ],
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.ledgerMonthShared(Dates.monthName(data.today)),
                style: context.text.titleSmall,
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: MoneyText(
                  ledger.sharedThisMonth,
                  style: context.text.headlineSmall,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedBar(
                segments: [
                  (ledger.paidByAThisMonth.toDouble(), fin.partnerA),
                  (ledger.paidByBThisMonth.toDouble(), fin.partnerB),
                  ((ledger.sharedThisMonth - totalPaid).toDouble(), fin.joint),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _Legend(
                    color: fin.partnerA,
                    label: context.l10n.ledgerPaidBy(
                      ledger.partnerA!.displayName,
                    ),
                    cents: ledger.paidByAThisMonth,
                  ),
                  _Legend(
                    color: fin.partnerB,
                    label: context.l10n.ledgerPaidBy(
                      ledger.partnerB!.displayName,
                    ),
                    cents: ledger.paidByBThisMonth,
                  ),
                  _Legend(
                    color: fin.joint,
                    label: context.l10n.ledgerFromJoint,
                    cents: ledger.sharedThisMonth - totalPaid,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeader(context.l10n.incomesHistory),
        if (ledger.items.isEmpty)
          EmptyState(
            icon: AppIcons.duoHandshake,
            title: context.l10n.ledgerEmpty,
            compact: true,
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (i, item) in ledger.items.take(60).indexed) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 68, endIndent: 16),
                  _LedgerRow(item: item, data: data),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _JointFundingCard extends StatelessWidget {
  const _JointFundingCard({required this.data, required this.plan});

  final FinanceData data;
  final JointFundingPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fin = context.fin;
    final myRemaining = plan.remainingFor(data.me.id);
    final mySource = data
        .accountsOf(data.me.id)
        .where((a) => a.type.isCashLike && !a.isArchived)
        .firstOrNull;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: AppIcons.duoHouse,
                tint: fin.joint,
                size: 38,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.jointFundingTitle,
                      style: context.text.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.jointFundingSubtitle(plan.primaryJointAccount.name),
                      style: context.text.labelSmall?.copyWith(
                        color: fin.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.jointFundingMonthlyNeed,
                  style: context.text.labelMedium?.copyWith(
                    color: fin.textSecondary,
                  ),
                ),
              ),
              MoneyText(
                plan.monthlyNeeded,
                decimals: false,
                style: context.text.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final (partner, color) in [
            (plan.partnerA, fin.partnerA),
            (plan.partnerB, fin.partnerB),
          ])
            _PartnerFundingRow(
              partner: partner,
              color: color,
              paid: plan.transferredFor(partner.id),
              target: plan.targetFor(partner.id),
              remaining: plan.remainingFor(partner.id),
              progress: plan.progressFor(partner.id),
            ),
          if (plan.allCovered) ...[
            const SizedBox(height: 6),
            MutedBox(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  AppIcon(AppIcons.checkCircle, size: 18, color: fin.positive),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.jointFundingAllCovered,
                      style: context.text.labelMedium?.copyWith(
                        color: fin.positive,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (myRemaining > 0) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: () {
                  Haptics.light();
                  showQuickAdd(
                    context,
                    initial: TransactionDraft(
                      kind: TxKind.transfer,
                      amountCents: myRemaining,
                      accountId: mySource?.id,
                      toAccountId: plan.primaryJointAccount.id,
                      merchant: l10n.jointFundingTitle,
                    ),
                  );
                },
                child: FittedIconLabel(
                  icon: AppIcons.swap,
                  label: l10n.jointFundingTransferCta(
                    context.moneyRounded(myRemaining),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PartnerFundingRow extends StatelessWidget {
  const _PartnerFundingRow({
    required this.partner,
    required this.color,
    required this.paid,
    required this.target,
    required this.remaining,
    required this.progress,
  });

  final Partner partner;
  final Color color;
  final int paid;
  final int target;
  final int remaining;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fin = context.fin;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PartnerAvatar(partner: partner, size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  partner.displayName,
                  style: context.text.labelLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                l10n.jointFundingOfTarget(
                  context.moneyRounded(paid),
                  context.moneyRounded(target),
                ),
                style: context.text.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedProgressBar(
            value: progress,
            color: remaining == 0 ? fin.positive : color,
            height: 6,
          ),
          const SizedBox(height: 4),
          Text(
            remaining == 0
                ? l10n.jointFundingDone
                : l10n.jointFundingRemaining(context.moneyRounded(remaining)),
            style: context.text.labelSmall?.copyWith(
              color: remaining == 0 ? fin.positive : fin.textSecondary,
              fontWeight: remaining == 0 ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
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
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.item, required this.data});

  final LedgerItem item;
  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final payer = data.partnerById(item.payerId);
    final isSettlement = item.type == LedgerItemType.settlement;
    final other = payer?.id == data.partnerA?.id
        ? data.partnerB
        : data.partnerA;
    final share = item.deltaA.abs();
    final payerName = payer?.displayName ?? context.l10n.commonPartner;
    final otherName = other?.displayName ?? context.l10n.commonPartner;
    return ListTile(
      onTap: () {
        Haptics.light();
        context.push('/transactions/${item.tx.id}');
      },
      leading: MacroareaIcon(
        macroarea: item.tx.macroarea,
        icon: isSettlement ? AppIcons.duoHandshake : null,
        size: 40,
      ),
      title: Text(item.tx.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        isSettlement
            ? context.l10n.ledgerItemSettled(
                payerName,
                Dates.relative(item.tx.occurredOn),
              )
            : '${context.l10n.ledgerPaidBy(payerName)} · ${Dates.relative(item.tx.occurredOn)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            context.money(item.tx.amountCents),
            style: context.text.titleSmall,
          ),
          if (!isSettlement)
            Text(
              context.l10n.txPartnerShare(otherName, context.money(share)),
              style: context.text.labelSmall?.copyWith(
                color: context.fin.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Bottom sheet "Salda il conto": registra il bonifico di pareggio.
Future<void> showSettleSheet(
  BuildContext context,
  FinanceData data,
  LedgerSummary ledger,
) {
  return showAppSheet<void>(
    context,
    builder: (_) => _SettleSheet(data: data, ledger: ledger),
  );
}

class _SettleSheet extends ConsumerStatefulWidget {
  const _SettleSheet({required this.data, required this.ledger});

  final FinanceData data;
  final LedgerSummary ledger;

  @override
  ConsumerState<_SettleSheet> createState() => _SettleSheetState();
}

class _SettleSheetState extends ConsumerState<_SettleSheet> {
  late int _amount = widget.ledger.amount;
  String? _from;
  String? _to;
  bool _saving = false;

  Partner get _debtor => widget.ledger.debtor!;
  Partner get _creditor => widget.ledger.creditor!;

  List<Account> get _fromAccounts => widget.data
      .accountsOf(_debtor.id)
      .where((a) => a.type.isCashLike)
      .toList();
  List<Account> get _toAccounts => widget.data
      .accountsOf(_creditor.id)
      .where((a) => a.type.isCashLike)
      .toList();

  @override
  void initState() {
    super.initState();
    _from = _fromAccounts.firstOrNull?.id;
    _to = _toAccounts.firstOrNull?.id;
  }

  Future<void> _save() async {
    if (_from == null || _amount <= 0) {
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.ledgerChooseAccount);
      return;
    }
    setState(() => _saving = true);
    await ref
        .read(transactionServiceProvider)
        .settle(
          data: widget.data,
          debtorId: _debtor.id,
          amountCents: _amount,
          fromAccountId: _from!,
          toAccountId: _to,
        );
    if (!mounted) return;
    final settled = _amount >= widget.ledger.amount;
    if (settled) {
      await showCelebration(
        context,
        title: context.l10n.ledgerEvenTitle,
        message: context.l10n.ledgerEvenMessage,
        icon: AppIcons.duoHandshake,
        tint: context.fin.positive,
      );
    } else {
      showSnack(context, context.l10n.ledgerPartialDone);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final canWriteFrom =
        widget.data.writableAccounts.any((a) => a.id == _from) ||
        _fromAccounts.isEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: context.l10n.ledgerSettleUp,
              subtitle: context.l10n.ledgerSendsTransfer(
                _debtor.displayName,
                _creditor.displayName,
              ),
            ),
            EuroField(
              label: context.l10n.commonAmount,
              initialCents: _amount,
              onChanged: (c) => setState(() => _amount = c ?? 0),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.ledgerFromAccountOf(_debtor.displayName),
              style: context.text.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in _fromAccounts)
                  ChoiceChip(
                    label: Text(a.name),
                    selected: _from == a.id,
                    onSelected: (_) {
                      Haptics.selection();
                      setState(() => _from = a.id);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              context.l10n.ledgerToAccountOf(_creditor.displayName),
              style: context.text.labelLarge,
            ),
            const SizedBox(height: 8),
            if (_toAccounts.isEmpty)
              Text(
                context.l10n.ledgerCreditorPrivate(_creditor.displayName),
                style: context.text.bodySmall,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in _toAccounts)
                    ChoiceChip(
                      label: Text(a.name),
                      selected: _to == a.id,
                      onSelected: (_) {
                        Haptics.selection();
                        setState(() => _to = a.id);
                      },
                    ),
                ],
              ),
            if (!canWriteFrom) ...[
              const SizedBox(height: 12),
              MutedBox(
                child: Text(
                  context.l10n.ledgerOnlyDebtor(_debtor.displayName),
                  style: context.text.bodySmall,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving || !canWriteFrom ? null : _save,
                child: Text(
                  _saving
                      ? context.l10n.ledgerRecording
                      : context.l10n.ledgerRecordTransfer(
                          context.money(_amount),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
