import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/amount_keypad.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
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
  bool _accountTouched = false;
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
      _draft.accountId = widget.initial?.isShared == true
          ? _sharedAccount(data)
          : _personalAccount(data);
    } else if (widget.initial?.accountId != null) {
      _accountTouched = true;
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

  /// Conto per una spesa personale: l'ultimo usato (se non cointestato),
  /// altrimenti il conto corrente di chi sta usando l'app.
  String? _personalAccount(FinanceData data) {
    final settings = ref.read(settingsControllerProvider);
    final writable = data.writableAccounts;
    final last = writable
        .where((a) => a.id == settings.lastAccountId && !a.isJoint)
        .firstOrNull;
    final mine = writable
        .where((a) => a.ownerId == data.me.id && a.type == AccountType.checking)
        .firstOrNull;
    final own = writable.where((a) => a.ownerId == data.me.id).firstOrNull;
    return (last ?? mine ?? own ?? writable.firstOrNull)?.id;
  }

  /// Conto per una spesa di coppia: l'ultimo usato per le spese condivise
  /// oppure il primo conto cointestato.
  String? _sharedAccount(FinanceData data) {
    final settings = ref.read(settingsControllerProvider);
    final writable = data.writableAccounts;
    final last = writable
        .where((a) => a.id == settings.lastSharedAccountId)
        .firstOrNull;
    final joint = writable.where((a) => a.isJoint).firstOrNull;
    return (last ?? joint)?.id ?? _draft.accountId ?? _personalAccount(data);
  }

  /// Schermi bassi (iPhone SE, Android compatti): tastierino e importo più
  /// compatti, così il foglio resta senza overflow.
  static bool _compact(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 700;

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
      if (mounted) showSnack(context, error, icon: AppIcons.info);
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
      final formattedAmount = context.money(tx.amountCents);
      Navigator.of(context).pop(tx);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _draft.isEdit
                ? L10n.current.txUpdated
                : L10n.current.txSaved(tx.kind.label, formattedAmount),
          ),
          action: _draft.isEdit
              ? null
              : SnackBarAction(
                  label: L10n.current.commonUndo,
                  onPressed: () => service.delete(tx, data: data),
                ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, context.l10n.txSaveFailed('$e'));
      }
    }
  }

  String? _defaultTransferTarget(FinanceData data, String? fromId) {
    final candidates = data.activeAccounts.where((a) => a.id != fromId);
    final joint = candidates.where((a) => a.isJoint).firstOrNull;
    return (joint ?? candidates.firstOrNull)?.id;
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 240, child: LoadingView());
    _applyDefaults(data);

    final l10n = context.l10n;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;
    final title = widget.convertFrom != null
        ? l10n.txConvertTitle(widget.convertFrom!.title)
        : (_draft.isEdit ? l10n.txEditTitle : l10n.txNewTitle);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: title,
            subtitle: widget.convertFrom?.isUncertain == true
                ? l10n.txConvertEstimate(
                    context.moneyRounded(widget.convertFrom!.optimisticCents),
                    context.moneyRounded(widget.convertFrom!.prudentialCents),
                  )
                : null,
            trailing: _draft.isEdit || widget.convertFrom != null
                ? null
                : IconButton.filledTonal(
                    tooltip: l10n.txScanReceipt,
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push('/scanner');
                    },
                    icon: const AppIcon(AppIcons.duoScan),
                  ),
          ),
          if (widget.convertFrom == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<TxKind>(
                  segments: [
                    ButtonSegment(
                      value: TxKind.expense,
                      label: Text(TxKind.expense.label),
                      icon: const Icon(AppIcons.minus),
                    ),
                    ButtonSegment(
                      value: TxKind.income,
                      label: Text(TxKind.income.label),
                      icon: const Icon(AppIcons.add),
                    ),
                    ButtonSegment(
                      value: TxKind.transfer,
                      label: Text(l10n.txTransferShort),
                      icon: const Icon(AppIcons.swap),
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
                    if (_draft.kind == TxKind.transfer &&
                        (_draft.toAccountId == null ||
                            _draft.toAccountId == _draft.accountId)) {
                      _draft.toAccountId = _defaultTransferTarget(
                        data,
                        _draft.accountId,
                      );
                    }
                  }),
                ),
              ),
            ),
          _AmountDisplay(
            amount: _amount,
            kind: _draft.kind,
            compact: _compact(context) || keyboardOpen,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_draft.kind == TxKind.transfer) ...[
                    MutedBox(
                      child: Row(
                        children: [
                          Icon(AppIcons.swap, color: context.colors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.txTransferHint,
                              style: context.text.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_draft.kind == TxKind.expense && data.isPaired) ...[
                    _ExpenseTypeSelector(
                      shared: _draft.isShared,
                      partnerName: data.other?.displayName ?? '',
                      onChanged: (shared) => setState(() {
                        Haptics.selection();
                        _sharedTouched = true;
                        _draft.isShared = shared;
                        if (!_accountTouched) {
                          _draft.accountId = shared
                              ? _sharedAccount(data)
                              : _personalAccount(data);
                        }
                      }),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      child: _draft.isShared
                          ? _splitSection(context, data)
                          : const SizedBox(width: double.infinity),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_draft.kind != TxKind.transfer) ...[
                    _label(
                      context,
                      _draft.kind == TxKind.income
                          ? l10n.txCategoryOptional
                          : l10n.commonMacroarea,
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
                        ? l10n.recurringFromAccount
                        : (_draft.kind == TxKind.income
                              ? l10n.txIntoAccount
                              : l10n.txChargedAccount),
                  ),
                  _AccountPicker(
                    data: data,
                    selectedId: _draft.accountId,
                    onSelected: (id) => setState(() {
                      _accountTouched = true;
                      if (_draft.kind == TxKind.transfer &&
                          _draft.toAccountId == id) {
                        _draft.toAccountId = _draft.accountId;
                      }
                      _draft.accountId = id;
                      final account = data.accountById[id];
                      if (!_sharedTouched && _draft.kind == TxKind.expense) {
                        _draft.isShared = account?.isJoint ?? false;
                      }
                    }),
                  ),
                  if (_draft.kind == TxKind.transfer) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _label(context, l10n.recurringToAccount)),
                        if (_draft.accountId != null &&
                            _draft.toAccountId != null &&
                            data.writableAccounts.any(
                              (a) => a.id == _draft.toAccountId,
                            ))
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () {
                              Haptics.selection();
                              setState(() {
                                final prevFrom = _draft.accountId;
                                _draft.accountId = _draft.toAccountId;
                                _draft.toAccountId = prevFrom;
                              });
                            },
                            icon: const Icon(AppIcons.swapVertical, size: 16),
                            label: Text(l10n.txSwapAccounts),
                          ),
                      ],
                    ),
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
                  _label(context, l10n.commonDate),
                  _DatePicker(
                    date: _draft.date,
                    onChanged: (d) => setState(() => _draft.date = d),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _merchant,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: _draft.kind == TxKind.income
                          ? l10n.commonDescription
                          : l10n.txMerchant,
                      prefixIcon: const Icon(AppIcons.store),
                    ),
                    onChanged: (value) {
                      setState(() {});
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
                  _RecentMerchants(
                    data: data,
                    kind: _draft.kind,
                    query: _merchant.text,
                    onPick: (t) => setState(() {
                      _merchant.text = t.merchant ?? '';
                      if (!_categoryTouched &&
                          _draft.kind == TxKind.expense &&
                          t.macroarea != null) {
                        _draft.category = t.macroarea;
                        _draft.subcategory = t.subcategory;
                      }
                    }),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _note,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l10n.txNote,
                      prefixIcon: const Icon(AppIcons.notes),
                    ),
                  ),
                  if (_draft.kind == TxKind.expense)
                    AppSwitchTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      value: _draft.isFixed,
                      onChanged: (v) => setState(() => _draft.isFixed = v),
                      title: Text(l10n.recurringFixed),
                      subtitle: Text(l10n.txFixedHint),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: _saving
                ? SizedBox(
                    height: keyboardOpen ? 52 : 200,
                    child: LoadingView(message: l10n.commonSaving),
                  )
                : keyboardOpen
                ? SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _amount.cents > 0 ? () => _save(data) : null,
                      child: FittedIconLabel(
                        icon: AppIcons.check,
                        label: l10n.commonSave,
                      ),
                    ),
                  )
                : AmountKeypad(
                    onKey: _press,
                    onClear: () => setState(() => _amount = AmountInput.empty),
                    submitEnabled: _amount.cents > 0,
                    onSubmit: () => _save(data),
                    keyHeight: _compact(context)
                        ? 42
                        : (MediaQuery.sizeOf(context).height > 860 ? 56 : 50),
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
    // In modifica l'anteprima mostra le quote congelate, come verranno salvate.
    _draft.amountCents = amount;
    final frozenA = _draft.frozenShareA();
    final preview = frozenA != null
        ? ShareSplit(frozenA, amount - frozenA)
        : data.splitFor(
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
          _label(context, context.l10n.txSplitRule),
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
              onChanged: (v) {
                final bp = (v * 100).round();
                if (bp != _draft.customRatioBp) Haptics.selection();
                setState(() => _draft.customRatioBp = bp);
              },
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
                labelText: context.l10n.txShareOf(
                  data.partnerA?.displayName ?? 'A',
                ),
                prefixIcon: const Icon(AppIcons.euro),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            PartnerAvatar(partner: partner, size: 24, ring: false),
            const SizedBox(width: 8),
            Text(context.money(cents), style: context.text.titleSmall),
          ],
        ),
      ),
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({
    required this.amount,
    required this.kind,
    this.compact = false,
  });

  final AmountInput amount;
  final TxKind kind;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      TxKind.income => context.fin.positive,
      TxKind.transfer => context.colors.primary,
      _ => context.colors.onSurface,
    };
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: compact ? 6 : 12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              L10n.isEnglish ? '€' : '€ ',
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
                  AppIcon(
                    m.icon,
                    color: BadgeTint.foreground(context, color),
                    size: 26,
                  ),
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
                label: Text(Macroarea.subcategoryLabel(s)),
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
      return Text(context.l10n.txNoAccounts, style: context.text.bodySmall);
    }
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: accounts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final a = accounts[i];
          return ChoiceChip(
            avatar: AppIcon(
              a.type.icon,
              size: 18,
              color: BadgeTint.foreground(
                context,
                accountColor(context, a, data),
              ),
            ),
            label: Text(
              a.isJoint
                  ? '${a.name} · ${context.l10n.commonOurs}'
                  : '${a.name} · ${data.nameOf(a.ownerId)}',
            ),
            selected: a.id == selectedId,
            onSelected: (_) {
              Haptics.selection();
              onSelected(a.id);
            },
          );
        },
      ),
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
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(context.l10n.dateToday),
          selected: Dates.isSameDay(date, today),
          onSelected: (_) {
            Haptics.selection();
            onChanged(today);
          },
        ),
        ChoiceChip(
          label: Text(context.l10n.dateYesterday),
          selected: Dates.isSameDay(date, yesterday),
          onSelected: (_) {
            Haptics.selection();
            onChanged(yesterday);
          },
        ),
        ChoiceChip(
          avatar: const AppIcon(AppIcons.duoCalendar, size: 18),
          label: Text(
            isCustom ? Dates.dayYear(date) : context.l10n.txOtherDate,
          ),
          selected: isCustom,
          onSelected: (_) async {
            unawaited(Haptics.selection());
            final picked = await pickDate(context, initial: date);
            if (picked != null) onChanged(picked);
          },
        ),
      ],
    );
  }
}

