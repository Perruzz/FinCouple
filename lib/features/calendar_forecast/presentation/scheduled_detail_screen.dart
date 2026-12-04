import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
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
      appBar: AppBar(
        title: Text(context.l10n.eventScheduled),
        actions: const [PrivacyEyeButton()],
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final s = data.scheduled
              .where((e) => e.id == scheduledId)
              .firstOrNull;
          if (s == null) {
            return EmptyState(
              icon: AppIcons.duoArchive,
              title: context.l10n.scheduledUnavailable,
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
                icon: s.isUncertain ? AppIcons.help : null,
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
                    ? context.l10n.scheduledInMonth(Dates.month(s.dueDate))
                    : Dates.full(s.dueDate),
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  s.isUncertain
                      ? (context.amountsHidden
                            ? Money.masked
                            : '${context.moneyRounded(s.optimisticCents)} – ${context.moneyRounded(s.prudentialCents)}')
                      : context.money(s.amountCents),
                  style: context.text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              StatusPill(
                s.status == ScheduledStatus.planned
                    ? (days < 0
                          ? context.l10n.scheduledPastDate
                          : Dates.countdown(s.dueDate))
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
                label: context.l10n.txType,
                icon: AppIcons.filters,
                value: Text(
                  s.isUncertain
                      ? context.l10n.scheduledUncertainAmount
                      : context.l10n.scheduledFixedAmount,
                ),
              ),
              if (s.isUncertain)
                InfoRow(
                  label: context.l10n.scheduledPrudent,
                  icon: AppIcons.shield,
                  value: Text(context.money(s.prudentialCents)),
                ),
              InfoRow(
                label: context.l10n.txFilterAccount,
                icon: AppIcons.duoWallet,
                value: Text(
                  s.accountId == null
                      ? context.l10n.scheduledToDecide
                      : data.accountLabel(s.accountId),
                ),
              ),
              InfoRow(
                label: context.l10n.scheduledPaidBy,
                icon: AppIcons.users,
                value: Text(
                  s.isShared
                      ? '${context.l10n.scopeCouple} · ${data.splitModeLabel(s.splitMode ?? data.couple.splitMode)}'
                      : data.nameOf(s.ownerId),
                ),
              ),
              InfoRow(
                label: context.l10n.homeReminders,
                icon: AppIcons.bell,
                value: Text(context.l10n.scheduledDaysBefore(s.reminderDaysBefore)),
              ),
              if (s.note != null)
                InfoRow(
                  label: context.l10n.txNoteLabel,
                  icon: AppIcons.notes,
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
                  title: context.l10n.scheduledRecordedTitle,
                  message: diff <= 0
                      ? context.l10n.scheduledUnderEstimate(
                          context.moneyRounded(-diff),
                        )
                      : context.l10n.scheduledOverEstimate(
                          context.moneyRounded(diff),
                        ),
                  icon: diff <= 0 ? AppIcons.duoTarget : AppIcons.duoReceipt,
                );
              }
            },
            icon: const Icon(AppIcons.checkCircle),
            label: Text(
              s.isUncertain
                  ? context.l10n.scheduledConvert
                  : context.l10n.scheduledMarkPaid,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      showScheduledExpenseSheet(context, expense: s),
                  child: FittedIconLabel(
                    icon: AppIcons.edit,
                    label: context.l10n.commonEdit,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final ok = await confirmAction(
                      context,
                      title: context.l10n.scheduledCancelConfirm,
                      message: context.l10n.scheduledCancelMessage,
                    );
                    if (!ok) return;
                    await repo.saveScheduled(
                      s.copyWith(status: ScheduledStatus.cancelled),
                    );
                    if (context.mounted) context.pop();
                  },
                  child: FittedIconLabel(
                    icon: AppIcons.eventCancelled,
                    label: context.l10n.scheduledCancel,
                  ),
                ),
              ),
            ],
          ),
        ] else if (s.status == ScheduledStatus.cancelled)
          // Una spesa annullata per errore torna nelle previsioni.
          OutlinedButton.icon(
            onPressed: () => repo.saveScheduled(
              s.copyWith(status: ScheduledStatus.planned),
            ),
            icon: const Icon(AppIcons.restart),
            label: Text(context.l10n.scheduledRestore),
          )
        else if (converted != null)
          AppCard(
            onTap: () => context.push('/transactions/${converted.id}'),
            child: Row(
              children: [
                const AppIcon(AppIcons.duoReceipt),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.l10n.scheduledRecordedOn(
                      Dates.dayYear(converted.occurredOn),
                      context.money(converted.amountCents),
                    ),
                  ),
                ),
                const Icon(AppIcons.chevronRight),
              ],
            ),
          ),
        const SizedBox(height: 10),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          onPressed: () async {
            final ok = await confirmAction(
              context,
              title: context.l10n.scheduledDeleteConfirm,
              message: context.l10n.scheduledDeleteMessage,
              destructive: true,
              confirmLabel: context.l10n.commonDelete,
            );
            if (!ok) return;
            await repo.deleteScheduled(s);
            if (context.mounted) context.pop();
          },
          icon: const Icon(AppIcons.delete),
          label: Text(context.l10n.commonDelete),
        ),
      ],
    );
  }
}
