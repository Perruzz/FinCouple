import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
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
              const EmptyState(
                icon: AppIcons.duoShopping,
                title: 'La vostra wishlist è vuota',
                message: 'Annotate acquisti per la casa o idee regalo: si trasformano in un obiettivo o in una spesa con un tocco.',
              )
            else ...[
              MutedBox(
                child: Row(
                  children: [
                    const Icon(AppIcons.duoHeart),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${open.length} desideri in lista',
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
                const SectionHeader('Realizzati'),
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
            label: const Text('Desiderio'),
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
                          'Regalo a sorpresa per ${forPartner.displayName}',
                        if (addedBy != null)
                          'Aggiunto da ${addedBy.displayName}',
                        if (item.convertedGoalId != null) 'Diventato obiettivo',
                        if (item.convertedTransactionId != null) 'Acquistato',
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
                    const PopupMenuItem(
                      value: 'goal',
                      child: Text('Trasforma in obiettivo'),
                    ),
                  if (!done)
                    const PopupMenuItem(
                      value: 'buy',
                      child: Text('Registra acquisto'),
                    ),
                  const PopupMenuItem(value: 'edit', child: Text('Modifica')),
                  const PopupMenuItem(value: 'delete', child: Text('Elimina')),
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
      showSnack(context, 'Dai un nome al desiderio');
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
              widget.item == null ? 'Nuovo desiderio' : 'Modifica desiderio',
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 14),
            SegmentedButton<WishlistType>(
              segments: [
                const ButtonSegment(
                  value: WishlistType.wishlist,
                  label: Text('Per noi'),
                  icon: Icon(AppIcons.duoHouse),
                ),
                if (widget.data.other != null)
                  ButtonSegment(
                    value: WishlistType.gift,
                    label: Text('Regalo per ${widget.data.other!.displayName}'),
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
                      '${widget.data.other?.displayName} non vedrà questo elemento.',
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
              decoration: const InputDecoration(labelText: 'Cosa desiderate?'),
            ),
            const SizedBox(height: 12),
            EuroField(
              label: 'Costo stimato',
              initialCents: _estimate,
              onChanged: (c) => _estimate = c,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Note o link (opzionale)',
              ),
            ),
            const SizedBox(height: 14),
            Text('Priorità', style: context.text.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('Alta')),
                ButtonSegment(value: 2, label: Text('Media')),
                ButtonSegment(value: 3, label: Text('Bassa')),
              ],
              selected: {_priority},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _save, child: const Text('Salva')),
            ),
            if (_estimate != null && _estimate! > 0) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Stima: ${Money.format(_estimate!)}',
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
