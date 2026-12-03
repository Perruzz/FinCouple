import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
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
import 'quick_add_sheet.dart';
import 'transaction_tile.dart';

enum _OwnerFilter { all, mine, partner, shared }

/// Elenco dei movimenti con ricerca, filtri e raggruppamento per giorno.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();
  String _query = '';
  Macroarea? _macroarea;
  String? _accountId;
  _OwnerFilter _owner = _OwnerFilter.all;
  DateTime? _month;
  bool _showSearch = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<FinTransaction> _filter(FinanceData data) {
    final q = _query.trim().toLowerCase();
    return data.transactions.where((t) {
      if (_macroarea != null && t.macroarea != _macroarea) return false;
      if (_accountId != null &&
          t.accountId != _accountId &&
          t.toAccountId != _accountId) {
        return false;
      }
      if (_month != null && !Dates.isSameMonth(t.occurredOn, _month!)) {
        return false;
      }
      switch (_owner) {
        case _OwnerFilter.all:
          break;
        case _OwnerFilter.mine:
          if (t.isShared || data.ownerOf(t) != data.me.id) return false;
        case _OwnerFilter.partner:
          if (t.isShared || data.ownerOf(t) != data.other?.id) return false;
        case _OwnerFilter.shared:
          if (!t.isShared) return false;
      }
      if (q.isEmpty) return true;
      final haystack = [
        t.merchant,
        t.note,
        t.subcategory,
        if (t.subcategory != null) Macroarea.subcategoryLabel(t.subcategory!),
        t.macroarea?.label,
        data.accountLabel(t.accountId),
      ].whereType<String>().join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  bool get _hasFilters =>
      _macroarea != null ||
      _accountId != null ||
      _owner != _OwnerFilter.all ||
      _month != null;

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
          final items = _filter(data);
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

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                title: Text(context.l10n.navTransactions),
                actions: [
                  IconButton(
                    tooltip: context.l10n.txSearch,
                    icon: Icon(
                      _showSearch ? AppIcons.searchOff : AppIcons.search,
                    ),
                    onPressed: () => setState(() {
                      _showSearch = !_showSearch;
                      if (!_showSearch) {
                        _search.clear();
                        _query = '';
                      }
                    }),
                  ),
                  IconButton(
                    tooltip: context.l10n.receiptsArchiveTitle,
                    icon: const Icon(AppIcons.duoReceipt),
                    onPressed: () => context.push('/receipts'),
                  ),
                  IconButton(
                    tooltip: context.l10n.analyticsTitle,
                    icon: const Icon(AppIcons.duoReport),
                    onPressed: () => context.push('/analytics'),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Column(
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        child: _showSearch
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: TextField(
                                  controller: _search,
                                  autofocus: true,
                                  decoration: InputDecoration(
                                    hintText: context.l10n.txSearchHint,
                                    prefixIcon: const Icon(AppIcons.search),
                                  ),
                                  onChanged: (v) => setState(() => _query = v),
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                      _FilterBar(
                        data: data,
                        macroarea: _macroarea,
                        accountId: _accountId,
                        owner: _owner,
                        month: _month,
                        onMacroarea: (m) => setState(() => _macroarea = m),
                        onAccount: (a) => setState(() => _accountId = a),
                        onOwner: (o) => setState(() => _owner = o),
                        onMonth: (m) => setState(() => _month = m),
                        onClear: _hasFilters
                            ? () => setState(() {
                                _macroarea = null;
                                _accountId = null;
                                _owner = _OwnerFilter.all;
                                _month = null;
                              })
                            : null,
                      ),
                      const SizedBox(height: 10),
                      MutedBox(
                        child: Row(
                          children: [
                            Expanded(
                              child: _Total(
                                label: context.l10n.chartExpenses,
                                cents: -totalOut,
                                color: context.colors.onSurface,
                              ),
                            ),
                            Expanded(
                              child: _Total(
                                label: context.l10n.chartIncome,
                                cents: totalIn,
                                color: context.fin.positive,
                              ),
                            ),
                            Expanded(
                              child: _Total(
                                label: context.l10n.navTransactions,
                                count: items.length,
                              ),
                            ),
                          ],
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
                    icon: _hasFilters || _query.isNotEmpty
                        ? AppIcons.duoSearch
                        : AppIcons.duoReceipt,
                    title: _hasFilters || _query.isNotEmpty
                        ? context.l10n.txNoResults
                        : context.l10n.txNoneYet,
                    message: _hasFilters || _query.isNotEmpty
                        ? context.l10n.txNoResultsHint
                        : context.l10n.txNoneYetHint,
                    actionLabel: _hasFilters || _query.isNotEmpty
                        ? null
                        : context.l10n.txAddExpense,
                    onAction: () => showQuickAdd(context),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 120),
                  sliver: SliverList.builder(
                    itemCount: days.length,
                    itemBuilder: (context, i) {
                      final day = days[i];
                      final dayItems = groups[day]!;
                      final dayTotal = dayItems
                          .where((t) => t.kind == TxKind.expense)
                          .fold<int>(0, (s, t) => s + t.amountCents);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 14, 8, 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    Dates.isSameDay(day, Dates.today()) ||
                                            Dates.isSameDay(
                                              day,
                                              Dates.addDays(Dates.today(), -1),
                                            )
                                        ? Dates.relative(day)
                                        : Dates.full(day),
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
                          for (final t in dayItems)
                            _DismissibleTile(
                              key: ValueKey(t.id),
                              tx: t,
                              data: data,
                            ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DismissibleTile extends ConsumerWidget {
  const _DismissibleTile({super.key, required this.tx, required this.data});

  final FinTransaction tx;
  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tile = TransactionTile(
      tx: tx,
      data: data,
      showDate: false,
      onTap: () => context.push('/transactions/${tx.id}'),
    );
    final canDelete =
        data.mode != DataMode.cloud ||
        tx.partnerId == data.me.id ||
        data.writableAccounts.any((a) => a.id == tx.accountId);
    if (!canDelete) return tile;
    return Dismissible(
      key: ValueKey('dismiss-${tx.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: context.colors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(AppIcons.delete, color: context.colors.onErrorContainer),
      ),
      confirmDismiss: (_) async {
        await Haptics.medium();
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
    required this.macroarea,
    required this.accountId,
    required this.owner,
    required this.month,
    required this.onMacroarea,
    required this.onAccount,
    required this.onOwner,
    required this.onMonth,
    required this.onClear,
  });

  final FinanceData data;
  final Macroarea? macroarea;
  final String? accountId;
  final _OwnerFilter owner;
  final DateTime? month;
  final ValueChanged<Macroarea?> onMacroarea;
  final ValueChanged<String?> onAccount;
  final ValueChanged<_OwnerFilter> onOwner;
  final ValueChanged<DateTime?> onMonth;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final ownerLabels = {
      _OwnerFilter.all: context.l10n.txFilterAll,
      _OwnerFilter.mine: context.l10n.txFilterMine,
      if (data.other != null)
        _OwnerFilter.partner: context.l10n.accountsOf(data.other!.displayName),
      _OwnerFilter.shared: context.l10n.txShared,
    };
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (onClear != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: BouncyTap(
                child: ActionChip(
                  avatar: const Icon(AppIcons.close, size: 16),
                  label: Text(context.l10n.txFilterReset),
                  onPressed: () {
                    Haptics.light();
                    onClear!();
                  },
                ),
              ),
            ),
          for (final entry in ownerLabels.entries)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: BouncyTap(
                child: ChoiceChip(
                  label: Text(entry.value),
                  selected: owner == entry.key,
                  onSelected: (_) {
                    Haptics.selection();
                    onOwner(entry.key);
                  },
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _MenuChip<Macroarea>(
              label: macroarea?.shortLabel ?? context.l10n.commonMacroarea,
              active: macroarea != null,
              allLabel: context.l10n.txFilterAllCategories,
              entries: [for (final m in Macroarea.values) (m, m.label, m.icon)],
              onSelected: onMacroarea,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _MenuChip<String>(
              label: accountId == null
                  ? context.l10n.txFilterAccount
                  : data.accountLabel(accountId),
              active: accountId != null,
              allLabel: context.l10n.txFilterAllAccounts,
              entries: [
                for (final a in data.accounts)
                  (
                    a.id,
                    a.isJoint
                        ? context.l10n.txJointAccountName(a.name)
                        : '${a.name} · ${data.nameOf(a.ownerId)}',
                    a.type.icon,
                  ),
              ],
              onSelected: onAccount,
            ),
          ),
          _MenuChip<DateTime>(
            label: month == null ? context.l10n.txFilterPeriod : Dates.month(month!),
            active: month != null,
            allLabel: context.l10n.txFilterAllTime,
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
            onSelected: onMonth,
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
        avatar: const Icon(AppIcons.expand, size: 18),
        backgroundColor: active ? context.colors.primaryContainer : null,
      ),
    );
  }
}
