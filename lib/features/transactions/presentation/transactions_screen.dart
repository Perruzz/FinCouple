import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bouncy_tap.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../application/transaction_service.dart';
import '../domain/transaction_filter.dart';
import 'quick_add_sheet.dart';
import 'transaction_tile.dart';

/// Elenco dei movimenti con ricerca istantanea, filtri combinabili e
/// raggruppamento per giorno. Scorri a destra per modificare, a sinistra
/// per eliminare (con "Annulla").
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key, this.initialAccountId});

  /// Filtro iniziale sul conto (es. da "Vedi tutti" nel dettaglio conto).
  final String? initialAccountId;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();
  late TransactionFilter _filter = TransactionFilter(
    accountId: widget.initialAccountId,
  );

  @override
  void didUpdateWidget(TransactionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final account = widget.initialAccountId;
    if (account != null && account != oldWidget.initialAccountId) {
      setState(() => _filter = _filter.copyWith(accountId: account));
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _update(TransactionFilter next) => setState(() => _filter = next);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-transactions',
        onPressed: () => showQuickAdd(context),
        icon: const Icon(AppIcons.add),
        label: Text(context.l10n.txFab),
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final l10n = context.l10n;
          final items = _filter.apply(data);
          final groups = groupBy(
            items,
            (FinTransaction t) => Dates.dateOnly(t.occurredOn),
          );
          final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));
          final totalOut = items
              .where((t) => t.kind == TxKind.expense)
              .fold<int>(0, (s, t) => s + t.amountCents);
          final totalIn = items
              .where((t) => t.kind == TxKind.income)
              .fold<int>(0, (s, t) => s + t.amountCents);
          final narrowed = _filter.hasFilters || _filter.isSearching;

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(syncControllerProvider.notifier).syncNow(),
            edgeOffset: 130,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  title: Text(l10n.navTransactions),
                  actions: [
                    IconButton(
                      tooltip: l10n.receiptsArchiveTitle,
                      icon: const Icon(AppIcons.duoReceipt),
                      onPressed: () => context.push('/receipts'),
                    ),
                    IconButton(
                      tooltip: l10n.analyticsTitle,
                      icon: const Icon(AppIcons.duoReport),
                      onPressed: () => context.push('/analytics'),
                    ),
                  ],
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(60),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: TextField(
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.txSearchHint,
                          prefixIcon: const Icon(AppIcons.search),
                          isDense: true,
                          suffixIcon: _filter.isSearching
                              ? IconButton(
                                  tooltip: l10n.txFilterReset,
                                  icon: const Icon(AppIcons.close),
                                  onPressed: () {
                                    _search.clear();
                                    _update(_filter.copyWith(query: ''));
                                  },
                                )
                              : null,
                        ),
                        onChanged: (v) => _update(_filter.copyWith(query: v)),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FilterBar(
                          data: data,
                          filter: _filter,
                          onChanged: _update,
                        ),
                        const SizedBox(height: 10),
                        MutedBox(
                          child: Row(
                            children: [
                              Expanded(
                                child: _Total(
                                  label: l10n.chartExpenses,
                                  cents: -totalOut,
                                  color: context.colors.onSurface,
                                ),
                              ),
                              Expanded(
                                child: _Total(
                                  label: l10n.chartIncome,
                                  cents: totalIn,
                                  color: context.fin.positive,
                                ),
                              ),
                              Expanded(
                                child: _Total(
                                  label: l10n.navTransactions,
                                  count: items.length,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (narrowed)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, left: 4),
                            child: Text(
                              [
                                l10n.txResults(items.length),
                                if (_filter.hasFilters)
                                  l10n.txFiltersActive(_filter.activeCount),
                              ].join(' · '),
                              style: context.text.labelMedium?.copyWith(
                                color: context.fin.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: narrowed ? AppIcons.duoSearch : AppIcons.duoReceipt,
                      title: narrowed ? l10n.txNoResults : l10n.txNoneYet,
                      message: narrowed
                          ? l10n.txNoResultsHint
                          : l10n.txNoneYetHint,
                      actionLabel: narrowed ? null : l10n.txAddExpense,
                      onAction: () => showQuickAdd(context),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 120),
                    sliver: SliverList.builder(
                      itemCount: days.length,
                      itemBuilder: (context, i) => _DayGroup(
                        day: days[i],
                        items: groups[days[i]]!,
                        data: data,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({required this.day, required this.items, required this.data});

  final DateTime day;
  final List<FinTransaction> items;
  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final dayTotal = items
        .where((t) => t.kind == TxKind.expense)
        .fold<int>(0, (s, t) => s + t.amountCents);
    final today = Dates.today();
    final recent =
        Dates.isSameDay(day, today) ||
        Dates.isSameDay(day, Dates.addDays(today, -1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  recent ? Dates.relative(day) : Dates.full(day),
                  style: context.text.labelLarge?.copyWith(
                    color: context.fin.textSecondary,
                  ),
                ),
              ),
              if (dayTotal > 0)
                MoneyText(
                  -dayTotal,
                  animate: false,
                  style: context.text.labelMedium?.copyWith(
                    color: context.fin.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        for (final t in items)
          SwipeableTransactionTile(key: ValueKey(t.id), tx: t, data: data),
      ],
    );
  }
}

/// Riga di un movimento con le azioni a scorrimento: a destra "Modifica",
/// a sinistra "Elimina" con annullamento dallo snackbar.
class SwipeableTransactionTile extends ConsumerWidget {
  const SwipeableTransactionTile({
    super.key,
    required this.tx,
    required this.data,
    this.showDate = false,
  });

  final FinTransaction tx;
  final FinanceData data;
  final bool showDate;

  bool get _writable =>
      data.mode != DataMode.cloud ||
      data.writableAccounts.any((a) => a.id == tx.accountId);

  bool get _canDelete => _writable || tx.partnerId == data.me.id;

  bool get _canEdit =>
      _writable &&
      (tx.kind == TxKind.expense ||
          tx.kind == TxKind.income ||
          tx.kind == TxKind.transfer);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tile = TransactionTile(
      tx: tx,
      data: data,
      showDate: showDate,
      onTap: () => context.push('/transactions/${tx.id}'),
    );
    if (!_canDelete && !_canEdit) return tile;
    final direction = _canEdit && _canDelete
        ? DismissDirection.horizontal
        : (_canDelete
              ? DismissDirection.endToStart
              : DismissDirection.startToEnd);
    final radius = BorderRadius.circular(16);
    return Dismissible(
      key: ValueKey('dismiss-${tx.id}'),
      direction: direction,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.4,
      },
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        color: context.colors.primaryContainer,
        foreground: context.colors.onPrimaryContainer,
        icon: AppIcons.editLine,
        label: context.l10n.commonEdit,
        radius: radius,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        color: context.colors.errorContainer,
        foreground: context.colors.onErrorContainer,
        icon: AppIcons.delete,
        label: context.l10n.commonDelete,
        radius: radius,
      ),
      confirmDismiss: (dir) async {
        await Haptics.medium();
        if (dir == DismissDirection.startToEnd) {
          // Modifica: la riga resta al suo posto, si apre il foglio.
          if (context.mounted) {
            await showQuickAdd(
              context,
              initial: TransactionDraft.fromTransaction(tx),
            );
          }
          return false;
        }
        return true;
      },
      onDismissed: (_) {
        final service = ref.read(transactionServiceProvider);
        service.delete(tx, data: data);
        showSnack(
          context,
          context.l10n.txDeleted,
          actionLabel: context.l10n.commonUndo,
          onAction: () => service.restore(tx, data: data),
        );
      },
      child: tile,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
    required this.radius,
  });

  final Alignment alignment;
  final Color color;
  final Color foreground;
  final IconData icon;
  final String label;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final start = alignment == Alignment.centerLeft;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(color: color, borderRadius: radius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!start) ...[
            Text(
              label,
              style: context.text.labelLarge?.copyWith(color: foreground),
            ),
            const SizedBox(width: 8),
          ],
          Icon(icon, color: foreground),
          if (start) ...[
            const SizedBox(width: 8),
            Text(
              label,
              style: context.text.labelLarge?.copyWith(color: foreground),
            ),
          ],
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, this.cents, this.count, this.color});

  final String label;
  final int? cents;
  final int? count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: context.text.labelSmall?.copyWith(
            color: context.fin.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        if (cents != null)
          MoneyText(
            cents!,
            decimals: false,
            color: color,
            style: context.text.titleSmall,
          )
        else
          Text('$count', style: context.text.titleSmall),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.data,
    required this.filter,
    required this.onChanged,
  });

  final FinanceData data;
  final TransactionFilter filter;
  final ValueChanged<TransactionFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final people = <(TxPersonFilter, String, IconData)>[
      (TxPersonFilter.me, data.me.displayName, AppIcons.user),
      if (data.other != null)
        (TxPersonFilter.partner, data.other!.displayName, AppIcons.user),
    ];
    final types = <(TxTypeFilter, String, IconData)>[
      (TxTypeFilter.personal, l10n.txTypePersonal, AppIcons.user),
      if (data.isPaired)
        (TxTypeFilter.couple, l10n.txTypeCouple, AppIcons.users),
      (TxTypeFilter.transfer, l10n.txTypeTransfer, AppIcons.swap),
      (TxTypeFilter.income, l10n.txTypeIncome, AppIcons.arrowDownLeft),
      if (data.holdings.isNotEmpty)
        (TxTypeFilter.investment, l10n.txTypeInvest, AppIcons.chartUp),
    ];
    String labelOf<T>(List<(T, String, IconData)> entries, T value) =>
        entries.firstWhere((e) => e.$1 == value).$2;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (filter.hasFilters)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: BouncyTap(
                child: ActionChip(
                  avatar: const Icon(AppIcons.close, size: 16),
                  label: Text(l10n.txFilterReset),
                  onPressed: () {
                    Haptics.light();
                    onChanged(filter.cleared());
                  },
                ),
              ),
            ),
          if (people.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _MenuChip<TxPersonFilter>(
                label: filter.person == TxPersonFilter.all
                    ? l10n.txFilterPerson
                    : labelOf(people, filter.person),
                active: filter.person != TxPersonFilter.all,
                allLabel: l10n.txFilterAll,
                entries: people,
                onSelected: (p) =>
                    onChanged(filter.copyWith(person: p ?? TxPersonFilter.all)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _MenuChip<TxTypeFilter>(
              label: filter.type == TxTypeFilter.all
                  ? l10n.txFilterType
                  : labelOf(types, filter.type),
              active: filter.type != TxTypeFilter.all,
              allLabel: l10n.txFilterAll,
              entries: types,
              onSelected: (t) =>
                  onChanged(filter.copyWith(type: t ?? TxTypeFilter.all)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _MenuChip<Macroarea>(
              label: filter.macroarea?.shortLabel ?? l10n.commonMacroarea,
              active: filter.macroarea != null,
              allLabel: l10n.txFilterAllCategories,
              entries: [for (final m in Macroarea.values) (m, m.label, m.icon)],
              onSelected: (m) => onChanged(filter.copyWith(macroarea: m)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _MenuChip<String>(
              label: filter.accountId == null
                  ? l10n.txFilterAccount
                  : data.accountLabel(filter.accountId),
              active: filter.accountId != null,
              allLabel: l10n.txFilterAllAccounts,
              entries: [
                for (final a in data.accounts)
                  (
                    a.id,
                    a.isJoint
                        ? l10n.txJointAccountName(a.name)
                        : '${a.name} · ${data.nameOf(a.ownerId)}',
                    a.type.icon,
                  ),
              ],
              onSelected: (a) => onChanged(filter.copyWith(accountId: a)),
            ),
          ),
          _MenuChip<DateTime>(
            label: filter.month == null
                ? l10n.txFilterPeriod
                : Dates.month(filter.month!),
            active: filter.month != null,
            allLabel: l10n.txFilterAllTime,
            entries: [
              for (var i = 0; i < 12; i++)
                () {
                  final m = Dates.addMonths(
                    Dates.startOfMonth(Dates.today()),
                    -i,
                    preferredDay: 1,
                  );
                  return (m, Dates.month(m), AppIcons.today);
                }(),
            ],
            onSelected: (m) => onChanged(filter.copyWith(month: m)),
          ),
        ],
      ),
    );
  }
}

class _MenuChip<T> extends StatelessWidget {
  const _MenuChip({
    required this.label,
    required this.active,
    required this.allLabel,
    required this.entries,
    required this.onSelected,
  });

  final String label;
  final bool active;
  final String allLabel;
  final List<(T, String, IconData)> entries;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    // Indice -1 = "tutti" (un valore null chiuderebbe il menu senza selezione).
    return PopupMenuButton<int>(
      itemBuilder: (_) => [
        PopupMenuItem(value: -1, child: Text(allLabel)),
        for (var i = 0; i < entries.length; i++)
          PopupMenuItem(
            value: i,
            child: Row(
              children: [
                Icon(entries[i].$3, size: 18),
                const SizedBox(width: 10),
                Flexible(child: Text(entries[i].$2)),
              ],
            ),
          ),
      ],
      onOpened: Haptics.selection,
      onSelected: (i) {
        Haptics.selection();
        onSelected(i < 0 ? null : entries[i].$1);
      },
      child: Chip(
        label: Text(label),
        avatar: Icon(active ? AppIcons.funnel : AppIcons.expand, size: 18),
        backgroundColor: active ? context.colors.primaryContainer : null,
      ),
    );
  }
}
