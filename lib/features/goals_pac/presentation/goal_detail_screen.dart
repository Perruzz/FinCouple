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
import '../../../core/utils/haptics.dart';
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
            body: EmptyState(
              icon: AppIcons.duoLock,
              title: context.l10n.goalUnavailable,
              message: context.l10n.goalUnavailableHint,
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
          const PrivacyEyeButton(),
          if (_canEdit)
            IconButton(
              tooltip: context.l10n.commonEdit,
              icon: const Icon(AppIcons.edit),
              onPressed: () => showGoalForm(context, goal: goal),
            ),
          if (_canEdit)
            IconButton(
              tooltip: context.l10n.commonDelete,
              icon: const Icon(AppIcons.delete),
              onPressed: () async {
                final ok = await confirmAction(
                  context,
                  title: context.l10n.goalDeleteConfirm,
                  message: context.l10n.goalDeleteMessage,
                  confirmLabel: context.l10n.commonDelete,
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
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: MoneyText(
                    saved,
                    countUp: true,
                    style: context.text.headlineMedium,
                  ),
                ),
                Text(
                  context.l10n.goalOfMissing(
                    context.money(goal.targetCents),
                    context.moneyRounded(GoalMath.remaining(goal, saved)),
                  ),
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 16),
                // Un obiettivo raggiunto si può ancora prelevare (es. per
                // pagare l'auto): sparisce solo il pulsante "Versa".
                if (_canEdit)
                  Row(
                    children: [
                      if (!goal.isCompleted) ...[
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _showMoveMoney(context, ref),
                            child: FittedIconLabel(
                              icon: AppIcons.add,
                              label: context.l10n.goalDeposit,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: OutlinedButton(
                          onPressed: saved > 0
                              ? () =>
                                    _showMoveMoney(context, ref, withdraw: true)
                              : null,
                          child: FittedIconLabel(
                            icon: AppIcons.minus,
                            label: context.l10n.goalWithdraw,
                          ),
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
                  label: context.l10n.txType,
                  icon: AppIcons.category,
                  value: Text(
                    goal.isCouple
                        ? context.l10n.goalsCouple
                        : context.l10n.goalPersonalOf(data.nameOf(goal.ownerId)),
                  ),
                ),
                InfoRow(
                  label: context.l10n.goalDeadline,
                  icon: AppIcons.duoCalendar,
                  value: Text(
                    '${Dates.month(goal.targetDate)} (${Dates.countdown(goal.targetDate)})',
                  ),
                ),
                InfoRow(
                  label: context.l10n.goalPlannedMonthly,
                  icon: AppIcons.repeat,
                  value: Text(
                    context.l10n.recurringPerMonth(context.moneyRounded(monthly)),
                  ),
                ),
                InfoRow(
                  label: context.l10n.goalRequiredMonthly,
                  icon: AppIcons.duoCalculator,
                  value: Text(
                    context.l10n.recurringPerMonth(
                      context.moneyRounded(requiredMonthly),
                    ),
                  ),
                ),
                InfoRow(
                  label: context.l10n.goalProjected,
                  icon: AppIcons.flag,
                  value: Text(
                    goal.isCompleted
                        ? context.l10n.goalHealthCompleted
                        : (projected == null ? '—' : Dates.month(projected)),
                  ),
                ),
              ],
            ),
          ),
          if (!goal.isCompleted) ...[
            SectionHeader(context.l10n.whatIfTitle),
            WhatIfPanel(goal: goal, data: data),
          ],
          SectionHeader(context.l10n.goalContributions(contributions.length)),
          AppCard(
            padding: const EdgeInsets.all(8),
            child: contributions.isEmpty
                ? EmptyState(
                    icon: AppIcons.duoSavings,
                    title: context.l10n.goalNoContributions,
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
              context.l10n.goalInitialIncluded(
                context.money(goal.initialSavedCents),
              ),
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
    final l10n = context.l10n;
    final saved = data.savedFor(goal);
    final remaining = GoalMath.remaining(goal, saved);
    final planned = GoalMath.plannedMonthly(goal, saved, now: data.today);
    var amount = 0;
    var presetEpoch = 0;
    String? accountId = accounts.firstOrNull?.id;
    final confirmed = await showAppSheet<bool>(
      context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SheetHeader(
                  title: withdraw
                      ? l10n.goalWithdrawFrom(goal.name)
                      : l10n.goalDepositTo(goal.name),
                  subtitle: withdraw
                      ? l10n.goalWithdrawHint(context.money(saved))
                      : l10n.goalDepositHint,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EuroField(
                        key: ValueKey('goal-move-$presetEpoch'),
                        label: l10n.commonAmount,
                        initialCents: amount > 0 ? amount : null,
                        autofocus: presetEpoch == 0,
                        onChanged: (c) => amount = c ?? 0,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (!withdraw && planned > 0)
                            ActionChip(
                              label: Text(
                                '${l10n.goalPlannedMonthly}: ${context.moneyRounded(planned)}',
                              ),
                              onPressed: () {
                                Haptics.selection();
                                setState(() {
                                  amount = planned;
                                  presetEpoch++;
                                });
                              },
                            ),
                          if (!withdraw &&
                              remaining > 0 &&
                              remaining != planned)
                            ActionChip(
                              label: Text(
                                '${l10n.goalRemaining}: ${context.moneyRounded(remaining)}',
                              ),
                              onPressed: () {
                                Haptics.selection();
                                setState(() {
                                  amount = remaining;
                                  presetEpoch++;
                                });
                              },
                            ),
                          if (withdraw && saved > 0)
                            ActionChip(
                              label: Text(
                                '${l10n.goalWithdrawAll} (${context.money(saved)})',
                              ),
                              onPressed: () {
                                Haptics.selection();
                                setState(() {
                                  amount = saved;
                                  presetEpoch++;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in accounts)
                            ChoiceChip(
                              label: Text(
                                a.isJoint
                                    ? '${a.name} · ${l10n.commonOurs}'
                                    : a.name,
                              ),
                              selected: a.id == accountId,
                              onSelected: (_) {
                                Haptics.selection();
                                setState(() => accountId = a.id);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            if (amount <= 0) {
                              Haptics.error();
                              showSnack(
                                context,
                                l10n.txErrorAmount,
                                icon: AppIcons.info,
                              );
                              return;
                            }
                            Navigator.pop(context, true);
                          },
                          child: Text(
                            withdraw ? l10n.goalWithdraw : l10n.goalDeposit,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed != true || amount <= 0 || accountId == null) return;
    // Non si preleva più di quanto accantonato: il salvadanaio non va in negativo.
    if (withdraw && amount > saved) {
      if (context.mounted) {
        showSnack(
          context,
          l10n.goalWithdrawTooMuch(context.money(saved)),
          icon: AppIcons.warning,
        );
      }
      return;
    }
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
        title: l10n.goalReachedTitle,
        message: l10n.goalReachedMessage(
          goal.name,
          context.money(goal.targetCents),
        ),
        icon: AppIcons.duoTrophy,
        tint: goalColor(goal),
      );
    } else {
      showSnack(
        context,
        withdraw ? l10n.goalWithdrawDone : l10n.goalDepositDone,
        icon: withdraw ? AppIcons.arrowUpRight : AppIcons.savings,
      );
    }
  }
}
