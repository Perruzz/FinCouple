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
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../../goals_pac/presentation/goal_form_sheet.dart';
import '../../transactions/application/transaction_service.dart';
import '../../transactions/presentation/quick_add_sheet.dart';

/// Wishlist collaborativa e idee regalo (nascoste al destinatario).
class WishlistTab extends ConsumerWidget {
  const WishlistTab({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = data.wishlist
        .where((w) => w.listType != WishlistType.shopping)
        .toList();
    final open = items.where((w) => !w.isDone && !w.isConverted).toList();
    final closed = items.where((w) => w.isDone || w.isConverted).toList();
    final total = open.fold<int>(0, (s, w) => s + (w.estimatedCents ?? 0));

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          children: [
            if (items.isEmpty)
              EmptyState(
                icon: AppIcons.duoShopping,
                title: context.l10n.wishlistEmpty,
                message: context.l10n.wishlistEmptyHint,
              )
            else ...[
              MutedBox(
                child: Row(
                  children: [
                    const Icon(AppIcons.duoHeart),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.wishlistCount(open.length),
                        style: context.text.titleSmall,
                      ),
                    ),
                    MoneyText(
                      total,
                      decimals: false,
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final (i, item) in open.indexed)
                _WishCard(item: item, data: data).entrance(i),
              if (closed.isNotEmpty) ...[
                SectionHeader(context.l10n.wishlistDone),
                for (final item in closed) _WishCard(item: item, data: data),
              ],
            ],
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'fab-wishlist',
            onPressed: () => showWishlistForm(context, data),
            icon: const Icon(AppIcons.add),
            label: Text(context.l10n.wishlistFab),
          ),
        ),
      ],
    );
  }
}

class _WishCard extends ConsumerWidget {
  const _WishCard({required this.item, required this.data});

