import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../domain/goal_math.dart';
import 'goal_form_sheet.dart';
import 'what_if_screen.dart';

/// Dettaglio obiettivo: anello di avanzamento, versamenti e simulatore.
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FinanceDataBuilder(
      builder: (context, data) {
        final goal = data.goals.where((g) => g.id == goalId).firstOrNull;
        if (goal == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: AppIcons.duoLock,
              title: 'Obiettivo non disponibile',
              message: 'Potrebbe essere stato eliminato o essere privato.',
            ),
          );
        }
        return _GoalDetail(goal: goal, data: data);
      },
    );
  }
}

class _GoalDetail extends ConsumerWidget {
  const _GoalDetail({required this.goal, required this.data});

  final Goal goal;
  final FinanceData data;

  bool get _canEdit =>
      goal.isCouple ||
      goal.ownerId == data.me.id ||
      data.mode != DataMode.cloud;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = data.savedFor(goal);
    final progress = GoalMath.progress(goal, saved);
    final monthly = GoalMath.plannedMonthly(goal, saved, now: data.today);
    final requiredMonthly = GoalMath.requiredMonthly(
      goal,
      saved,
      now: data.today,
    );
    final projected = GoalMath.projectedDate(
      goal,
      saved,
      monthly,
      now: data.today,
    );
    final contributions = data.contributionsFor(goal);
    final color = goalColor(goal);

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: [
          if (_canEdit)
            IconButton(
              tooltip: 'Modifica',
              icon: const Icon(AppIcons.edit),
              onPressed: () => showGoalForm(context, goal: goal),
            ),
          if (_canEdit)
            IconButton(
              tooltip: 'Elimina',
              icon: const Icon(AppIcons.delete),
              onPressed: () async {
                final ok = await confirmAction(
                  context,
                  title: 'Eliminare l\'obiettivo?',
                  message: 'I versamenti restano nello storico dei conti.',
                  confirmLabel: 'Elimina',
                  destructive: true,
                );
                if (!ok) return;
                await ref.read(financeRepositoryProvider).deleteGoal(goal);
                if (context.mounted) context.pop();
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          HeroCard(
            child: Column(
              children: [
                ProgressRing(
                  value: progress,
                  size: 170,
                  stroke: 16,
                  color: color,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        AppIcons.goal(
                          goal.iconKey,
                          fallbackKey: goal.kind.iconKey,
                        ),
                        size: 40,
                        color: BadgeTint.foreground(context, color),
                      ),
                      const SizedBox(height: 2),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 1100),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Text(
                          Money.percent(value),
                          style: context.text.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                MoneyText(
                  saved,
                  countUp: true,
                  style: context.text.headlineMedium,
                ),
                Text(
                  'di ${Money.format(goal.targetCents)} · mancano ${Money.formatRounded(GoalMath.remaining(goal, saved))}',
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 16),
                if (_canEdit && !goal.isCompleted)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _showMoveMoney(context, ref),
                          icon: const Icon(AppIcons.add),
                          label: const Text('Versa'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: saved > 0
                              ? () =>
                                    _showMoveMoney(context, ref, withdraw: true)
                              : null,
                          icon: const Icon(AppIcons.minus),
                          label: const Text('Preleva'),
                        ),
                      ),
                    ],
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
                  icon: AppIcons.category,
                  value: Text(
                    goal.isCouple
                        ? 'Di coppia'
                        : 'Personale di ${data.nameOf(goal.ownerId)}',
                  ),
                ),
                InfoRow(
                  label: 'Scadenza',
                  icon: AppIcons.duoCalendar,
                  value: Text(
                    '${Dates.month(goal.targetDate)} (${Dates.countdown(goal.targetDate)})',
                  ),
                ),
                InfoRow(
                  label: 'Quota pianificata',
                  icon: AppIcons.repeat,
                  value: Text('${Money.formatRounded(monthly)}/mese'),
                ),
                InfoRow(
                  label: 'Quota necessaria',
                  icon: AppIcons.duoCalculator,
                  value: Text('${Money.formatRounded(requiredMonthly)}/mese'),
                ),
                InfoRow(
                  label: 'Arrivo stimato',
                  icon: AppIcons.flag,
                  value: Text(
                    goal.isCompleted
                        ? 'Raggiunto'
                        : (projected == null ? '—' : Dates.month(projected)),
                  ),
                ),
              ],
            ),
          ),
          if (!goal.isCompleted) ...[
            const SectionHeader('Simulatore What-If'),
            WhatIfPanel(goal: goal, data: data),
          ],
          SectionHeader('Versamenti (${contributions.length})'),
          AppCard(
            padding: const EdgeInsets.all(8),
            child: contributions.isEmpty
                ? const EmptyState(
                    icon: AppIcons.duoSavings,
                    title: 'Nessun versamento',
                    compact: true,
                  )
                : Column(
                    children: [
                      for (final t in contributions.take(40))
                        TransactionTile(
                          tx: t,
                          data: data,
                          onTap: () => context.push('/transactions/${t.id}'),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          if (goal.initialSavedCents > 0)
            Text(
              'Include ${Money.format(goal.initialSavedCents)} già accantonati alla creazione.',
              style: context.text.labelSmall,
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  Future<void> _showMoveMoney(
    BuildContext context,
    WidgetRef ref, {
    bool withdraw = false,
  }) async {
    final accounts = data.writableAccounts
        .where((a) => a.type.isCashLike)
        .toList();
    var amount = 0;
    String? accountId = accounts.firstOrNull?.id;
    final confirmed = await showAppSheet<bool>(
      context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  withdraw
                      ? 'Preleva da ${goal.name}'
                      : 'Versa su ${goal.name}',
                  style: context.text.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  withdraw ? 'Il denaro torna disponibile sul conto scelto.' : 'Il denaro viene accantonato nel salvadanaio e sottratto alla liquidità del conto.',
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 14),
                EuroField(
                  label: 'Importo',
                  autofocus: true,
                  onChanged: (c) => amount = c ?? 0,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final a in accounts)
                      ChoiceChip(
                        label: Text(a.isJoint ? '${a.name} · Nostro' : a.name),
                        selected: a.id == accountId,
                        onSelected: (_) => setState(() => accountId = a.id),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(withdraw ? 'Preleva' : 'Versa'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed != true || amount <= 0 || accountId == null) return;
    await ref
        .read(transactionServiceProvider)
        .moveGoalMoney(
          data: data,
          goal: goal,
          amountCents: amount,
          accountId: accountId!,
          withdraw: withdraw,
        );
    final reached =
        !withdraw && data.savedFor(goal) + amount >= goal.targetCents;
    if (!context.mounted) return;
    if (reached) {
      await showCelebration(
        context,
        title: 'Obiettivo raggiunto!',
        message:
            '"${goal.name}" è completo: ${Money.format(goal.targetCents)} messi da parte. Che soddisfazione!',
        icon: AppIcons.duoTrophy,
        tint: goalColor(goal),
      );
    } else {
      showSnack(
        context,
        withdraw ? 'Prelievo registrato' : 'Versamento registrato',
        icon: withdraw ? AppIcons.arrowUpRight : AppIcons.savings,
      );
    }
  }
}
