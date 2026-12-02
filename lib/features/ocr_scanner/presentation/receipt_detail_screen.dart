import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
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
      appBar: AppBar(title: const Text('Scontrino')),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final receipt = data.receipts
              .where((r) => r.id == receiptId)
              .firstOrNull;
          if (receipt == null) {
            return const EmptyState(
              emoji: '🗂️',
              title: 'Scontrino non disponibile',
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
                            Icons.image_not_supported_rounded,
                            size: 48,
                            color: fin.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Foto non disponibile su questo telefono',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    )
                  : InteractiveViewer(
                      maxScale: 5,
                      child: Image.file(file, fit: BoxFit.contain),
                    ),
              loading: () => const LoadingView(message: 'Carico la foto…'),
              error: (e, _) => Center(child: Text('Errore: $e')),
            ),
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                label: 'Esercente',
                icon: Icons.storefront_rounded,
                value: Text(receipt.displayTitle),
              ),
              if (receipt.totalCents != null)
                InfoRow(
                  label: 'Totale',
                  icon: Icons.euro_rounded,
                  value: Text(Money.format(receipt.totalCents!)),
                ),
              if (receipt.purchaseDate != null)
                InfoRow(
                  label: 'Data',
                  icon: Icons.event_rounded,
                  value: Text(Dates.dayYear(receipt.purchaseDate!)),
                ),
              if (receipt.macroarea != null)
                InfoRow(
                  label: 'Macroarea',
                  icon: receipt.macroarea!.icon,
                  value: Text(receipt.macroarea!.label),
                ),
              InfoRow(
                label: 'Archiviato da',
                icon: Icons.person_rounded,
                value: Text(data.nameOf(receipt.ownerId)),
              ),
              if (receipt.note != null)
                InfoRow(
                  label: 'Note',
                  icon: Icons.notes_rounded,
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
                    Icon(
                      Icons.verified_user_rounded,
                      color: status == WarrantyStatus.expired
                          ? fin.textSecondary
                          : fin.positive,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Garanzia ${receipt.warrantyMonths} mesi',
                        style: context.text.titleSmall,
                      ),
                    ),
                    StatusPill(
                      status == WarrantyStatus.expired
                          ? 'Scaduta'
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
                  'Scade il ${Dates.dayYear(receipt.warrantyExpiresOn!)}',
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
                const Icon(Icons.link_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Movimento collegato: ${tx.title} · ${data.accountLabel(tx.accountId)}',
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
        if (receipt.rawText != null && receipt.rawText!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text('Testo OCR', style: context.text.labelLarge),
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
                title: 'Eliminare lo scontrino?',
                message: 'Il movimento collegato resterà nello storico.',
                destructive: true,
                confirmLabel: 'Elimina',
              );
              if (!ok) return;
              await ref.read(financeRepositoryProvider).deleteReceipt(receipt);
              if (context.mounted) context.pop();
            },
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Elimina scontrino'),
          ),
      ],
    );
  }
}
