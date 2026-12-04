import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../application/transaction_service.dart';
import 'quick_add_sheet.dart';

/// Dettaglio di un movimento con quote, conto, scontrino e azioni.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.txDetailTitle),
        actions: const [PrivacyEyeButton()],
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final tx = data.transactions
              .where((t) => t.id == transactionId)
              .firstOrNull;
          if (tx == null) {
            return EmptyState(
              icon: AppIcons.duoArchive,
              title: context.l10n.txUnavailable,
              message: context.l10n.txUnavailableHint,
            );
          }
          return _Body(tx: tx, data: data);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.tx, required this.data});

  final FinTransaction tx;
  final FinanceData data;

  bool get _editable =>
      (tx.kind == TxKind.expense ||
          tx.kind == TxKind.income ||
          tx.kind == TxKind.transfer) &&
      (data.mode != DataMode.cloud ||
          data.writableAccounts.any((a) => a.id == tx.accountId));

  /// Stessa regola della lista: in cloud si eliminano solo i propri
  /// movimenti o quelli dei conti su cui si può scrivere.
  bool get _deletable =>
      data.mode != DataMode.cloud ||
      tx.partnerId == data.me.id ||
      data.writableAccounts.any((a) => a.id == tx.accountId);

  /// Regola di ripartizione con la percentuale congelata nel movimento
  /// (non quella attuale degli stipendi).
  String _splitLabel() {
    final mode = tx.splitMode ?? SplitMode.equal;
    if ((mode == SplitMode.proportional || mode == SplitMode.custom) &&
        tx.amountCents > 0) {
      final bp = (tx.shareACents * SplitCalculator.fullBp / tx.amountCents)
          .round();
      return '${mode.label} ${SplitCalculator.ratioLabel(bp)}';
    }
    return data.splitModeLabel(mode);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payer = data.partnerById(tx.partnerId);
    final receipt = tx.receiptId == null
        ? null
        : data.receipts.where((r) => r.id == tx.receiptId).firstOrNull;
    final rule = tx.recurringId == null
        ? null
        : data.allRecurring.where((r) => r.id == tx.recurringId).firstOrNull;
    final goal = data.goalById(tx.goalId);
    final holding = data.holdingById(tx.holdingId);
    final isNeutralMove =
        tx.kind == TxKind.transfer || tx.kind == TxKind.settlement;
    final sign = switch (tx.kind) {
      TxKind.income ||
      TxKind.goalWithdrawal ||
      TxKind.adjustment ||
      TxKind.transfer ||
      TxKind.settlement => 1,
      _ => -1,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        HeroCard(
          child: Column(
            children: [
              MacroareaIcon(
                macroarea: tx.macroarea,
                size: 60,
                icon: tx.isBuy
                    ? AppIcons.buy
                    : tx.isSell
                    ? AppIcons.sell
                    : (tx.kind == TxKind.expense
                          ? null
                          : AppIcons.swapVertical),
              ),
              const SizedBox(height: 12),
              Text(
                tx.title,
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                tx.isTrade
                    ? (tx.isBuy
                          ? context.l10n.txKindBuy
                          : context.l10n.txKindSell)
                    : tx.kind.label,
                style: context.text.bodyMedium?.copyWith(
                  color: context.fin.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: MoneyText(
                  isNeutralMove ? tx.amountCents.abs() : sign * tx.amountCents,
                  showSign: !isNeutralMove,
                  style: context.text.displaySmall,
                  countUp: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                label: context.l10n.commonDate,
                icon: AppIcons.duoCalendar,
                value: Text(Dates.full(tx.occurredOn)),
              ),
              InfoRow(
                label: tx.kind == TxKind.income
                    ? context.l10n.txIntoAccount
                    : context.l10n.txFilterAccount,
                icon: AppIcons.duoWallet,
                value: Text(data.accountLabel(tx.accountId)),
              ),
              if (tx.kind.hasTarget)
                InfoRow(
                  label: context.l10n.txTo,
                  icon: AppIcons.arrowUpRight,
                  value: Text(
                    tx.toAccountId == null
                        ? context.l10n.txPartnerAccount
                        : data.accountLabel(tx.toAccountId),
                  ),
                ),
              InfoRow(
                label: tx.kind == TxKind.income
                    ? context.l10n.txReceivedBy
                    : context.l10n.txPaidBy,
                icon: AppIcons.user,
                value: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PartnerAvatar(partner: payer, size: 22, ring: false),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        payer?.displayName ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (tx.macroarea != null)
                InfoRow(
                  label: context.l10n.commonMacroarea,
                  icon: tx.macroarea!.icon,
                  value: Text(
                    tx.subcategory == null
                        ? tx.macroarea!.label
                        : '${tx.macroarea!.shortLabel} · ${Macroarea.subcategoryLabel(tx.subcategory!)}',
                  ),
                ),
              if (tx.kind == TxKind.expense)
                InfoRow(
                  label: context.l10n.txType,
                  icon: AppIcons.pin,
                  value: Text(
                    tx.isFixed
                        ? context.l10n.recurringFixed
                        : context.l10n.txVariableExpense,
                  ),
                ),
              if (tx.note != null)
                InfoRow(
                  label: context.l10n.txNoteLabel,
                  icon: AppIcons.notes,
                  value: Text(tx.note!),
                ),
            ],
          ),
        ),
        if (tx.isShared) ...[
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.txCoupleExpenseWith(_splitLabel()),
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.txSharesFrozen,
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 12),
                for (final p in data.partners)
                  InfoRow(
                    label: p.displayName,
                    value: MoneyText(
                      p.role == PartnerRole.a ? tx.shareACents : tx.shareBCents,
                      animate: false,
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (receipt != null ||
            rule != null ||
            goal != null ||
            holding != null ||
            tx.scheduledId != null) ...[
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                if (receipt != null)
                  ListTile(
                    leading: const AppIcon(AppIcons.duoReceipt),
                    title: Text(context.l10n.txReceiptAttached),
                    subtitle: Text(
                      receipt.warrantyExpiresOn == null
                          ? receipt.displayTitle
                          : context.l10n.txWarrantyUntil(
                              Dates.dayYear(receipt.warrantyExpiresOn!),
                            ),
                    ),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/receipts/${receipt.id}'),
                  ),
                if (rule != null)
                  ListTile(
                    leading: const AppIcon(AppIcons.duoRecurring),
                    title: Text(context.l10n.txFromRecurring),
                    subtitle: Text('${rule.title} · ${rule.frequency.label}'),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/settings/recurring'),
                  ),
                if (goal != null)
                  ListTile(
                    leading: IconBadge(
                      icon: AppIcons.goal(
                        goal.iconKey,
                        fallbackKey: goal.kind.iconKey,
                      ),
                      tint: goalColor(goal),
                      size: 36,
                    ),
                    title: Text(goal.name),
                    subtitle: Text(context.l10n.txLinkedGoal),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/goals/${goal.id}'),
                  ),
                if (tx.scheduledId != null)
                  ListTile(
                    leading: const Icon(AppIcons.eventDone),
                    title: Text(context.l10n.txFromScheduled),
                  ),
                if (holding != null)
                  ListTile(
                    leading: IconBadge(icon: holding.type.icon, size: 36),
                    title: Text(holding.name),
                    subtitle: Text(
                      context.l10n.tradeNote(
                        context.amountsHidden
                            ? Money.maskedShort
                            : Money.quantity((tx.quantity ?? 0).abs()),
                        context.unitPrice(
                          (tx.quantity ?? 0) == 0
                              ? 0
                              : tx.amountCents.abs() /
                                    100 /
                                    (tx.quantity!.abs() *
                                        holding.type.priceFactor),
                          'EUR',
                        ),
                      ),
                    ),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/accounts/${holding.accountId}'),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            if (_editable)
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => showQuickAdd(
                    context,
                    initial: TransactionDraft.fromTransaction(tx),
                  ),
                  child: FittedIconLabel(
                    icon: AppIcons.edit,
                    label: context.l10n.commonEdit,
                  ),
                ),
              ),
            if (_editable && !tx.isTrade) ...[
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showQuickAdd(
                    context,
                    initial: TransactionDraft.duplicateOf(tx),
                  ),
                  child: FittedIconLabel(
                    icon: AppIcons.copy,
                    label: context.l10n.txDuplicate,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (_deletable) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.error,
              ),
              onPressed: () async {
                final ok = await confirmAction(
                  context,
                  title: context.l10n.txDeleteConfirm,
                  message: tx.scheduledId != null
                      ? context.l10n.txDeleteScheduledMessage
                      : context.l10n.txDeleteMessage,
                  confirmLabel: context.l10n.commonDelete,
                  destructive: true,
                );
                if (!ok || !context.mounted) return;
                await ref
                    .read(transactionServiceProvider)
                    .delete(tx, data: data);
                if (context.mounted) {
                  context.pop();
                  showSnack(context, context.l10n.txDeleted);
                }
              },
              child: FittedIconLabel(
                icon: AppIcons.delete,
                label: context.l10n.commonDelete,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
