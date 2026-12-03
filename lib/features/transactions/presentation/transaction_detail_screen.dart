import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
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
      appBar: AppBar(title: const Text('Dettaglio movimento')),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final tx = data.transactions
              .where((t) => t.id == transactionId)
              .firstOrNull;
          if (tx == null) {
            return const EmptyState(
              icon: AppIcons.duoArchive,
              title: 'Movimento non disponibile',
              message: 'Potrebbe essere stato eliminato o non è visibile.',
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
    final sign = switch (tx.kind) {
      TxKind.income || TxKind.goalWithdrawal || TxKind.adjustment => 1,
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
                icon: tx.kind == TxKind.expense ? null : AppIcons.swapVertical,
              ),
              const SizedBox(height: 12),
              Text(
                tx.title,
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                tx.kind.label,
                style: context.text.bodyMedium?.copyWith(
                  color: context.fin.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              MoneyText(
                sign * tx.amountCents,
                showSign: true,
                style: context.text.displaySmall,
                countUp: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                label: 'Data',
                icon: AppIcons.duoCalendar,
                value: Text(Dates.full(tx.occurredOn)),
              ),
              InfoRow(
                label: tx.kind == TxKind.income ? 'Su conto' : 'Conto',
                icon: AppIcons.duoWallet,
                value: Text(data.accountLabel(tx.accountId)),
              ),
              if (tx.kind.hasTarget)
                InfoRow(
                  label: 'Verso',
                  icon: AppIcons.arrowUpRight,
                  value: Text(
                    tx.toAccountId == null
                        ? 'Conto del partner'
                        : data.accountLabel(tx.toAccountId),
                  ),
                ),
              InfoRow(
                label: tx.kind == TxKind.income ? 'Ricevuto da' : 'Pagato da',
                icon: AppIcons.user,
                value: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PartnerAvatar(partner: payer, size: 22, ring: false),
                    const SizedBox(width: 6),
                    Text(payer?.displayName ?? '—'),
                  ],
                ),
              ),
              if (tx.macroarea != null)
                InfoRow(
                  label: 'Macroarea',
                  icon: tx.macroarea!.icon,
                  value: Text(
                    tx.subcategory == null
                        ? tx.macroarea!.label
                        : '${tx.macroarea!.shortLabel} · ${tx.subcategory}',
                  ),
                ),
              if (tx.kind == TxKind.expense)
                InfoRow(
                  label: 'Tipo',
                  icon: AppIcons.pin,
                  value: Text(tx.isFixed ? 'Spesa fissa' : 'Spesa variabile'),
                ),
              if (tx.note != null)
                InfoRow(
                  label: 'Nota',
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
                  'Spesa di coppia · ${data.splitModeLabel(tx.splitMode ?? SplitMode.equal)}',
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Le quote sono congelate al momento della spesa.',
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
            tx.scheduledId != null) ...[
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                if (receipt != null)
                  ListTile(
                    leading: const Icon(AppIcons.duoReceipt),
                    title: const Text('Scontrino allegato'),
                    subtitle: Text(
                      receipt.warrantyExpiresOn == null
                          ? receipt.displayTitle
                          : 'Garanzia fino al ${Dates.dayYear(receipt.warrantyExpiresOn!)}',
                    ),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/receipts/${receipt.id}'),
                  ),
                if (rule != null)
                  ListTile(
                    leading: const Icon(AppIcons.duoRecurring),
                    title: const Text('Generato da una spesa ricorrente'),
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
                    subtitle: const Text('Obiettivo collegato'),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/goals/${goal.id}'),
                  ),
                if (tx.scheduledId != null)
                  const ListTile(
                    leading: Icon(AppIcons.eventDone),
                    title: Text('Convertita da una spesa programmata'),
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
                child: FilledButton.tonalIcon(
                  onPressed: () => showQuickAdd(
                    context,
                    initial: TransactionDraft.fromTransaction(tx),
                  ),
                  icon: const Icon(AppIcons.edit),
                  label: const Text('Modifica'),
                ),
              ),
            if (_editable) const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                onPressed: () async {
                  final ok = await confirmAction(
                    context,
                    title: 'Eliminare il movimento?',
                    message: 'Il saldo dei conti e il bilancio di coppia verranno ricalcolati.',
                    confirmLabel: 'Elimina',
                    destructive: true,
                  );
                  if (!ok || !context.mounted) return;
                  await ref.read(transactionServiceProvider).delete(tx);
                  if (context.mounted) {
                    context.pop();
                    showSnack(context, 'Movimento eliminato');
                  }
                },
                icon: const Icon(AppIcons.delete),
                label: const Text('Elimina'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
