import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/amount_keypad.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';
import '../../ocr_scanner/domain/receipt_parser.dart';
import '../application/transaction_service.dart';

/// Apre l'inserimento rapido. Con [convertFrom] converte una spesa
/// programmata ("Da Definire") nella spesa reale.
Future<FinTransaction?> showQuickAdd(
  BuildContext context, {
  TransactionDraft? initial,
  ScheduledExpense? convertFrom,
}) {
  return showAppSheet<FinTransaction>(
    context,
    expand: true,
    builder: (_) => QuickAddSheet(initial: initial, convertFrom: convertFrom),
  );
}

class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key, this.initial, this.convertFrom});

  final TransactionDraft? initial;
  final ScheduledExpense? convertFrom;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  late final TransactionDraft _draft;
  late AmountInput _amount;
  late final TextEditingController _merchant;
  late final TextEditingController _note;
  final TextEditingController _exactShare = TextEditingController();
  bool _sharedTouched = false;
  bool _categoryTouched = false;
  bool _saving = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initial ?? TransactionDraft();
    _amount = AmountInput.fromCents(_draft.amountCents);
    _merchant = TextEditingController(text: _draft.merchant ?? '');
    _note = TextEditingController(text: _draft.note ?? '');
    _categoryTouched = _draft.category != null;
    _sharedTouched = _draft.isEdit;
    if (_draft.exactShareA != null) {
      _exactShare.text = Money.plain(_draft.exactShareA!);
    }
  }

  @override
  void dispose() {
    _merchant.dispose();
    _note.dispose();
    _exactShare.dispose();
    super.dispose();
  }

  /// Imposta i valori predefiniti la prima volta che i dati sono disponibili.
  void _applyDefaults(FinanceData data) {
    if (_initialized) return;
    _initialized = true;
    final settings = ref.read(settingsControllerProvider);
    final writable = data.writableAccounts;
    if (_draft.accountId == null ||
        !writable.any((a) => a.id == _draft.accountId)) {
      final last = writable
          .where((a) => a.id == settings.lastAccountId)
          .firstOrNull;
      final mine = writable
          .where(
            (a) => a.ownerId == data.me.id && a.type == AccountType.checking,
          )
          .firstOrNull;
      _draft.accountId = (last ?? mine ?? writable.firstOrNull)?.id;
    }
    if (!_draft.isEdit &&
        _draft.category == null &&
        _draft.kind == TxKind.expense) {
      _draft.category = Macroarea.tryParse(settings.lastCategory);
    }
    if (!_draft.isEdit && widget.initial?.isShared != true) {
      final account = data.accountById[_draft.accountId];
      _draft.isShared = account?.isJoint ?? false;
      _draft.splitMode = data.couple.splitMode;
    }
  }

  void _press(String key) {
    setState(() => _amount = _amount.press(key));
  }

  Future<void> _save(FinanceData data) async {
    _draft
      ..amountCents = _amount.cents
      ..merchant = _merchant.text
      ..note = _note.text;
    if (_draft.splitMode == SplitMode.exact) {
      _draft.exactShareA =
          Money.parse(_exactShare.text) ?? (_draft.amountCents / 2).round();
    }
    final error = _draft.validate();
    if (error != null) {
      await Haptics.error();
      if (mounted) showSnack(context, error, icon: Icons.info_outline_rounded);
      return;
    }
    setState(() => _saving = true);
    try {
      final service = ref.read(transactionServiceProvider);
      final tx = widget.convertFrom != null
          ? await service.convertScheduled(widget.convertFrom!, _draft, data)
          : await service.save(_draft, data);
      await Haptics.success();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop(tx);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _draft.isEdit
                ? 'Movimento aggiornato'
                : '${tx.kind.label} di ${Money.format(tx.amountCents)} salvata',
          ),
          action: _draft.isEdit
              ? null
              : SnackBarAction(
                  label: 'Annulla',
                  onPressed: () => service.delete(tx),
                ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Impossibile salvare: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 240, child: LoadingView());
    _applyDefaults(data);

    final title = widget.convertFrom != null
        ? 'Converti "${widget.convertFrom!.title}"'
        : (_draft.isEdit ? 'Modifica movimento' : 'Nuovo movimento');

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: title,
            subtitle: widget.convertFrom?.isUncertain == true
                ? 'Stima: ${Money.formatRounded(widget.convertFrom!.optimisticCents)} – ${Money.formatRounded(widget.convertFrom!.prudentialCents)}'
                : null,
            trailing: _draft.isEdit || widget.convertFrom != null
                ? null
                : IconButton.filledTonal(
                    tooltip: 'Scansiona scontrino',
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push('/scanner');
                    },
                    icon: const Icon(Icons.document_scanner_rounded),
                  ),
          ),
          if (widget.convertFrom == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<TxKind>(
                  segments: const [
                    ButtonSegment(
                      value: TxKind.expense,
                      label: Text('Spesa'),
                      icon: Icon(Icons.remove_rounded),
                    ),
                    ButtonSegment(
                      value: TxKind.income,
                      label: Text('Entrata'),
                      icon: Icon(Icons.add_rounded),
                    ),
                    ButtonSegment(
                      value: TxKind.transfer,
                      label: Text('Giroconto'),
                      icon: Icon(Icons.swap_horiz_rounded),
                    ),
                  ],
                  selected: {
                    _draft.kind == TxKind.income ||
                            _draft.kind == TxKind.transfer
                        ? _draft.kind
                        : TxKind.expense,
                  },
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() {
                    Haptics.selection();
                    _draft.kind = s.first;
                    if (_draft.kind != TxKind.expense) _draft.isShared = false;
                  }),
                ),
              ),
            ),
          _AmountDisplay(amount: _amount, kind: _draft.kind),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_draft.kind != TxKind.transfer) ...[
                    _label(
                      context,
                      _draft.kind == TxKind.income
                          ? 'Categoria (opzionale)'
                          : 'Macroarea',
                    ),
                    _MacroareaPicker(
                      selected: _draft.category,
                      onSelected: (m) => setState(() {
                        _categoryTouched = true;
                        _draft.category = m;
                        _draft.subcategory = null;
                      }),
                    ),
                    if (_draft.category != null) ...[
                      const SizedBox(height: 8),
                      _SubcategoryPicker(
                        macroarea: _draft.category!,
                        selected: _draft.subcategory,
                        onSelected: (s) =>
                            setState(() => _draft.subcategory = s),
                      ),
                    ],
                    const SizedBox(height: 14),
                  ],
                  _label(
                    context,
                    _draft.kind == TxKind.transfer
                        ? 'Da conto'
                        : (_draft.kind == TxKind.income
                              ? 'Su conto'
                              : 'Conto impattato'),
                  ),
                  _AccountPicker(
                    data: data,
                    selectedId: _draft.accountId,
                    onSelected: (id) => setState(() {
                      _draft.accountId = id;
                      final account = data.accountById[id];
                      if (!_sharedTouched && _draft.kind == TxKind.expense) {
                        _draft.isShared = account?.isJoint ?? false;
                      }
                    }),
                  ),
                  if (_draft.kind == TxKind.transfer) ...[
                    const SizedBox(height: 14),
                    _label(context, 'Verso conto'),
                    _AccountPicker(
                      data: data,
                      selectedId: _draft.toAccountId,
                      includeAll: true,
                      excludeId: _draft.accountId,
                      onSelected: (id) =>
                          setState(() => _draft.toAccountId = id),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _label(context, 'Data'),
                  _DatePicker(
                    date: _draft.date,
                    onChanged: (d) => setState(() => _draft.date = d),
                  ),
                  if (_draft.kind == TxKind.expense && data.isPaired) ...[
                    const SizedBox(height: 14),
                    _label(context, 'Tipologia'),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                            value: false,
                            label: Text('Individuale'),
                            icon: Icon(Icons.person_rounded),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text('Di coppia'),
                            icon: Icon(Icons.people_alt_rounded),
                          ),
                        ],
                        selected: {_draft.isShared},
                        showSelectedIcon: false,
                        onSelectionChanged: (s) => setState(() {
                          Haptics.selection();
                          _sharedTouched = true;
                          _draft.isShared = s.first;
                        }),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      child: _draft.isShared
                          ? _splitSection(context, data)
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: _merchant,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: _draft.kind == TxKind.income
                          ? 'Descrizione'
                          : 'Esercente o descrizione',
                      prefixIcon: const Icon(Icons.storefront_rounded),
                    ),
                    onChanged: (value) {
                      if (_categoryTouched || _draft.kind != TxKind.expense) {
                        return;
                      }
                      final suggestion = ReceiptParser.suggestFromMerchant(
                        value,
                      );
                      if (suggestion != null && suggestion != _draft.category) {
                        setState(() => _draft.category = suggestion);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _note,
                    decoration: const InputDecoration(
                      labelText: 'Nota (opzionale)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  if (_draft.kind == TxKind.expense)
                    SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      value: _draft.isFixed,
                      onChanged: (v) => setState(() => _draft.isFixed = v),
                      title: const Text('Spesa fissa'),
                      subtitle: const Text(
                        'Bollette, affitto, rate: esclusa dalla spesa variabile',
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: _saving
                ? const SizedBox(
                    height: 200,
                    child: LoadingView(message: 'Salvataggio…'),
                  )
                : AmountKeypad(
                    onKey: _press,
                    submitEnabled: _amount.cents > 0,
                    onSubmit: () => _save(data),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 2),
    child: Text(
      text,
      style: context.text.labelLarge?.copyWith(
        color: context.fin.textSecondary,
      ),
    ),
  );

  Widget _splitSection(BuildContext context, FinanceData data) {
    final amount = _amount.cents;
    const modes = SplitMode.values;
    final preview = data.splitFor(
      amount,
      _draft.splitMode,
      overrideBp: _draft.splitMode == SplitMode.custom
          ? (_draft.customRatioBp ?? data.couple.splitRatioABp)
          : null,
      exactShareA: _draft.splitMode == SplitMode.exact
          ? Money.parse(_exactShare.text)
          : null,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(context, 'Regola di ripartizione'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in modes)
                ChoiceChip(
                  label: Text(data.splitModeLabel(m)),
                  selected: _draft.splitMode == m,
                  onSelected: (_) => setState(() {
                    Haptics.selection();
                    _draft.splitMode = m;
                  }),
                ),
            ],
          ),
          if (_draft.splitMode == SplitMode.custom) ...[
            const SizedBox(height: 8),
            Slider(
              value: (_draft.customRatioBp ?? data.couple.splitRatioABp) / 100,
              min: 0,
              max: 100,
              divisions: 20,
              label: SplitCalculator.ratioLabel(
                _draft.customRatioBp ?? data.couple.splitRatioABp,
              ),
              onChanged: (v) =>
                  setState(() => _draft.customRatioBp = (v * 100).round()),
            ),
          ],
          if (_draft.splitMode == SplitMode.exact) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _exactShare,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Quota di ${data.partnerA?.displayName ?? 'A'} (€)',
                prefixIcon: const Icon(Icons.euro_rounded),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 10),
          MutedBox(
            child: Row(
              children: [
                Expanded(
                  child: _ShareLabel(partner: data.partnerA, cents: preview.a),
                ),
                Container(width: 1, height: 28, color: context.colors.outline),
                Expanded(
                  child: _ShareLabel(partner: data.partnerB, cents: preview.b),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareLabel extends StatelessWidget {
  const _ShareLabel({required this.partner, required this.cents});

  final Partner? partner;
  final int cents;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        PartnerAvatar(partner: partner, size: 24, ring: false),
        const SizedBox(width: 8),
        Text(Money.format(cents), style: context.text.titleSmall),
      ],
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.amount, required this.kind});

  final AmountInput amount;
  final TxKind kind;

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      TxKind.income => context.fin.positive,
      TxKind.transfer => context.colors.primary,
      _ => context.colors.onSurface,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '€ ',
            style: context.text.headlineSmall?.copyWith(
              color: context.fin.textSecondary,
            ),
          ),
          Text(
            amount.display,
            key: ValueKey(amount.text),
            style: context.text.displaySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ).animate().scaleXY(
            begin: 0.94,
            end: 1,
            duration: 140.ms,
            curve: Curves.easeOut,
          ),
        ],
      ),
    );
  }
}