/// Scelta immediata tra spesa personale e spesa di coppia, con quello che
/// comporta ("Chi deve cosa").
class _ExpenseTypeSelector extends StatelessWidget {
  const _ExpenseTypeSelector({
    required this.shared,
    required this.partnerName,
    required this.onChanged,
  });

  final bool shared;
  final String partnerName;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _TypeCard(
            selected: !shared,
            icon: AppIcons.user,
            color: context.colors.primary,
            title: l10n.txPersonalTitle,
            subtitle: l10n.txPersonalDesc,
            onTap: () => onChanged(false),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _TypeCard(
            selected: shared,
            icon: AppIcons.users,
            color: context.fin.joint,
            title: l10n.txCoupleTitle,
            subtitle: l10n.txCoupleDesc(partnerName),
            onTap: () => onChanged(true),
          ),
        ),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.selected,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.16)
                : context.fin.surfaceMuted,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(AppIcons.checkCircle, size: 18, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: context.text.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: context.text.labelSmall?.copyWith(
                  color: context.fin.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Esercenti usati di recente: un tocco compila descrizione e macroarea.
class _RecentMerchants extends StatelessWidget {
  const _RecentMerchants({
    required this.data,
    required this.kind,
    required this.query,
    required this.onPick,
  });

  final FinanceData data;
  final TxKind kind;
  final String query;
  final ValueChanged<FinTransaction> onPick;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final seen = <String>{};
    final picks = <FinTransaction>[];
    for (final t in data.transactions) {
      if (t.kind != kind || t.isTrade) continue;
      final name = (t.merchant ?? '').trim();
      final key = name.toLowerCase();
      if (name.isEmpty || key == q || !seen.add(key)) continue;
      if (q.isNotEmpty && !key.contains(q)) continue;
      picks.add(t);
      if (picks.length == 6) break;
    }
    if (picks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: picks.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (context, i) {
            final t = picks[i];
            return ActionChip(
              visualDensity: VisualDensity.compact,
              avatar: AppIcon(t.macroarea?.icon ?? AppIcons.store, size: 16),
              label: Text(t.merchant!.trim()),
              onPressed: () {
                Haptics.selection();
                onPick(t);
              },
            );
          },
        ),
      ),
    );
  }
}
