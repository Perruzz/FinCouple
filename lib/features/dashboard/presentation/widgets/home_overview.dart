import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/entities.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/finance_data.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/finance_badges.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/progress.dart';
import '../../../analytics/application/analytics_providers.dart';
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
            avatar: Icon(icon, size: 20),
            label: Text(label),
            onPressed: () {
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
          height: 164,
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
    if (report == null) return const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    final fin = context.fin;
    final daysLeft = Dates.daysLeftInMonth(data.today) - 1;
    final saved = report.income - report.expenses;
    final top = report.byMacroarea.take(4).toList();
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
      onTap: () => context.push('/analytics'),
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
          const SizedBox(height: 14),
          if (report.income == 0 && report.expenses == 0)
            Text(l10n.monthCloseNoData, style: context.text.bodySmall)
          else ...[
            Row(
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
                Expanded(
                  child: _Figure(
                    label: l10n.monthCloseExpenses,
                    cents: report.expenses,
                  ),
                ),
                Expanded(
                  child: _Figure(
                    label: l10n.monthCloseSaved,
                    cents: saved,
                    color: saved >= 0
                        ? fin.positive
                        : (alarming ? fin.negative : fin.textSecondary),
                    alignEnd: true,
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
    this.alignEnd = false,
    this.note,
  });

  final String label;
  final int cents;
  final Color? color;
  final bool alignEnd;

  /// Riga piccola sotto l'importo (es. "+€ 4.400 attesi").
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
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
