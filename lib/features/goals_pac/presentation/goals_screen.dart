import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../application/budget_providers.dart';
import '../domain/goal_math.dart';
import 'goal_form_sheet.dart';
import 'widgets/budget_breakdown_card.dart';

/// Obiettivi, reverse budgeting e capacità PAC.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-goals',
        onPressed: () => showGoalForm(context),
        icon: const Icon(AppIcons.flag),
        label: Text(context.l10n.goalsFab),
      ),
      body: FinanceDataBuilder(
        builder: (context, data) => _GoalsBody(data: data),
      ),
    );
  }
}

class _GoalsBody extends ConsumerWidget {
  const _GoalsBody({required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(selectedBudgetScopeProvider);
    final effective = scope == BudgetScope.partner && data.other == null
        ? BudgetScope.me
        : scope;
    final budget = ref.watch(budgetProvider(effective));
    final active = data.goals.where((g) => !g.isCompleted).toList();
    final completed = data.goals.where((g) => g.isCompleted).toList();
    final couple = active.where((g) => g.isCouple).toList();
    final mine = active.where((g) => g.ownerId == data.me.id).toList();
    final partner = active
        .where((g) => g.ownerId != null && g.ownerId != data.me.id)
        .toList();
    final totalSaved = data.goals.fold<int>(0, (s, g) => s + data.savedFor(g));

    return RefreshIndicator(
      onRefresh: () => ref.read(syncControllerProvider.notifier).syncNow(),
      edgeOffset: 72,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Text(context.l10n.goalsTitle),
            actions: [
              const PrivacyEyeButton(),
              IconButton(
                tooltip: context.l10n.netWorthTitle,
                icon: const AppIcon(AppIcons.duoBank),
                onPressed: () => context.push('/net-worth'),
              ),
              IconButton(
                tooltip: context.l10n.whatIfTitle,
                icon: const Icon(AppIcons.filters),
                onPressed: () => context.push('/goals/simulator'),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
            sliver: SliverList.list(
              children: [
                ScopeSwitcher(
                  data: data,
                  value: effective,
                  onChanged: (s) =>
                      ref.read(selectedBudgetScopeProvider.notifier).select(s),
                ),
                const SizedBox(height: 14),
                if (budget != null)
                  BudgetBreakdownCard(budget: budget).entrance(0),
                const SizedBox(height: 14),
                AppCard(
                  onTap: () => context.push('/goals/simulator'),
                  child: Row(
                    children: [
                      IconBadge(
                        icon: AppIcons.duoWhatIf,
                        tint: context.colors.tertiary,
                        size: 42,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.whatIfTitle,
                              style: context.text.titleSmall,
                            ),
                            Text(
                              context.l10n.whatIfTeaser(
                                context.moneyRounded(15000),
                              ),
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(AppIcons.chevronRight),
                    ],
                  ),
                ).entrance(1),
                const SizedBox(height: 18),
                MutedBox(
                  child: Row(
                    children: [
                      const AppIcon(AppIcons.duoSavings),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.l10n.goalsInPots,
                          style: context.text.titleSmall,
                        ),
                      ),
                      MoneyText(totalSaved, style: context.text.titleMedium),
                    ],
                  ),
                ),
                if (data.goals.isEmpty)
                  EmptyState(
                    icon: AppIcons.duoTarget,
                    title: context.l10n.goalsEmptyTitle,
                    message: context.l10n.goalsEmptyLong,
                    actionLabel: context.l10n.goalsCreate,
                    onAction: () => showGoalForm(context),
                  ),
                if (couple.isNotEmpty) ...[
                  SectionHeader(context.l10n.goalsCouple),
                  for (final (i, g) in couple.indexed)
                    GoalCard(goal: g, data: data).entrance(i),
                ],
                if (mine.isNotEmpty) ...[
                  SectionHeader(
                    context.l10n.goalsPersonalOf(data.me.displayName),
                  ),
                  for (final (i, g) in mine.indexed)
                    GoalCard(goal: g, data: data).entrance(i),
                ],
                if (partner.isNotEmpty) ...[
                  SectionHeader(
                    context.l10n.accountsOf(
                      data.other?.displayName ?? context.l10n.commonPartner,
                    ),
                  ),
                  for (final (i, g) in partner.indexed)
                    GoalCard(goal: g, data: data).entrance(i),
                ],
                if (completed.isNotEmpty) ...[
                  SectionHeader(
                    context.l10n.goalsAchieved,
                    leading: IconBadge(
                      icon: AppIcons.duoTrophy,
                      tint: context.fin.warning,
                      size: 30,
                    ),
                  ),
                  for (final g in completed) GoalCard(goal: g, data: data),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card di un obiettivo con barra di avanzamento animata.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.goal, required this.data});

  final Goal goal;
  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final saved = data.savedFor(goal);
    final progress = GoalMath.progress(goal, saved);
    final health = GoalMath.health(goal, saved, now: data.today);
    final monthly = GoalMath.plannedMonthly(goal, saved, now: data.today);
    final color = goalColor(goal);
    final fin = context.fin;
    final (statusLabel, statusColor) = switch (health) {
      GoalHealth.completed => (context.l10n.goalHealthCompleted, fin.positive),
      GoalHealth.onTrack => (context.l10n.goalHealthOnTrack, fin.positive),
      GoalHealth.behind => (context.l10n.goalHealthBehind, fin.warning),
      GoalHealth.overdue => (context.l10n.goalHealthOverdue, fin.negative),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push('/goals/${goal.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: AppIcons.goal(
                    goal.iconKey,
                    fallbackKey: goal.kind.iconKey,
                  ),
                  tint: color,
                  size: 46,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              goal.name,
                              style: context.text.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (goal.isPrivate) ...[
                            const SizedBox(width: 6),
                            Icon(
                              AppIcons.lock,
                              size: 14,
                              color: fin.textSecondary,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        goal.isCompleted
                            ? context.l10n.goalCompleted
                            : context.l10n.goalByWhen(
                                Dates.month(goal.targetDate),
                                Dates.countdown(goal.targetDate),
                              ),
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                StatusPill(statusLabel, color: statusColor),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        MoneyText(saved, style: context.text.titleMedium),
                        Text(
                          '  ${context.l10n.goalOf(context.moneyRounded(goal.targetCents))}',
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  Money.percent(progress),
                  style: context.text.labelLarge?.copyWith(
                    color: BadgeTint.foreground(context, color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedProgressBar(
              value: progress,
              gradient: [color.withValues(alpha: 0.7), color],
              height: 12,
            ),
            if (monthly > 0) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.goalMonthlyPlanned(context.moneyRounded(monthly)),
                style: context.text.labelSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
