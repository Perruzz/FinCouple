import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/entities.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/finance_data.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/app_lock.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/finance_badges.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../analytics/application/analytics_providers.dart';
import '../../../analytics/data/export_service.dart';
import '../../../couple_sync/application/ledger_providers.dart';
import '../../../couple_sync/presentation/ledger_tab.dart';
import '../../../salary/application/salary_service.dart';
import '../../../salary/presentation/salary_confirm_card.dart';
import '../../application/reminder_providers.dart';
import 'home_sections.dart';

/// 1. Azioni in sospeso: stipendio da confermare e scadenze.
class PendingActions extends ConsumerWidget {
  const PendingActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salaries = ref.watch(pendingSalariesProvider);
    final reminders = ref.watch(smartRemindersProvider);
    final count = salaries.length + reminders.length;
    if (count == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          context.l10n.homeSectionActions,
          trailing: StatusPill('$count', color: context.colors.primary),
        ),
        const PendingSalaries(),
        const RemindersStrip(showHeader: false),
      ],
    );
  }
}

/// Scorciatoie in una sola riga scorrevole (meno peso visivo della griglia).
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actions = <(IconData, String, String)>[
      (AppIcons.duoScan, l10n.quickScan, '/scanner'),
      (AppIcons.duoBank, l10n.importQuickAction, '/import'),
      (AppIcons.duoHandshake, l10n.quickSettle, '/couple'),
      (AppIcons.duoReport, l10n.quickReport, '/analytics'),
      (AppIcons.duoVault, l10n.quickNetWorth, '/net-worth'),
      (AppIcons.duoReceipt, l10n.quickReceipts, '/receipts'),
      (AppIcons.duoWhatIf, l10n.quickWhatIf, '/goals/simulator'),
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.zero,
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (icon, label, route) = actions[i];
          return ActionChip(
            avatar: AppIcon(
              icon,
              size: 19,
              color: context.colors.primary,
            ),
            label: Text(label),
            onPressed: () {
              Haptics.light();
              if (route == '/couple') {
                context.go(route);
              } else {
                context.push(route);
              }
            },
          );
        },
      ),
    );
  }
}

/// 3a. Panoramica dei conti con saldo e badge privacy sempre visibile.
class AccountsOverview extends StatelessWidget {
  const AccountsOverview({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accounts = data.activeAccounts;
    if (accounts.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.accountsOverviewTitle,
          action: l10n.quickNetWorth,
          onAction: () => context.push('/net-worth'),
        ),
        SizedBox(
          height: 172,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: accounts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) =>
                _AccountCard(account: accounts[i], data: data).entrance(i),
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account, required this.data});

  final Account account;
  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final summary = data.portfolioOf(account.id);
    final owner = account.isJoint
        ? context.l10n.commonOurs
        : data.nameOf(account.ownerId);
    return SizedBox(
      width: 178,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push('/accounts/${account.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: account.type.icon,
                  tint: accountColor(context, account, data),
                  size: 32,
                ),
                const Spacer(),
                if (summary.hasLivePrices && summary.dayChangeRatio != null)
                  ChangeChip(ratio: summary.dayChangeRatio!),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              account.name,
              style: context.text.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              owner,
              style: context.text.labelSmall?.copyWith(
                color: context.fin.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: MoneyText(
                data.balanceOf(account.id),
                style: context.text.titleMedium,
              ),
            ),
            const SizedBox(height: 4),
            PrivacyBadge(account: account, data: data, compact: true),
          ],
        ),
      ),
    );
  }
}

