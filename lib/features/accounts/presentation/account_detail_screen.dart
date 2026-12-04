import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/finance_badges.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../portfolio/application/market_providers.dart';
import '../../portfolio/presentation/portfolio_section.dart';
import '../../settings/presentation/accounts_settings_screen.dart';
import '../../transactions/application/transaction_service.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import '../../transactions/presentation/transaction_tile.dart';

/// Dettaglio di un conto: saldo, privacy, ultimi movimenti e, per i Conti
/// Titoli, il portafoglio con le quotazioni aggiornate.
class AccountDetailScreen extends ConsumerStatefulWidget {
  const AccountDetailScreen({super.key, required this.accountId});

  final String accountId;

  @override
  ConsumerState<AccountDetailScreen> createState() =>
      _AccountDetailScreenState();
}

class _AccountDetailScreenState extends ConsumerState<AccountDetailScreen> {
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    // Quotazioni fresche all'apertura, poi un polling leggero: ogni minuto a
    // mercato aperto, ogni 15 minuti a mercato chiuso.
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshQuotes());
    _poll = Timer.periodic(const Duration(minutes: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  FinanceData? get _data => ref.read(financeDataOrNullProvider);

  bool get _hasQuotedHoldings =>
      _data?.holdingsOf(widget.accountId).any((h) => h.hasTicker) ?? false;

  Future<void> _refreshQuotes({bool force = false}) async {
    if (!mounted || !_hasQuotedHoldings) return;
    await ref
        .read(marketQuotesControllerProvider.notifier)
        .refresh(force: force);
  }

  void _tick() {
    final data = _data;
    if (!mounted || data == null || !_hasQuotedHoldings) return;
    final summary = data.portfolioOf(widget.accountId);
    final last = ref.read(marketQuotesControllerProvider).lastRefresh;
    final open = summary.marketState.isOpen;
    final due =
        open ||
        last == null ||
        DateTime.now().difference(last) > const Duration(minutes: 15);
    if (due) unawaited(_refreshQuotes());
  }

  Future<void> _pullToRefresh() async {
    await Future.wait([
      _refreshQuotes(force: true),
      ref.read(syncControllerProvider.notifier).syncNow(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return FinanceDataBuilder(
      builder: (context, data) {
        final account = data.accountById[widget.accountId];
        if (account == null ||
            data.accessFor(account) == AccountAccess.hidden) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: AppIcons.duoLock,
              title: context.l10n.accountNotFound,
            ),
          );
        }
        final editable =
            data.mode != DataMode.cloud ||
            account.isJoint ||
            account.ownerId == data.me.id;
        return Scaffold(
          appBar: AppBar(
            title: Text(account.name),
            actions: [
              const PrivacyEyeButton(),
              if (editable)
                IconButton(
                  tooltip: context.l10n.accountsEdit,
                  icon: const Icon(AppIcons.editLine),
                  onPressed: () =>
                      showAccountForm(context, data, account: account),
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _pullToRefresh,
            child: _Body(account: account, data: data, editable: editable),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.account,
    required this.data,
    required this.editable,
  });

  final Account account;
  final FinanceData data;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final access = data.accessFor(account);
    final full = access == AccountAccess.full;
    final holdingsValue = full ? data.holdingsValueOf(account.id) : 0;
    final recent = full
        ? data.transactions
              .where(
                (t) => t.accountId == account.id || t.toAccountId == account.id,
              )
              .take(8)
              .toList()
        : const <FinTransaction>[];
    final owner = account.isJoint
        ? l10n.accountsJointLabel
        : data.nameOf(account.ownerId);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: account.type.icon,
                    tint: accountColor(context, account, data),
                    size: 44,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${account.type.label} · $owner',
                      style: context.text.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                account.type.isInvestment && holdingsValue != 0
                    ? l10n.portfolioTotal
                    : l10n.accountBalanceNow,
                style: context.text.labelMedium?.copyWith(
                  color: context.fin.textSecondary,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: MoneyText(
                  data.balanceOf(account.id),
                  countUp: true,
                  style: context.text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (holdingsValue != 0) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.accountSplitCash(
                    context.money(data.cashBalanceOf(account.id)),
                    context.money(holdingsValue),
                  ),
                  style: context.text.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              PrivacyBadge(account: account, data: data),
            ],
          ),
        ),
        if (editable && !account.isArchived) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => showQuickAdd(
                    context,
                    initial: TransactionDraft(
                      kind: TxKind.transfer,
                      accountId: account.id,
                    ),
                  ),
                  child: FittedIconLabel(
                    icon: AppIcons.swap,
                    label: l10n.accountTransferFrom,
                  ),
                ),
              ),
              if (!account.type.isInvestment) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => showQuickAdd(
                      context,
                      initial: TransactionDraft(accountId: account.id),
                    ),
                    child: FittedIconLabel(
                      icon: AppIcons.add,
                      label: l10n.homeFab,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (!account.type.isInvestment) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  context.push('/import?account=${account.id}');
                },
                child: FittedIconLabel(
                  icon: AppIcons.unarchive,
                  label: l10n.importAccountAction,
                ),
              ),
            ),
          ],
        ],
        if (account.type.isInvestment && full) ...[
          const SizedBox(height: 8),
          PortfolioSection(account: account, data: data, editable: editable),
        ] else if (account.type.isInvestment &&
            access == AccountAccess.balanceOnly) ...[
          const SizedBox(height: 14),
          MutedBox(
            child: Row(
              children: [
                const Icon(AppIcons.coins),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.portfolioBalanceOnlyNote(data.nameOf(account.ownerId)),
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (full) ...[
          SectionHeader(
            l10n.accountRecent,
            action: recent.isEmpty ? null : l10n.commonSeeAll,
            onAction: () => context.go('/transactions?account=${account.id}'),
          ),
          AppCard(
            padding: const EdgeInsets.all(8),
            child: recent.isEmpty
                ? EmptyState(
                    icon: AppIcons.duoReceipt,
                    title: l10n.accountNoActivity,
                    compact: true,
                  )
                : Column(
                    children: [
                      for (final t in recent)
                        TransactionTile(
                          tx: t,
                          data: data,
                          perspectiveAccountId: account.id,
                          onTap: () => context.push('/transactions/${t.id}'),
                        ),
                    ],
                  ),
          ),
        ],
      ],
    );
  }
}