class _MacroareaPicker extends StatelessWidget {
  const _MacroareaPicker({required this.selected, required this.onSelected});

  final Macroarea? selected;
  final ValueChanged<Macroarea> onSelected;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: Macroarea.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final m = Macroarea.values[i];
          final isSelected = m == selected;
          final color = m.colorFor(brightness);
          return GestureDetector(
            onTap: () {
              Haptics.selection();
              onSelected(m);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 78,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.28)
                    : context.fin.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(m.icon, color: color, size: 26),
                  const SizedBox(height: 6),
                  Text(
                    m.shortLabel,
                    style: context.text.labelSmall?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SubcategoryPicker extends StatelessWidget {
  const _SubcategoryPicker({
    required this.macroarea,
    required this.selected,
    required this.onSelected,
  });

  final Macroarea macroarea;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final s in macroarea.subcategories)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(s),
                selected: s == selected,
                visualDensity: VisualDensity.compact,
                onSelected: (v) => onSelected(v ? s : null),
              ),
            ),
        ],
      ),
    );
  }
}

class _AccountPicker extends StatelessWidget {
  const _AccountPicker({
    required this.data,
    required this.selectedId,
    required this.onSelected,
    this.includeAll = false,
    this.excludeId,
  });

  final FinanceData data;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final bool includeAll;
  final String? excludeId;

