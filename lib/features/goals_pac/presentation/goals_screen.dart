import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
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
        label: const Text('Obiettivo'),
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

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: const Text('Obiettivi & PAC'),
          actions: [
            IconButton(
              tooltip: 'Patrimonio netto',
              icon: const Icon(AppIcons.duoBank),
              onPressed: () => context.push('/net-worth'),
            ),
            IconButton(
              tooltip: 'Simulatore What-If',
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
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.colors.tertiaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        AppIcons.chartUp,
                        color: context.colors.tertiary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Simulatore What-If',
                            style: context.text.titleSmall,
                          ),
                          Text(
                            '"Se risparmio 150 € in più al mese, quando compro l\'auto?"',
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
                    const Icon(AppIcons.duoSavings),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Nei salvadanai',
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
                  title: 'Nessun obiettivo',
                  message: 'Auto, anticipo casa, fondo emergenza, viaggi: date un nome e una data ai vostri sogni.',
                  actionLabel: 'Crea obiettivo',
                  onAction: () => showGoalForm(context),
                ),
              if (couple.isNotEmpty) ...[
                const SectionHeader('Di coppia'),
                for (final (i, g) in couple.indexed)
                  GoalCard(goal: g, data: data).entrance(i),
              ],
              if (mine.isNotEmpty) ...[
                SectionHeader('Personali di ${data.me.displayName}'),
                for (final (i, g) in mine.indexed)
                  GoalCard(goal: g, data: data).entrance(i),
              ],
              if (partner.isNotEmpty) ...[
                SectionHeader('Di ${data.other?.displayName ?? 'partner'}'),
                for (final (i, g) in partner.indexed)
                  GoalCard(goal: g, data: data).entrance(i),
              ],
              if (completed.isNotEmpty) ...[
                SectionHeader(
                  'Traguardi raggiunti',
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
      GoalHealth.completed => ('Raggiunto', fin.positive),
      GoalHealth.onTrack => ('In linea', fin.positive),
      GoalHealth.behind => ('In ritardo', fin.warning),
      GoalHealth.overdue => ('Scaduto', fin.negative),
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
                            ? 'Completato'
                            : 'Entro ${Dates.month(goal.targetDate)} · ${Dates.countdown(goal.targetDate)}',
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
                MoneyText(saved, style: context.text.titleMedium),
                Text(
                  '  di ${Money.formatRounded(goal.targetCents)}',
                  style: context.text.bodySmall,
                ),
                const Spacer(),
                Text(
                  Money.percent(progress),
                  style: context.text.labelLarge?.copyWith(color: color),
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
                '${Money.formatRounded(monthly)}/mese pianificati',
                style: context.text.labelSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
