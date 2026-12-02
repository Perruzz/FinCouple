import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/finance_data.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/progress.dart';
import '../../../analytics/application/analytics_providers.dart';
import '../../../couple_sync/application/ledger_providers.dart';
import '../../../goals_pac/domain/goal_math.dart';
import '../../../transactions/presentation/transaction_tile.dart';
import '../../application/reminder_providers.dart';
import '../../domain/reminder_engine.dart';

/// Banner della modalità demo con il cambio di "vista" tra i partner.
class DemoBanner extends ConsumerWidget {
  const DemoBanner({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (data.mode == DataMode.cloud || data.other == null) {
      return const SizedBox.shrink();
    }
    final isDemo = data.mode == DataMode.demo;
    final banner = MutedBox(
      color: context.colors.secondaryContainer,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          Icon(
            isDemo ? Icons.science_rounded : Icons.phone_iphone_rounded,
            size: 18,
            color: context.colors.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${isDemo ? 'Modalità Demo' : 'Modalità locale'} · vista di ${data.me.displayName}',
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onSecondaryContainer,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () {
              Haptics.medium();
              ref
                  .read(sessionControllerProvider.notifier)
                  .switchViewer(data.other!.id);
              showDialogSnack(
                context,
                'Ora vedi l\'app come ${data.other!.displayName}: i conti privati spariscono.',
              );
            },
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: Text(data.other!.displayName),
          ),
        ],
      ),
    );
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: banner);
  }

  static void showDialogSnack(BuildContext context, String message) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Stato della sincronizzazione cloud (solo se c'è qualcosa da dire).
class SyncBanner extends ConsumerWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(sessionControllerProvider.select((s) => s.mode));
    if (mode != DataMode.cloud) return const SizedBox.shrink();
    final status = ref.watch(syncControllerProvider);
    final (icon, color, text) = switch (status.phase) {
      SyncPhase.error => (
        Icons.cloud_off_rounded,
        context.fin.negative,
        status.message ?? 'Errore di sincronizzazione',
      ),
      SyncPhase.offline => (
        Icons.wifi_off_rounded,
        context.fin.warning,
        status.message ?? 'Sei offline',
      ),
      SyncPhase.syncing => (
        Icons.cloud_sync_rounded,
        context.colors.primary,
        status.message ?? 'Sincronizzazione…',
      ),
      SyncPhase.idle => (Icons.cloud_done_rounded, context.fin.positive, ''),
    };
    if (status.phase == SyncPhase.idle) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MutedBox(
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: context.text.bodySmall)),
            if (status.phase != SyncPhase.syncing)
              TextButton(
                onPressed: () =>
                    ref.read(syncControllerProvider.notifier).syncNow(),
                child: const Text('Riprova'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Carosello dei promemoria intelligenti.
class RemindersStrip extends ConsumerWidget {
  const RemindersStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(smartRemindersProvider);
    if (reminders.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Promemoria',
          trailing: StatusPill(
            '${reminders.length}',
            color: context.colors.primary,
          ),
        ),
        SizedBox(
          height: 128,
          child: ListView.separated(
            padding: EdgeInsets.zero,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: reminders.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) =>
                _ReminderCard(reminder: reminders[i]).entrance(i),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.reminder});

  final SmartReminder reminder;

  @override
  Widget build(BuildContext context) {
    final fin = context.fin;
    final color = switch (reminder.severity) {
      ReminderSeverity.critical => fin.negative,
      ReminderSeverity.warning => fin.warning,
      ReminderSeverity.info => fin.info,
    };
    final icon = switch (reminder.kind) {
      ReminderKind.convertEstimate => Icons.edit_calendar_rounded,
      ReminderKind.scheduledDue => Icons.event_rounded,
      ReminderKind.recurringDue => Icons.autorenew_rounded,
      ReminderKind.warranty => Icons.verified_user_rounded,
      ReminderKind.settlement => Icons.handshake_rounded,
      ReminderKind.goalBehind => Icons.flag_rounded,
      ReminderKind.lowLiquidity => Icons.warning_amber_rounded,
      ReminderKind.salary => Icons.payments_rounded,
    };
    return SizedBox(
      width: 250,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        onTap: reminder.route == null
            ? null
            : () => context.push(reminder.route!),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reminder.title,
                    style: context.text.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                reminder.message,
                style: context.text.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Azioni rapide.
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, String)>[
      (Icons.document_scanner_rounded, 'Scansiona', '/scanner'),
      (Icons.handshake_rounded, 'Salda conto', '/couple'),
      (Icons.insights_rounded, 'Report', '/analytics'),
      (Icons.account_balance_rounded, 'Patrimonio', '/net-worth'),
      (Icons.receipt_long_rounded, 'Scontrini', '/receipts'),
      (Icons.tune_rounded, 'What-If', '/goals/simulator'),
    ];
    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.35,
      children: [
        for (final (i, a) in actions.indexed)
          AppCard(
            padding: const EdgeInsets.all(10),
            onTap: () {
              Haptics.light();
              if (a.$3 == '/couple') {
                context.go(a.$3);
              } else {
                context.push(a.$3);
              }
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(a.$1, color: context.colors.primary, size: 26),
                const SizedBox(height: 6),
                Text(
                  a.$2,
                  style: context.text.labelMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ).entrance(i, baseDelayMs: 30),
      ],
    );
  }
}

/// Anteprima degli obiettivi con barre animate.
class GoalsPreview extends StatelessWidget {
  const GoalsPreview({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final goals = data.goals.where((g) => !g.isCompleted).take(6).toList();
    if (goals.isEmpty) {
      return AppCard(
        onTap: () => context.go('/goals'),
        child: const EmptyState(
          emoji: '🎯',
          title: 'Nessun obiettivo',
          message: 'Crea un salvadanaio per auto, casa o viaggi.',
          compact: true,
        ),
      );
    }
    return SizedBox(
      height: 150,
      child: ListView.separated(
        padding: EdgeInsets.zero,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: goals.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final g = goals[i];
          final saved = data.savedFor(g);
          final progress = GoalMath.progress(g, saved);
          final color = goalColor(g);
          return SizedBox(
            width: 200,
            child: AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => context.push('/goals/${g.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(g.emoji, style: const TextStyle(fontSize: 22)),
                      const Spacer(),
                      if (g.isCouple)
                        Icon(
                          Icons.people_alt_rounded,
                          size: 16,
                          color: context.fin.joint,
                        ),
                      if (g.isPrivate)
                        Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: context.fin.textSecondary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    g.name,
                    style: context.text.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      MoneyText(
                        saved,
                        decimals: false,
                        style: context.text.labelLarge,
                      ),
                      Text(
                        ' / ${Money.formatRounded(g.targetCents)}',
                        style: context.text.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  AnimatedProgressBar(value: progress, color: color, height: 8),
                ],
              ),
            ),
          ).entrance(i);
        },
      ),
    );
  }
}

/// Spese del mese per macroarea (mini ciambella).
class MonthOverviewCard extends ConsumerWidget {
  const MonthOverviewCard({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = Dates.startOfMonth(data.today);
    final report = ref.watch(monthlyReportProvider(month, BudgetScope.couple));
    final previous = ref.watch(
      monthlyReportProvider(
        Dates.addMonths(month, -1, preferredDay: 1),
        BudgetScope.couple,
      ),
    );
    if (report == null) return const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    final top = report.byMacroarea.take(4).toList();
    final delta = previous == null || previous.expenses == 0
        ? null
        : (report.expenses - previous.expenses) / previous.expenses;

    return AppCard(
      onTap: () => context.push('/analytics'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Spese di ${Dates.monthName(month)}',
                  style: context.text.titleMedium,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: context.fin.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox.square(
                dimension: 110,
                child: report.byMacroarea.isEmpty
                    ? Center(child: Text('—', style: context.text.titleLarge))
                    : PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 34,
                          startDegreeOffset: -90,
                          sections: [
                            for (final t in report.byMacroarea)
                              PieChartSectionData(
                                value: t.amountCents.toDouble(),
                                color: t.macroarea.colorFor(brightness),
                                radius: 18,
                                showTitle: false,
                              ),
                          ],
                        ),
                        duration: const Duration(milliseconds: 600),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoneyText(
                      report.expenses,
                      style: context.text.headlineSmall,
                    ),
                    if (delta != null)
                      Text(
                        '${delta >= 0 ? '▲' : '▼'} ${Money.percent(delta.abs())} rispetto al mese scorso',
                        style: context.text.labelSmall?.copyWith(
                          color: delta > 0.1
                              ? context.fin.negative
                              : context.fin.positive,
                        ),
                      ),
                    const SizedBox(height: 8),
                    for (final t in top)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            LegendDot(color: t.macroarea.colorFor(brightness)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                t.macroarea.shortLabel,
                                style: context.text.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              Money.formatRounded(t.amountCents),
                              style: context.text.labelMedium,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mini riepilogo del ledger di coppia.
class LedgerMiniCard extends ConsumerWidget {
  const LedgerMiniCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null || ledger.partnerB == null) {
      return const SizedBox.shrink();
    }
    return AppCard(
      onTap: () => context.go('/couple'),
      child: Row(
        children: [
          PartnerAvatar(partner: ledger.debtor ?? ledger.partnerA, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chi deve cosa',
                  style: context.text.labelMedium?.copyWith(
                    color: context.fin.textSecondary,
                  ),
                ),
                Text(
                  ledger.isSettled
                      ? 'Siete in pari 🎉'
                      : '${ledger.debtor!.displayName} deve a ${ledger.creditor!.displayName}',
                  style: context.text.titleSmall,
                ),
              ],
            ),
          ),
          if (!ledger.isSettled)
            MoneyText(ledger.amount, style: context.text.titleMedium),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: context.fin.textSecondary),
        ],
      ),
    );
  }
}

/// Ultimi movimenti.
class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final recent = data.transactions.take(6).toList();
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: recent.isEmpty
          ? const EmptyState(
              emoji: '🧾',
              title: 'Nessun movimento',
              message: 'Tocca + per registrare la prima spesa.',
              compact: true,
            )
          : Column(
              children: [
                for (final t in recent)
                  TransactionTile(
                    tx: t,
                    data: data,
                    onTap: () => context.push('/transactions/${t.id}'),
                  ),
              ],
            ),
    );
  }
}
