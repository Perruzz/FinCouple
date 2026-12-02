import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import 'scheduled_expense_sheet.dart';

/// Dettaglio di una spesa programmata con conversione nella spesa reale.
class ScheduledDetailScreen extends ConsumerWidget {
  const ScheduledDetailScreen({super.key, required this.scheduledId});

  final String scheduledId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spesa programmata')),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final s = data.scheduled
              .where((e) => e.id == scheduledId)
              .firstOrNull;
          if (s == null) {
            return const EmptyState(
              emoji: '📭',
              title: 'Spesa non disponibile',
            );
          }
          return _Body(expense: s, data: data);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.expense, required this.data});

  final ScheduledExpense expense;
  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = expense;
    final days = Dates.daysBetween(data.today, s.dueDate);
    final converted = s.status == ScheduledStatus.converted
        ? data.transactionById(s.convertedTransactionId)
        : null;
    final repo = ref.read(financeRepositoryProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        HeroCard(
          child: Column(
            children: [
              MacroareaIcon(
                macroarea: s.macroarea,
                size: 58,
                icon: s.isUncertain ? Icons.help_outline_rounded : null,
              ),
              const SizedBox(height: 10),
              Text(
                s.title,
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                s.periodEnd != null
                    ? 'Nel mese di ${Dates.month(s.dueDate)}'
                    : Dates.full(s.dueDate),
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                s.isUncertain
                    ? '${Money.formatRounded(s.optimisticCents)} – ${Money.formatRounded(s.prudentialCents)}'
                    : Money.format(s.amountCents),
                style: context.text.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              StatusPill(
                s.status == ScheduledStatus.planned
                    ? (days < 0 ? 'Data passata' : Dates.countdown(s.dueDate))
                    : s.status.label,
                color: s.status == ScheduledStatus.converted
                    ? context.fin.positive
                    : (days < 0 ? context.fin.negative : context.fin.warning),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                label: 'Tipo',
                icon: Icons.tune_rounded,
                value: Text(
                  s.isUncertain ? 'Importo da definire' : 'Importo certo',
                ),
              ),
              if (s.isUncertain)
                InfoRow(
                  label: 'Stima prudenziale',
                  icon: Icons.shield_rounded,
                  value: Text(Money.format(s.prudentialCents)),
                ),
              InfoRow(
                label: 'Conto',
                icon: Icons.account_balance_wallet_rounded,
                value: Text(
                  s.accountId == null
                      ? 'Da decidere'
                      : data.accountLabel(s.accountId),
                ),
              ),
              InfoRow(
                label: 'A carico di',
                icon: Icons.people_alt_rounded,
                value: Text(
                  s.isShared
                      ? 'Coppia · ${data.splitModeLabel(s.splitMode ?? data.couple.splitMode)}'
                      : data.nameOf(s.ownerId),
                ),
              ),
              InfoRow(
                label: 'Promemoria',
                icon: Icons.notifications_active_rounded,
                value: Text('${s.reminderDaysBefore} giorni prima'),
              ),
              if (s.note != null)
                InfoRow(
                  label: 'Note',
                  icon: Icons.notes_rounded,
                  value: Text(s.note!),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (s.isPlanned) ...[
          FilledButton.icon(
            onPressed: () async {
              final tx = await showQuickAdd(
                context,
                convertFrom: s,
                initial: TransactionDraft(
                  amountCents: s.midpointCents,
                  accountId: s.accountId,
                  date: s.dueDate.isAfter(data.today) ? data.today : s.dueDate,
                  category: s.macroarea,
                  merchant: s.title,
                  isShared: s.isShared,
                  splitMode: s.splitMode ?? data.couple.splitMode,
                ),
              );
              if (tx != null && context.mounted) {
                final diff = s.isUncertain
                    ? tx.amountCents - s.prudentialCents
                    : tx.amountCents - s.amountCents;
                await showCelebration(
                  context,
                  title: 'Spesa registrata',
                  message: diff <= 0
                      ? 'Hai speso ${Money.formatRounded(-diff)} in meno della stima prudenziale. 👏'
                      : 'Hai superato la stima di ${Money.formatRounded(diff)}: il budget è già aggiornato.',
                  emoji: diff <= 0 ? '🎯' : '🧾',
                );
              }
            },
            icon: const Icon(Icons.check_circle_rounded),
            label: Text(
              s.isUncertain
                  ? 'Converti la stima nella spesa reale'
                  : 'Registra come pagata',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      showScheduledExpenseSheet(context, expense: s),
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Modifica'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await confirmAction(
                      context,
                      title: 'Annullare la spesa?',
                      message: 'Non verrà più considerata nelle previsioni.',
                    );
                    if (!ok) return;
                    await repo.saveScheduled(
                      s.copyWith(status: ScheduledStatus.cancelled),
                    );
                    if (context.mounted) context.pop();
                  },
                  icon: const Icon(Icons.event_busy_rounded),
                  label: const Text('Annulla'),
                ),
              ),
            ],
          ),
        ] else if (converted != null)
          AppCard(
            onTap: () => context.push('/transactions/${converted.id}'),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Registrata il ${Dates.dayYear(converted.occurredOn)} per ${Money.format(converted.amountCents)}',
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        const SizedBox(height: 10),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          onPressed: () async {
            final ok = await confirmAction(
              context,
              title: 'Eliminare definitivamente?',
              message: 'La spesa programmata verrà rimossa.',
              destructive: true,
              confirmLabel: 'Elimina',
            );
            if (!ok) return;
            await repo.deleteScheduled(s);
            if (context.mounted) context.pop();
          },
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('Elimina'),
        ),
      ],
    );
  }
}
