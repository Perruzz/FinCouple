import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/money_text.dart';
import '../application/budget_providers.dart';
import '../domain/goal_math.dart';
import 'goal_form_sheet.dart';

/// Simulatore "What-If" a schermo intero con scelta dell'obiettivo.
class WhatIfScreen extends ConsumerStatefulWidget {
  const WhatIfScreen({super.key, this.goalId});

  final String? goalId;

  @override
  ConsumerState<WhatIfScreen> createState() => _WhatIfScreenState();
}

class _WhatIfScreenState extends ConsumerState<WhatIfScreen> {
  String? _goalId;

  @override
  void initState() {
    super.initState();
    _goalId = widget.goalId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulatore What-If')),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final goals = data.goals.where((g) => !g.isCompleted).toList();
          if (goals.isEmpty) {
            return EmptyState(
              icon: AppIcons.duoCalculator,
              title: 'Nessun obiettivo da simulare',
              message: 'Crea prima un obiettivo di risparmio.',
              actionLabel: 'Crea obiettivo',
              onAction: () => showGoalForm(context),
            );
          }
          final goal = goals.firstWhere(
            (g) => g.id == _goalId,
            orElse: () => goals.first,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final g in goals)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(
                            AppIcons.goal(
                              g.iconKey,
                              fallbackKey: g.kind.iconKey,
                            ),
                            size: 18,
                          ),
                          label: Text(g.name),
                          selected: g.id == goal.id,
                          onSelected: (_) {
                            Haptics.selection();
                            setState(() => _goalId = g.id);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              WhatIfPanel(key: ValueKey(goal.id), goal: goal, data: data),
            ],
          );
        },
      ),
    );
  }
}

/// Pannello interattivo: slider della quota extra → mesi di anticipo e PAC residuo.
class WhatIfPanel extends ConsumerStatefulWidget {
  const WhatIfPanel({super.key, required this.goal, required this.data});

  final Goal goal;
  final FinanceData data;

  @override
  ConsumerState<WhatIfPanel> createState() => _WhatIfPanelState();
}

class _WhatIfPanelState extends ConsumerState<WhatIfPanel> {
  double _deltaEuro = 150;

  BudgetScope get _scope {
    if (widget.goal.isCouple) return BudgetScope.couple;
    return widget.goal.ownerId == widget.data.me.id
        ? BudgetScope.me
        : BudgetScope.partner;
  }

  @override
  Widget build(BuildContext context) {
    final budget = ref.watch(budgetProvider(_scope));
    final saved = widget.data.savedFor(widget.goal);
    final pac = budget?.pacCapacity ?? 0;
    final base = GoalMath.plannedMonthly(
      widget.goal,
      saved,
      now: widget.data.today,
    );
    final minDelta = -(base / 100).floorToDouble();
    final maxDelta = math.max(500.0, ((pac / 100) / 10).ceil() * 10.0 + 200);
    final delta = _deltaEuro.clamp(minDelta, maxDelta);
    final result = WhatIfSimulator.simulate(
      goal: widget.goal,
      saved: saved,
      deltaMonthly: (delta * 100).round(),
      pacCapacity: pac,
      now: widget.data.today,
    );
    final fin = context.fin;
    final gained = result.monthsGained;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Se cambio il risparmio mensile per "${widget.goal.name}" di…',
                style: context.text.titleSmall,
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  '${delta >= 0 ? '+' : '−'} ${Money.formatRounded((delta.abs() * 100).round())} / mese',
                  style: context.text.headlineMedium?.copyWith(
                    color: delta >= 0 ? context.colors.primary : fin.warning,
                  ),
                ),
              ),
              Slider(
                value: delta,
                min: minDelta,
                max: maxDelta,
                divisions: math.max(1, ((maxDelta - minDelta) / 10).round()),
                onChanged: (v) {
                  if ((v / 10).round() != (_deltaEuro / 10).round()) {
                    Haptics.selection();
                  }
                  setState(() => _deltaEuro = (v / 10).round() * 10.0);
                },
              ),
              Row(
                children: [
                  Text(
                    Money.formatRounded((minDelta * 100).round()),
                    style: context.text.labelSmall,
                  ),
                  const Spacer(),
                  Text(
                    '+ ${Money.formatRounded((maxDelta * 100).round())}',
                    style: context.text.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _ResultTile(
                title: gained >= 0 ? 'Mesi di anticipo' : 'Mesi di ritardo',
                value: Text(
                  '${gained.abs()}',
                  style: context.text.displaySmall?.copyWith(
                    color: gained >= 0 ? fin.positive : fin.warning,
                  ),
                ),
                subtitle: result.newDate == null
                    ? 'Quota troppo bassa'
                    : 'Traguardo: ${Dates.month(result.newDate!)}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ResultTile(
                title: 'Resta per il PAC',
                value: MoneyText(
                  result.newPac,
                  decimals: false,
                  style: context.text.headlineSmall?.copyWith(
                    color: result.pacExhausted ? fin.negative : null,
                  ),
                ),
                subtitle: 'Prima: ${Money.formatRounded(result.basePac)}/mese',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                label: 'Quota attuale',
                value: Text('${Money.formatRounded(result.baseMonthly)}/mese'),
              ),
              InfoRow(
                label: 'Nuova quota',
                value: Text('${Money.formatRounded(result.newMonthly)}/mese'),
              ),
              InfoRow(
                label: 'Mesi necessari',
                value: Text(
                  '${result.baseMonths ?? '∞'} → ${result.newMonths ?? '∞'}',
                ),
              ),
              InfoRow(
                label: 'Scadenza obiettivo',
                value: Text(Dates.month(result.targetDate)),
              ),
              const SizedBox(height: 6),
              MutedBox(
                color: result.meetsDeadline
                    ? context.colors.primaryContainer
                    : context.colors.errorContainer,
                child: Row(
                  children: [
                    Icon(
                      result.meetsDeadline
                          ? AppIcons.checkCircle
                          : AppIcons.clock,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        result.meetsDeadline
                            ? 'Con questa quota raggiungete l\'obiettivo entro la data prevista.'
                            : 'Con questa quota sforate la data prevista: valutate di spostarla o aumentare la quota.',
                        style: context.text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              if (result.pacExhausted) ...[
                const SizedBox(height: 8),
                Text(
                  'Attenzione: la quota supera il surplus investibile in sicurezza.',
                  style: context.text.labelSmall?.copyWith(color: fin.negative),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final Widget value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.text.labelLarge?.copyWith(
              color: context.fin.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: value,
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: context.text.labelSmall),
        ],
      ),
    );
  }
}