  final WishlistItem item;
  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(financeRepositoryProvider);
    final forPartner = data.partnerById(item.forPartnerId);
    final addedBy = data.partnerById(item.addedBy);
    final done = item.isDone || item.isConverted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Opacity(
          opacity: done ? 0.55 : 1,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color:
                      (item.listType == WishlistType.gift
                              ? context.fin.partnerB
                              : context.colors.primary)
                          .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item.listType.icon,
                  color: item.listType == WishlistType.gift
                      ? context.fin.partnerB
                      : context.colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: context.text.titleSmall?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (forPartner != null)
                          context.l10n.wishlistSurpriseFor(
                            forPartner.displayName,
                          ),
                        if (addedBy != null)
                          context.l10n.wishlistAddedBy(addedBy.displayName),
                        if (item.convertedGoalId != null)
                          context.l10n.wishlistBecameGoal,
                        if (item.convertedTransactionId != null)
                          context.l10n.wishlistBought,
                        if (item.note != null) item.note!,
                      ].join(' · '),
                      style: context.text.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (item.estimatedCents != null)
                MoneyText(
                  item.estimatedCents!,
                  decimals: false,
                  style: context.text.titleSmall,
                ),
              PopupMenuButton<String>(
                onSelected: (action) async {
                  switch (action) {
                    case 'goal':
                      final goal = await showGoalForm(
                        context,
                        name: item.title,
                        targetCents: item.estimatedCents,
                        couple: item.listType != WishlistType.gift,
                      );
                      if (goal != null) {
                        await repo.saveWishlistItem(
                          item.copyWith(convertedGoalId: goal.id),
                        );
                      }
                    case 'buy':
                      if (!context.mounted) return;
                      final tx = await showQuickAdd(
                        context,
                        initial: TransactionDraft(
                          amountCents: item.estimatedCents ?? 0,
                          merchant: item.title,
                          category: item.listType == WishlistType.gift
                              ? Macroarea.shopping
                              : Macroarea.casa,
                          subcategory: item.listType == WishlistType.gift
                              ? 'Regali'
                              : null,
                          isShared: item.listType == WishlistType.wishlist,
                        ),
                      );
                      if (tx != null) {
                        await repo.saveWishlistItem(
                          item.copyWith(
                            convertedTransactionId: tx.id,
                            isDone: true,
                          ),
                        );
                      }
                    case 'edit':
                      if (context.mounted) {
                        await showWishlistForm(context, data, item: item);
                      }
                    case 'delete':
                      await Haptics.medium();
                      await repo.deleteWishlistItem(item);
                  }
                },
                itemBuilder: (_) => [
                  if (!done)
                    PopupMenuItem(
                      value: 'goal',
                      child: Text(context.l10n.wishlistToGoal),
                    ),
                  if (!done)
                    PopupMenuItem(
                      value: 'buy',
                      child: Text(context.l10n.wishlistRecordPurchase),
                    ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(context.l10n.commonEdit),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(context.l10n.commonDelete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form per aggiungere/modificare un desiderio o un'idea regalo.
Future<void> showWishlistForm(
  BuildContext context,
  FinanceData data, {
  WishlistItem? item,
}) {
  return showAppSheet<void>(
    context,
    builder: (_) => _WishlistForm(data: data, item: item),
  );
}

class _WishlistForm extends ConsumerStatefulWidget {
  const _WishlistForm({required this.data, this.item});

  final FinanceData data;
  final WishlistItem? item;

  @override
  ConsumerState<_WishlistForm> createState() => _WishlistFormState();
}

class _WishlistFormState extends ConsumerState<_WishlistForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.item?.title ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.item?.note ?? '',
  );
  late int? _estimate = widget.item?.estimatedCents;
  late WishlistType _type = widget.item?.listType ?? WishlistType.wishlist;
  late int _priority = widget.item?.priority ?? 2;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      showSnack(context, context.l10n.wishlistNameRequired);
      return;
    }
    final data = widget.data;
    final now = DateTime.now();
    final forPartner = _type == WishlistType.gift ? data.other?.id : null;
    final item =
        widget.item?.copyWith(
          listType: _type,
          title: _title.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          estimatedCents: _estimate,
          priority: _priority,
          forPartnerId: forPartner,
        ) ??
        WishlistItem(
          id: Ids.newId(),
          coupleId: data.couple.id,
          addedBy: data.me.id,
          listType: _type,
          title: _title.text.trim(),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          estimatedCents: _estimate,
          priority: _priority,
          forPartnerId: forPartner,
          isDone: false,
          createdAt: now,
          updatedAt: now,
        );
    await ref.read(financeRepositoryProvider).saveWishlistItem(item);
    await Haptics.success();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.item == null
                  ? context.l10n.wishlistNew
                  : context.l10n.wishlistEdit,
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 14),
            SegmentedButton<WishlistType>(
              segments: [
                ButtonSegment(
                  value: WishlistType.wishlist,
                  label: Text(context.l10n.wishlistForUs),
                  icon: const Icon(AppIcons.duoHouse),
                ),
                if (widget.data.other != null)
                  ButtonSegment(
                    value: WishlistType.gift,
                    label: Text(
                      context.l10n.wishlistGiftFor(widget.data.other!.displayName),
                    ),
                    icon: const Icon(AppIcons.duoGift),
                  ),
              ],
              selected: {_type},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            if (_type == WishlistType.gift) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    AppIcons.eyeSlash,
                    size: 16,
                    color: context.fin.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      context.l10n.wishlistHiddenFrom(
                        widget.data.other?.displayName ??
                            context.l10n.commonPartner,
                      ),
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _title,
              autofocus: widget.item == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: context.l10n.wishlistWhat,
              ),
            ),
            const SizedBox(height: 12),
            EuroField(
              label: context.l10n.wishlistEstimate,
              initialCents: _estimate,
              onChanged: (c) => _estimate = c,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: InputDecoration(
                labelText: context.l10n.wishlistNotes,
              ),
            ),
            const SizedBox(height: 14),
            Text(context.l10n.goalFormPriority, style: context.text.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 1,
                  label: Text(context.l10n.goalPriorityHigh),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text(context.l10n.goalPriorityMedium),
                ),
                ButtonSegment(
                  value: 3,
                  label: Text(context.l10n.goalPriorityLow),
                ),
              ],
              selected: {_priority},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(context.l10n.commonSave),
              ),
            ),
            if (_estimate != null && _estimate! > 0) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  context.l10n.wishlistEstimateValue(Money.format(_estimate!)),
                  style: context.text.bodySmall,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