  @override
  Widget build(BuildContext context) {
    final accounts = (includeAll ? data.activeAccounts : data.writableAccounts)
        .where((a) => a.id != excludeId)
        .toList();
    if (accounts.isEmpty) {
      return Text(
        'Nessun conto disponibile: aggiungine uno dalle Impostazioni.',
        style: context.text.bodySmall,
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in accounts)
          ChoiceChip(
            avatar: Icon(
              a.type.icon,
              size: 18,
              color: accountColor(context, a, data),
            ),
            label: Text(
              a.isJoint
                  ? '${a.name} · Nostro'
                  : '${a.name} · ${data.nameOf(a.ownerId)}',
            ),
            selected: a.id == selectedId,
            onSelected: (_) {
              Haptics.selection();
              onSelected(a.id);
            },
          ),
      ],
    );
  }
}

class _DatePicker extends StatelessWidget {
  const _DatePicker({required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final today = Dates.today();
    final yesterday = Dates.addDays(today, -1);
    final isCustom =
        !Dates.isSameDay(date, today) && !Dates.isSameDay(date, yesterday);
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Oggi'),
          selected: Dates.isSameDay(date, today),
          onSelected: (_) => onChanged(today),
        ),
        ChoiceChip(
          label: const Text('Ieri'),
          selected: Dates.isSameDay(date, yesterday),
          onSelected: (_) => onChanged(yesterday),
        ),
        ChoiceChip(
          avatar: const Icon(Icons.event_rounded, size: 18),
          label: Text(isCustom ? Dates.dayYear(date) : 'Altra data'),
          selected: isCustom,
          onSelected: (_) async {
            final picked = await pickDate(context, initial: date);
            if (picked != null) onChanged(picked);
          },
        ),
      ],
    );
  }
}