/// 3b. Riepilogo di coppia del mese ("Chiusura mese"): entrate reali contro
/// spese, tasso di risparmio, dove sono andati i soldi e "Salda il conto".
class MonthCloseCard extends ConsumerWidget {
  const MonthCloseCard({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = Dates.startOfMonth(data.today);
    final report = ref.watch(monthlyReportProvider(month, BudgetScope.couple));
    final ledger = ref.watch(ledgerProvider);
    final budgetStatuses = ref.watch(
      categoryBudgetStatusesProvider(month, BudgetScope.couple),
    );
    if (report == null) return const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    final fin = context.fin;
    final daysLeft = Dates.daysLeftInMonth(data.today) - 1;
    final saved = report.income - report.expenses;
    final top = report.byMacroarea.take(4).toList();
    final overBudgets = budgetStatuses.where((b) => b.isExceeded).length;
    // A metà mese gli stipendi possono non essere ancora arrivati: niente
    // allarmi finché mancano entrate previste (o già confermate).
    final expected = data.monthlyIncomeForScope(
      BudgetScope.couple,
      month,
      amortized: false,
    );
    final awaiting = expected > report.income ? expected - report.income : 0;
    final alarming = saved < 0 && awaiting == 0;

    return AppCard(
      onTap: () => _showMonthCloseRecap(context, data, month),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(icon: AppIcons.duoMonthClose, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.monthCloseTitle(Dates.monthName(month)),
                      style: context.text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.monthCloseInProgress(daysLeft < 0 ? 0 : daysLeft),
                      style: context.text.labelSmall?.copyWith(
                        color: fin.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(AppIcons.chevronRight, color: fin.textSecondary),
            ],
          ),
          if (budgetStatuses.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusPill(
                overBudgets > 0
                    ? l10n.budgetsSummaryOver(overBudgets)
                    : l10n.budgetsSummaryOnTrack,
                color: overBudgets > 0 ? fin.negative : fin.positive,
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (report.income == 0 && report.expenses == 0)
            Text(l10n.monthCloseNoData, style: context.text.bodySmall)
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Figure(
                    label: l10n.monthCloseIncome,
                    cents: report.income,
                    color: fin.positive,
                    note: awaiting > 0
                        ? l10n.monthCloseExpected(
                            context.moneyRounded(awaiting),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Figure(
                    label: l10n.monthCloseExpenses,
                    cents: report.expenses,
                    alignment: CrossAxisAlignment.center,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Figure(
                    label: l10n.monthCloseSaved,
                    cents: saved,
                    color: saved >= 0
                        ? fin.positive
                        : (alarming ? fin.negative : fin.textSecondary),
                    alignment: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedProgressBar(
              value: () {
                final base = report.income > expected
                    ? report.income
                    : expected;
                return base <= 0
                    ? 1.0
                    : (report.expenses / base).clamp(0.0, 1.0);
              }(),
              color: alarming ? fin.negative : context.colors.primary,
              height: 8,
            ),
            const SizedBox(height: 6),
            Text(
              awaiting > 0
                  ? l10n.monthCloseAwaiting(context.moneyRounded(awaiting))
                  : saved >= 0
                  ? l10n.monthCloseSavingsRate(
                      Money.percent(report.savingsRate.clamp(0.0, 1.0)),
                    )
                  : l10n.monthCloseOverspent(context.moneyRounded(-saved)),
              style: context.text.labelMedium?.copyWith(
                color: alarming ? fin.negative : fin.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (top.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                l10n.monthCloseTopCategories,
                style: context.text.labelMedium?.copyWith(
                  color: fin.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedBar(
                height: 10,
                segments: [
                  for (final t in top)
                    (
                      t.amountCents.toDouble(),
                      t.macroarea.colorFor(brightness),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final t in top)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LegendDot(color: t.macroarea.colorFor(brightness)),
                        const SizedBox(width: 5),
                        Text(
                          '${t.macroarea.shortLabel} ${context.moneyRounded(t.amountCents)}',
                          style: context.text.labelSmall,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
          if (ledger != null && ledger.partnerB != null) ...[
            const Divider(height: 26),
            Row(
              children: [
                PartnerAvatar(
                  partner: ledger.debtor ?? ledger.partnerA,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.ledgerWhoOwes,
                        style: context.text.labelSmall?.copyWith(
                          color: fin.textSecondary,
                        ),
                      ),
                      Text(
                        ledger.isSettled
                            ? l10n.ledgerSettled
                            : l10n.ledgerOwes(
                                ledger.debtor!.displayName,
                                ledger.creditor!.displayName,
                              ),
                        style: context.text.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (ledger.isSettled)
                  AppIcon(AppIcons.checkCircle, size: 22, color: fin.positive)
                else
                  MoneyText(ledger.amount, style: context.text.titleSmall),
              ],
            ),
            if (!ledger.isSettled) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () => showSettleSheet(context, data, ledger),
                  child: FittedIconLabel(
                    icon: AppIcons.handshake,
                    label: l10n.ledgerSettleUp,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.cents,
    this.color,
    this.alignment = CrossAxisAlignment.start,
    this.note,
  });

  final String label;
  final int cents;
  final Color? color;
  final CrossAxisAlignment alignment;

  /// Riga piccola sotto l'importo (es. "+€ 4.400 attesi").
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelSmall?.copyWith(
            color: context.fin.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: MoneyText(
            cents,
            decimals: false,
            color: color,
            style: context.text.titleMedium,
          ),
        ),
        if (note != null)
          Text(
            note!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall?.copyWith(
              color: context.fin.textSecondary,
            ),
          ),
      ],
    );
  }
}

void _showMonthCloseRecap(
  BuildContext context,
  FinanceData data,
  DateTime month,
) {
  showAppSheet<void>(
    context,
    expand: true,
    builder: (_) => _MonthCloseRecapSheet(data: data, month: month),
  );
}

class _MonthCloseRecapSheet extends ConsumerStatefulWidget {
  const _MonthCloseRecapSheet({required this.data, required this.month});

  final FinanceData data;
  final DateTime month;

  @override
  ConsumerState<_MonthCloseRecapSheet> createState() =>
      _MonthCloseRecapSheetState();
}

class _MonthCloseRecapSheetState extends ConsumerState<_MonthCloseRecapSheet> {
  bool _exporting = false;

  Future<void> _sharePdf() async {
    setState(() => _exporting = true);
    try {
      await ref.read(appLockProvider.notifier).suspendWhile(
            () => ExportService(
              widget.data,
              scope: BudgetScope.couple,
              period: ExportPeriod.selectedMonth,
              focusMonth: widget.month,
            ).share(ExportFormat.pdf),
          );
    } catch (e) {
      if (mounted) {
        showSnack(context, context.l10n.exportFailed('$e'), icon: AppIcons.error);
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fin = context.fin;
    final comparison = ref.watch(
      monthlyComparisonProvider(widget.month, BudgetScope.couple),
    );
    final pendingSalaries = ref.watch(pendingSalariesProvider);
    final ledger = ref.watch(ledgerProvider);
    final jointFunding = ref.watch(jointFundingProvider);
    final budgetStatuses = ref.watch(
      categoryBudgetStatusesProvider(widget.month, BudgetScope.couple),
    );
    if (comparison == null) {
      return const SizedBox(height: 200, child: LoadingView());
    }
    final report = comparison.current;
    final saved = report.net;
    final overBudgets = budgetStatuses.where((b) => b.isExceeded).length;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: l10n.monthCloseRecapTitle(Dates.monthName(widget.month)),
              subtitle: Dates.month(widget.month),
            ),
            MutedBox(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Figure(
                      label: l10n.monthCloseIncome,
                      cents: report.income,
                      color: fin.positive,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Figure(
                      label: l10n.monthCloseExpenses,
                      cents: report.expenses,
                      alignment: CrossAxisAlignment.center,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Figure(
                      label: l10n.monthCloseSaved,
                      cents: saved,
                      color: saved >= 0 ? fin.positive : fin.negative,
                      alignment: CrossAxisAlignment.end,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.monthCloseChecklistTitle,
              style: context.text.titleSmall,
            ),
            const SizedBox(height: 8),
            _CheckItem(
              ok: pendingSalaries.isEmpty,
              title: pendingSalaries.isEmpty
                  ? l10n.monthCloseCheckSalariesOk
                  : l10n.monthCloseCheckSalariesPending(pendingSalaries.length),
              onTap: pendingSalaries.isEmpty
                  ? null
                  : () {
                      Navigator.pop(context);
                      showSalaryConfirmSheet(context, pendingSalaries.first);
                    },
            ),
            if (ledger != null && ledger.partnerB != null)
              _CheckItem(
                ok: ledger.isSettled,
                title: ledger.isSettled
                    ? l10n.monthCloseCheckLedgerEven
                    : l10n.monthCloseCheckLedgerOpen(
                        context.money(ledger.amount),
                      ),
                onTap: ledger.isSettled
                    ? null
                    : () {
                        Navigator.pop(context);
                        showSettleSheet(context, widget.data, ledger);
                      },
              ),
            if (jointFunding != null)
              _CheckItem(
                ok: jointFunding.allCovered,
                title: jointFunding.allCovered
                    ? l10n.jointFundingAllCovered
                    : l10n.jointFundingSubtitle(
                        jointFunding.primaryJointAccount.name,
                      ),
                subtitle: jointFunding.allCovered
                    ? null
                    : l10n.jointFundingRemaining(
                        context.moneyRounded(jointFunding.totalRemaining),
                      ),
                onTap: jointFunding.allCovered
                    ? null
                    : () {
                        Navigator.pop(context);
                        context.go('/couple');
                      },
              ),
            if (budgetStatuses.isNotEmpty)
              _CheckItem(
                ok: overBudgets == 0,
                title: overBudgets == 0
                    ? l10n.budgetsSummaryOnTrack
                    : l10n.budgetsSummaryOver(overBudgets),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/analytics');
                },
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _exporting ? null : _sharePdf,
                    child: _exporting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : FittedIconLabel(
                            icon: AppIcons.exportPdf,
                            label: l10n.monthCloseExportPdf,
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.push('/analytics');
                    },
                    child: FittedIconLabel(
                      icon: AppIcons.pie,
                      label: l10n.monthCloseOpenAnalytics,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  const _CheckItem({
    required this.ok,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final bool ok;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fin = context.fin;
    final color = ok ? fin.positive : fin.warning;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: IconBadge(
        icon: ok ? AppIcons.checkCircle : AppIcons.pending,
        tint: color,
        size: 36,
      ),
      title: Text(title, style: context.text.titleSmall),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: onTap == null
          ? null
          : Icon(AppIcons.chevronRight, color: fin.textSecondary),
      onTap: onTap == null
          ? null
          : () {
              Haptics.light();
              onTap!();
            },
    );
  }
}
