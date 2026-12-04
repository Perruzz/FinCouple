import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';
import '../../transactions/presentation/quick_add_sheet.dart';

/// Lista della spesa condivisa in tempo reale.
class ShoppingTab extends ConsumerStatefulWidget {
  const ShoppingTab({super.key, required this.data});

  final FinanceData data;

  @override
  ConsumerState<ShoppingTab> createState() => _ShoppingTabState();
}

class _ShoppingTabState extends ConsumerState<ShoppingTab> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final title = _input.text.trim();
    if (title.isEmpty) return;
    final now = DateTime.now();
    await ref
        .read(financeRepositoryProvider)
        .saveWishlistItem(
          WishlistItem(
            id: Ids.newId(),
            coupleId: widget.data.couple.id,
            addedBy: widget.data.me.id,
            listType: WishlistType.shopping,
            title: title,
            priority: 2,
            isDone: false,
            createdAt: now,
            updatedAt: now,
          ),
        );
    _input.clear();
    await Haptics.light();
  }

  Future<void> _registerPurchase(List<WishlistItem> done) async {
    final tx = await showQuickAdd(
      context,
      initial: TransactionDraft(
        category: Macroarea.alimentari,
        subcategory: 'Supermercato',
        note: done.map((w) => w.title).join(', '),
        isShared: true,
      ),
    );
    if (tx == null) return;
    final repo = ref.read(financeRepositoryProvider);
    for (final item in done) {
      await repo.deleteWishlistItem(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.data.wishlist
        .where((w) => w.listType == WishlistType.shopping)
        .toList();
    final todo = items.where((w) => !w.isDone).toList();
    final done = items.where((w) => w.isDone).toList();
    final repo = ref.read(financeRepositoryProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: context.l10n.shoppingAddHint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              IconButton.filled(
                tooltip: context.l10n.commonAdd,
                onPressed: _add,
                icon: const Icon(AppIcons.add),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          EmptyState(
            icon: AppIcons.duoBasket,
            title: context.l10n.shoppingEmpty,
            message: context.l10n.shoppingEmptyHint,
          )
        else ...[
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final item in [...todo, ...done])
                  CheckboxListTile(
                    key: ValueKey(item.id),
                    value: item.isDone,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      item.title,
                      style: TextStyle(
                        decoration: item.isDone
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.isDone ? context.fin.textSecondary : null,
                      ),
                    ),
                    subtitle: Text(
                      context.l10n.shoppingAddedBy(
                        widget.data.nameOf(item.addedBy),
                      ),
                      style: context.text.labelSmall,
                    ),
                    secondary: IconButton(
                      tooltip: context.l10n.commonDelete,
                      icon: const Icon(AppIcons.close, size: 18),
                      onPressed: () async {
                        await Haptics.medium();
                        await repo.deleteWishlistItem(item);
                        if (!context.mounted) return;
                        showSnack(
                          context,
                          context.l10n.shoppingItemRemoved,
                          actionLabel: context.l10n.commonUndo,
                          onAction: () => repo.saveWishlistItem(item),
                        );
                      },
                    ),
                    onChanged: (v) {
                      Haptics.selection();
                      repo.saveWishlistItem(item.copyWith(isDone: v ?? false));
                    },
                  ),
              ],
            ),
          ),
          if (done.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final cleared = List<WishlistItem>.of(done);
                      await Haptics.medium();
                      for (final item in cleared) {
                        await repo.deleteWishlistItem(item);
                      }
                      if (!context.mounted) return;
                      showSnack(
                        context,
                        context.l10n.shoppingCleared(cleared.length),
                        actionLabel: context.l10n.commonUndo,
                        onAction: () async {
                          for (final item in cleared) {
                            await repo.saveWishlistItem(item);
                          }
                        },
                      );
                    },
                    child: FittedIconLabel(
                      icon: AppIcons.broom,
                      label: context.l10n.shoppingClearDone,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _registerPurchase(done),
                    child: FittedIconLabel(
                      icon: AppIcons.cartCheckout,
                      label: context.l10n.shoppingRecord,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
