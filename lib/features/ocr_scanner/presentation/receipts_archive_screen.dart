import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../data/ocr_service.dart';

/// Archivio scontrini e fatture ricercabile per macroarea, esercente o data.
class ReceiptsArchiveScreen extends ConsumerStatefulWidget {
  const ReceiptsArchiveScreen({super.key});

  @override
  ConsumerState<ReceiptsArchiveScreen> createState() =>
      _ReceiptsArchiveScreenState();
}

class _ReceiptsArchiveScreenState extends ConsumerState<ReceiptsArchiveScreen> {
  final _search = TextEditingController();
  String _query = '';
  Macroarea? _macroarea;
  bool _onlyWarranty = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _resetFilters() {
    Haptics.selection();
    _search.clear();
    setState(() {
      _query = '';
      _macroarea = null;
      _onlyWarranty = false;
    });
  }

  List<Receipt> _filter(FinanceData data) {
    final q = _query.trim().toLowerCase();
    return data.receipts.where((r) {
      if (_macroarea != null && r.macroarea != _macroarea) return false;
      if (_onlyWarranty && r.warrantyExpiresOn == null) return false;
      if (q.isEmpty) return true;
      final haystack = [
        r.merchant,
        r.note,
        r.rawText,
        r.macroarea?.label,
        if (r.purchaseDate != null) Dates.numeric(r.purchaseDate!),
        if (r.purchaseDate != null) Dates.month(r.purchaseDate!),
      ].whereType<String>().join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.receiptsArchiveTitle),
        actions: const [PrivacyEyeButton()],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-receipts',
        tooltip: context.l10n.quickScan,
        onPressed: () => context.push('/scanner'),
        child: const AppIcon(AppIcons.duoScan, size: 24),
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final items = _filter(data);
          final expiring = data.receipts
              .where(
                (r) =>
                    r.warrantyStatus(now: data.today) ==
                    WarrantyStatus.expiring,
              )
              .length;
          final brightness = Theme.of(context).brightness;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: [
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: context.l10n.receiptsSearchHint,
                  prefixIcon: const Icon(AppIcons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: context.l10n.commonClose,
                          icon: const Icon(AppIcons.close),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        avatar: const AppIcon(AppIcons.duoWarranty, size: 16),
                        label: Text(
                          expiring > 0
                              ? context.l10n.receiptsWarrantiesExpiring(expiring)
                              : context.l10n.receiptsWithWarranty,
                        ),
                        selected: _onlyWarranty,
                        onSelected: (v) {
                          Haptics.selection();
                          setState(() => _onlyWarranty = v);
                        },
                      ),
                    ),
                    for (final m in Macroarea.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          avatar: AppIcon(
                            m.icon,
                            size: 16,
                            color: m.colorFor(brightness),
                          ),
                          label: Text(m.shortLabel),
                          selected: _macroarea == m,
                          onSelected: (v) {
                            Haptics.selection();
                            setState(() => _macroarea = v ? m : null);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                EmptyState(
                  icon: data.receipts.isEmpty
                      ? AppIcons.duoReceipt
                      : AppIcons.duoSearch,
                  actionIcon: data.receipts.isEmpty
                      ? AppIcons.scan
                      : AppIcons.restart,
                  title: data.receipts.isEmpty
                      ? context.l10n.receiptsEmpty
                      : context.l10n.txNoResults,
                  message: data.receipts.isEmpty
                      ? context.l10n.receiptsEmptyHint
                      : null,
                  actionLabel: data.receipts.isEmpty
                      ? context.l10n.quickScan
                      : context.l10n.txResetFilters,
                  onAction: data.receipts.isEmpty
                      ? () => context.push('/scanner')
                      : _resetFilters,
                )
              else
                for (final (i, r) in items.indexed)
                  _ReceiptCard(
                    receipt: r,
                    data: data,
                  ).entrance(i, baseDelayMs: 25),
            ],
          );
        },
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.receipt, required this.data});

  final Receipt receipt;
  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final status = receipt.warrantyStatus(now: data.today);
    final fin = context.fin;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push('/receipts/${receipt.id}'),
        child: Row(
          children: [
            ReceiptThumbnail(receipt: receipt, size: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(receipt.displayTitle, style: context.text.titleSmall),
                  Text(
                    [
                      if (receipt.purchaseDate != null)
                        Dates.dayYear(receipt.purchaseDate!),
                      if (receipt.macroarea != null)
                        receipt.macroarea!.shortLabel,
                      if (receipt.note != null) receipt.note!,
                    ].join(' · '),
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (status != WarrantyStatus.none) ...[
                    const SizedBox(height: 6),
                    StatusPill(
                      switch (status) {
                        WarrantyStatus.active => context.l10n.txWarrantyUntil(
                          Dates.dayYear(receipt.warrantyExpiresOn!),
                        ),
                        WarrantyStatus.expiring =>
                          context.l10n.receiptsWarrantyExpiring(
                            Dates.countdown(receipt.warrantyExpiresOn!),
                          ),
                        WarrantyStatus.expired => context.l10n.receiptsWarrantyExpired,
                        WarrantyStatus.none => '',
                      },
                      color: switch (status) {
                        WarrantyStatus.active => fin.positive,
                        WarrantyStatus.expiring => fin.warning,
                        _ => fin.textSecondary,
                      },
                      icon: AppIcons.duoWarranty,
                    ),
                  ],
                ],
              ),
            ),
            if (receipt.totalCents != null)
              MoneyText(
                receipt.totalCents!,
                animate: false,
                style: context.text.titleSmall,
              ),
          ],
        ),
      ),
    );
  }
}

/// Miniatura della foto (o icona se non disponibile su questo telefono).
class ReceiptThumbnail extends ConsumerWidget {
  const ReceiptThumbnail({super.key, required this.receipt, this.size = 64});

  final Receipt receipt;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(receiptImageProvider(receipt.id));
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox.square(
        dimension: size,
        child: image.when(
          data: (file) => file == null
              ? ColoredBox(
                  color: context.fin.surfaceMuted,
                  child: Center(
                    child: AppIcon(
                      receipt.macroarea?.icon ?? AppIcons.duoReceipt,
                      size: 24,
                      color: context.fin.textSecondary,
                    ),
                  ),
                )
              : Image.file(
                  file,
                  fit: BoxFit.cover,
                  cacheWidth: (size * 3).round(),
                ),
          loading: () => ColoredBox(color: context.fin.surfaceMuted),
          error: (_, _) => ColoredBox(
            color: context.fin.surfaceMuted,
            child: const Icon(AppIcons.imageBroken),
          ),
        ),
      ),
    );
  }
}
