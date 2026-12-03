import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';
import '../data/ocr_service.dart';

/// Revisione dei dati estratti: l'utente conferma importo, data, esercente,
/// macroarea, conto da cui diminuire la liquidità e garanzia.
class ReceiptReviewScreen extends ConsumerWidget {
  const ReceiptReviewScreen({super.key, required this.scan});

  final ScanResult? scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (scan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: AppIcons.duoScan,
          title: 'Nessuna scansione da revisionare',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Conferma scontrino')),
      body: FinanceDataBuilder(
        builder: (context, data) => _ReviewForm(scan: scan!, data: data),
      ),
    );
  }
}

class _ReviewForm extends ConsumerStatefulWidget {
  const _ReviewForm({required this.scan, required this.data});

  final ScanResult scan;
  final FinanceData data;

  @override
  ConsumerState<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<_ReviewForm> {
  late int _total = widget.scan.parsed.totalCents ?? 0;
  late DateTime _date = widget.scan.parsed.date ?? Dates.today();
  late final TextEditingController _merchant = TextEditingController(
    text: widget.scan.parsed.merchant ?? '',
  );
  late Macroarea _category = widget.scan.parsed.category ?? Macroarea.shopping;
  String? _accountId;
  bool _shared = false;
  late bool _warranty = widget.scan.parsed.suggestWarranty;
  int _warrantyMonths = 24;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.data;
    final settings = ref.read(settingsControllerProvider);
    final writable = data.writableAccounts
        .where((a) => a.type.isLiquid)
        .toList();
    _accountId =
        writable.where((a) => a.id == settings.lastAccountId).firstOrNull?.id ??
        writable.where((a) => a.ownerId == data.me.id).firstOrNull?.id ??
        writable.firstOrNull?.id;
    _shared = data.accountById[_accountId]?.isJoint ?? false;
  }

  @override
  void dispose() {
    _merchant.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_total <= 0 || _accountId == null) {
      await Haptics.error();
      if (mounted) showSnack(context, 'Controlla importo e conto');
      return;
    }
    setState(() => _saving = true);
    final data = widget.data;
    final scan = widget.scan;
    final now = DateTime.now();
    try {
      final tx = await ref
          .read(transactionServiceProvider)
          .save(
            TransactionDraft(
              amountCents: _total,
              accountId: _accountId,
              date: _date,
              category: _category,
              merchant: _merchant.text,
              isShared: _shared && data.isPaired,
              splitMode: data.couple.splitMode,
              receiptId: scan.receiptId,
            ),
            data,
          );
      await ref
          .read(financeRepositoryProvider)
          .saveReceipt(
            Receipt(
              id: scan.receiptId,
              coupleId: data.couple.id,
              ownerId: data.me.id,
              transactionId: tx.id,
              merchant: _merchant.text.trim().isEmpty
                  ? null
                  : _merchant.text.trim(),
              totalCents: _total,
              purchaseDate: _date,
              category: _category.name,
              rawText: scan.parsed.rawText,
              localPath: scan.imagePath,
              warrantyMonths: _warranty ? _warrantyMonths : null,
              warrantyExpiresOn: _warranty
                  ? Dates.addMonths(_date, _warrantyMonths)
                  : null,
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (!mounted) return;
      await showCelebration(
        context,
        title: 'Scontrino archiviato',
        message: _warranty
            ? 'Ti ricorderemo la fine della garanzia il ${Dates.dayYear(Dates.addMonths(_date, _warrantyMonths))}.'
            : '${Money.format(_total)} registrati su ${data.accountLabel(_accountId)}.',
        icon: AppIcons.duoReceipt,
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Errore: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final parsed = widget.scan.parsed;
    if (_saving) return const LoadingView(message: 'Archivio lo scontrino…');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        AppCard(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: GestureDetector(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      child: InteractiveViewer(
                        child: Image.file(File(widget.scan.imagePath)),
                      ),
                    ),
                  ),
                  child: Image.file(
                    File(widget.scan.imagePath),
                    width: 84,
                    height: 110,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parsed.isEmpty
                          ? 'Testo non riconosciuto'
                          : 'Dati riconosciuti',
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      parsed.isEmpty
                          ? 'Inserisci i dati a mano: la foto resta comunque in archivio.'
                          : 'Affidabilità ${Money.percent(parsed.confidence)} · controlla prima di salvare.',
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: parsed.confidence,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EuroField(
                label: 'Totale',
                initialCents: _total,
                onChanged: (c) => _total = c ?? 0,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _merchant,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Esercente',
                  prefixIcon: Icon(AppIcons.store),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(AppIcons.duoCalendar),
                title: Text(Dates.full(_date)),
                subtitle: Text(
                  parsed.date == null
                      ? 'Data non trovata: impostata a oggi'
                      : 'Data letta dallo scontrino',
                ),
                trailing: const Icon(AppIcons.eventPlan),
                onTap: () async {
                  final picked = await pickDate(
                    context,
                    initial: _date,
                    last: Dates.today(),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Macroarea${parsed.category != null ? ' (suggerita: ${parsed.category!.shortLabel})' : ''}',
          style: context.text.labelLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in Macroarea.values)
              ChoiceChip(
                avatar: Icon(
                  m.icon,
                  size: 16,
                  color: m.colorFor(Theme.of(context).brightness),
                ),
                label: Text(m.shortLabel),
                selected: _category == m,
                onSelected: (_) => setState(() => _category = m),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Quale liquidità diminuire?', style: context.text.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final a in data.writableAccounts.where((a) => a.type.isLiquid))
              ChoiceChip(
                avatar: Icon(
                  a.type.icon,
                  size: 16,
                  color: accountColor(context, a, data),
                ),
                label: Text(
                  a.isJoint
                      ? '${a.name} · Nostro'
                      : '${a.name} · ${data.nameOf(a.ownerId)}',
                ),
                selected: _accountId == a.id,
                onSelected: (_) => setState(() {
                  _accountId = a.id;
                  _shared = a.isJoint || _shared;
                }),
              ),
          ],
        ),
        if (data.isPaired)
          AppSwitchTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Spesa di coppia'),
            subtitle: Text(data.splitModeLabel(data.couple.splitMode)),
            value: _shared,
            onChanged: (v) => setState(() => _shared = v),
          ),
        const SizedBox(height: 4),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSwitchTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(AppIcons.duoWarranty),
                title: const Text('Promemoria garanzia'),
                subtitle: Text(
                  parsed.suggestWarranty
                      ? 'Sembra un prodotto con garanzia legale'
                      : 'Elettronica, elettrodomestici…',
                ),
                value: _warranty,
                onChanged: (v) => setState(() => _warranty = v),
              ),
              if (_warranty) ...[
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 12, label: Text('12 mesi')),
                    ButtonSegment(value: 24, label: Text('24 mesi')),
                    ButtonSegment(value: 36, label: Text('36 mesi')),
                  ],
                  selected: {_warrantyMonths},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) =>
                      setState(() => _warrantyMonths = s.first),
                ),
                const SizedBox(height: 8),
                Text(
                  'Scadenza: ${Dates.dayYear(Dates.addMonths(_date, _warrantyMonths))}',
                  style: context.text.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(AppIcons.check),
          label: const Text('Salva spesa e scontrino'),
        ),
        if (parsed.rawText.isNotEmpty)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text('Testo riconosciuto', style: context.text.labelLarge),
              children: [
                MutedBox(
                  child: SelectableText(
                    parsed.rawText,
                    style: context.text.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (data.mode == DataMode.cloud)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'La foto compressa verrà caricata su Firebase Storage, nella cartella privata della coppia.',
              style: context.text.labelSmall,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
