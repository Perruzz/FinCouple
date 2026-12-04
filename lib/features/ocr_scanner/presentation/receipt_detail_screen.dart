import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/sheets.dart';
import '../data/ocr_service.dart';

/// Dettaglio scontrino: foto con zoom, dati, garanzia e movimento collegato.
class ReceiptDetailScreen extends ConsumerWidget {
  const ReceiptDetailScreen({super.key, required this.receiptId});

  final String receiptId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.receiptDefaultTitle),
        actions: const [PrivacyEyeButton()],
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final receipt = data.receipts
              .where((r) => r.id == receiptId)
              .firstOrNull;
          if (receipt == null) {
            return EmptyState(
              icon: AppIcons.duoArchive,
              title: context.l10n.receiptUnavailable,
            );
          }
          return _Body(receipt: receipt, data: data);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.receipt, required this.data});

  final Receipt receipt;
  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(receiptImageProvider(receipt.id));
    final status = receipt.warrantyStatus(now: data.today);
    final tx = data.transactionById(receipt.transactionId);
    final fin = context.fin;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 320,
            child: image.when(
              data: (file) => file == null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.imageBroken,
                            size: 48,
                            color: fin.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.receiptPhotoUnavailable,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    )
                  : InteractiveViewer(
                      maxScale: 5,
                      child: Image.file(file, fit: BoxFit.contain),
                    ),
              loading: () =>
                  LoadingView(message: context.l10n.receiptLoadingPhoto),
              error: (e, _) =>
                  Center(child: Text(context.l10n.settingsSyncError('$e'))),
            ),
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                label: context.l10n.receiptMerchant,
                icon: AppIcons.store,
                value: Text(receipt.displayTitle),
              ),
              if (receipt.totalCents != null)
                InfoRow(
                  label: context.l10n.receiptTotal,
                  icon: AppIcons.euro,
                  value: Text(context.money(receipt.totalCents!)),
                ),
              if (receipt.purchaseDate != null)
                InfoRow(
                  label: context.l10n.commonDate,
                  icon: AppIcons.duoCalendar,
                  value: Text(Dates.dayYear(receipt.purchaseDate!)),
                ),
              if (receipt.macroarea != null)
                InfoRow(
                  label: context.l10n.commonMacroarea,
                  icon: receipt.macroarea!.icon,
                  value: Text(receipt.macroarea!.label),
                ),
              InfoRow(
                label: context.l10n.receiptArchivedBy,
                icon: AppIcons.user,
                value: Text(data.nameOf(receipt.ownerId)),
              ),
              if (receipt.note != null)
                InfoRow(
                  label: context.l10n.txNoteLabel,
                  icon: AppIcons.notes,
                  value: Text(receipt.note!),
                ),
            ],
          ),
        ),
        if (status != WarrantyStatus.none) ...[
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIcon(
                      AppIcons.duoWarranty,
                      size: 22,
                      color: status == WarrantyStatus.expired
                          ? fin.textSecondary
                          : fin.positive,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.receiptWarrantyMonths(
                          receipt.warrantyMonths ?? 0,
                        ),
                        style: context.text.titleSmall,
                      ),
                    ),
                    StatusPill(
                      status == WarrantyStatus.expired
                          ? context.l10n.receiptExpired
                          : Dates.countdown(receipt.warrantyExpiresOn!),
                      color: status == WarrantyStatus.expiring
                          ? fin.warning
                          : (status == WarrantyStatus.expired
                                ? fin.textSecondary
                                : fin.positive),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AnimatedProgressBar(
                  value: receipt.warrantyElapsed(now: data.today),
                  color: status == WarrantyStatus.expiring
                      ? fin.warning
                      : context.colors.primary,
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.receiptExpiresOn(
                    Dates.dayYear(receipt.warrantyExpiresOn!),
                  ),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
        ],
        if (tx != null) ...[
          const SizedBox(height: 14),
          AppCard(
            onTap: () => context.push('/transactions/${tx.id}'),
            child: Row(
              children: [
                const Icon(AppIcons.link),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.l10n.receiptLinkedTx(
                      tx.title,
                      data.accountLabel(tx.accountId),
                    ),
                  ),
                ),
                const Icon(AppIcons.chevronRight),
              ],
            ),
          ),
        ],
        if (receipt.rawText != null && receipt.rawText!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text(
                context.l10n.receiptOcrText,
                style: context.text.labelLarge,
              ),
              children: [
                MutedBox(
                  child: SelectableText(
                    receipt.rawText!,
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (receipt.ownerId == data.me.id)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.error,
            ),
            onPressed: () async {
              final ok = await confirmAction(
                context,
                title: context.l10n.receiptDeleteConfirm,
                message: context.l10n.receiptDeleteMessage,
                destructive: true,
                confirmLabel: context.l10n.commonDelete,
              );
              if (!ok) return;
              await ref.read(financeRepositoryProvider).deleteReceipt(receipt);
              if (context.mounted) context.pop();
            },
            icon: const Icon(AppIcons.delete),
            label: Text(context.l10n.receiptDelete),
          ),
      ],
    );
  }
}
