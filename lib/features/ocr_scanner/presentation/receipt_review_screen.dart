import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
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
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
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
        body: EmptyState(
          icon: AppIcons.duoScan,
          title: context.l10n.reviewNothing,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reviewTitle)),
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
  bool _saved = false;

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
    if (!_saved) {
      unawaited(deleteReceiptFile(widget.scan.imagePath));
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_total <= 0 || _accountId == null) {
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.reviewCheckFields);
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
      _saved = true;
      if (!mounted) return;
      await showCelebration(
        context,
        title: context.l10n.reviewSavedTitle,
        message: _warranty
            ? context.l10n.reviewSavedWarranty(
                Dates.dayYear(Dates.addMonths(_date, _warrantyMonths)),
              )
            : context.l10n.reviewSavedAmount(
                context.money(_total),
                data.accountLabel(_accountId),
              ),
        icon: AppIcons.duoReceipt,
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, context.l10n.settingsSyncError('$e'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final parsed = widget.scan.parsed;
    if (_saving) return LoadingView(message: context.l10n.reviewSaving);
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
                    builder: (dialogContext) => Dialog.fullscreen(
                      backgroundColor: Colors.black,
                      child: SafeArea(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: InteractiveViewer(
                                maxScale: 5,
                                child: Image.file(
                                  File(widget.scan.imagePath),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: IconButton.filledTonal(
                                tooltip: context.l10n.commonClose,
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                                icon: const Icon(AppIcons.close),
                              ),
                            ),
                          ],
                        ),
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
                          ? context.l10n.reviewNotRecognized
                          : context.l10n.reviewRecognized,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      parsed.isEmpty
                          ? context.l10n.reviewManual
                          : context.l10n.reviewConfidence(
                              Money.percent(parsed.confidence),
                            ),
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
                label: context.l10n.receiptTotal,
                initialCents: _total,
                onChanged: (c) => _total = c ?? 0,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _merchant,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: context.l10n.receiptMerchant,
                  prefixIcon: const Icon(AppIcons.store),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: AppIcon(
                  AppIcons.duoCalendar,
                  size: 22,
                  color: context.colors.primary,
                ),
                title: Text(Dates.full(_date)),
                subtitle: Text(
                  parsed.date == null
                      ? context.l10n.reviewDateMissing
                      : context.l10n.reviewDateRead,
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
          parsed.category != null
              ? context.l10n.reviewSuggestedCategory(
                  parsed.category!.shortLabel,
                )
              : context.l10n.commonMacroarea,
          style: context.text.labelLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in Macroarea.values)
              ChoiceChip(
                avatar: AppIcon(
                  m.icon,
                  size: 16,
                  color: m.colorFor(Theme.of(context).brightness),
                ),
                label: Text(m.shortLabel),
                selected: _category == m,
                onSelected: (_) {
                  Haptics.selection();
                  setState(() => _category = m);
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(context.l10n.reviewWhichAccount, style: context.text.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final a in data.writableAccounts.where((a) => a.type.isLiquid))
              ChoiceChip(
                avatar: AppIcon(
                  a.type.icon,
                  size: 16,
                  color: accountColor(context, a, data),
                ),
                label: Text(
                  a.isJoint
                      ? '${a.name} · ${context.l10n.commonOurs}'
                      : '${a.name} · ${data.nameOf(a.ownerId)}',
                ),
                selected: _accountId == a.id,
                onSelected: (_) {
                  Haptics.selection();
                  setState(() {
                    final prevJoint = data.accountById[_accountId]?.isJoint ?? false;
                    _accountId = a.id;
                    if (a.isJoint) {
                      _shared = true;
                    } else if (prevJoint) {
                      _shared = false;
                    }
                  });
                },
              ),
          ],
        ),
        if (data.isPaired)
          AppSwitchTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.recurringCoupleExpense),
            subtitle: Text(data.splitModeLabel(data.couple.splitMode)),
            value: _shared || data.accountById[_accountId]?.isJoint == true,
            onChanged: data.accountById[_accountId]?.isJoint == true
                ? null
                : (v) => setState(() => _shared = v),
          ),
        const SizedBox(height: 4),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSwitchTile(
                contentPadding: EdgeInsets.zero,
                secondary: AppIcon(
                  AppIcons.duoWarranty,
                  size: 22,
                  color: context.colors.primary,
                ),
                title: Text(context.l10n.reviewWarranty),
                subtitle: Text(
                  parsed.suggestWarranty
                      ? context.l10n.reviewWarrantySuggested
                      : context.l10n.reviewWarrantyHint,
                ),
                value: _warranty,
                onChanged: (v) => setState(() => _warranty = v),
              ),
              if (_warranty) ...[
                SegmentedButton<int>(
                  segments: [
                    for (final months in const [12, 24, 36])
                      ButtonSegment(
                        value: months,
                        label: Text(context.l10n.reviewMonths(months)),
                      ),
                  ],
                  selected: {_warrantyMonths},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) =>
                      setState(() => _warrantyMonths = s.first),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.reviewWarrantyExpiry(
                    Dates.dayYear(Dates.addMonths(_date, _warrantyMonths)),
                  ),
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
          label: Text(context.l10n.reviewSave),
        ),
        if (parsed.rawText.isNotEmpty)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text(
                context.l10n.reviewRawText,
                style: context.text.labelLarge,
              ),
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
              context.l10n.reviewCloudNote,
              style: context.text.labelSmall,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
