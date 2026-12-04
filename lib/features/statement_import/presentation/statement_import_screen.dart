import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/services/app_lock.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/finance_badges.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../application/statement_import_service.dart';
import '../data/statement_file_picker.dart';
import '../domain/statement_parser.dart';

enum _RowFilter { all, selected, duplicates }

/// Flusso guidato di importazione estratti conto bancari (CSV / Excel `.xlsx`).
class StatementImportScreen extends ConsumerStatefulWidget {
  const StatementImportScreen({super.key, this.initialAccountId});

  final String? initialAccountId;

  @override
  ConsumerState<StatementImportScreen> createState() =>
      _StatementImportScreenState();
}

class _StatementImportScreenState extends ConsumerState<StatementImportScreen> {
  String? _accountId;
  StatementFile? _file;
  StatementParseResult? _result;
  List<ImportedRow> _rows = const [];
  _RowFilter _filter = _RowFilter.all;
  bool _showColumns = false;
  bool _shareAllExpenses = false;
  bool _busy = false;
  String? _error;

  Account? _resolveAccount(FinanceData data) {
    final editable = _editableAccounts(data);
    if (editable.isEmpty) return null;
    if (_accountId != null) {
      final hit = editable.where((a) => a.id == _accountId).firstOrNull;
      if (hit != null) return hit;
    }
    if (widget.initialAccountId != null) {
      final init = editable
          .where((a) => a.id == widget.initialAccountId)
          .firstOrNull;
      if (init != null) return init;
    }
    return editable.first;
  }

  List<Account> _editableAccounts(FinanceData data) => data.activeAccounts
      .where(
        (a) =>
            data.mode != DataMode.cloud ||
            a.isJoint ||
            a.ownerId == data.me.id,
      )
      .toList();

  void _parseCurrentFile(
    FinanceData data,
    Account account,
    StatementFile file, {
    StatementColumnMapping? overrideMapping,
  }) {
    try {
      final parsed = StatementParser.parseFile(
        file,
        data: data,
        targetAccount: account,
        overrideMapping: overrideMapping,
      );
      setState(() {
        _file = file;
        _result = parsed;
        _rows = parsed.rows;
        _shareAllExpenses = account.isJoint;
        _error = parsed.rows.isEmpty ? context.l10n.importEmptyResult : null;
      });
    } catch (e) {
      setState(() {
        _file = file;
        _result = null;
        _rows = const [];
        _error = context.l10n.importParseError('$e');
      });
    }
  }

  Future<void> _pickFile(FinanceData data, Account account) async {
    setState(() => _busy = true);
    try {
      final picked = await ref
          .read(appLockProvider.notifier)
          .suspendWhile(() => ref.read(statementFilePickerProvider).pick());
      if (!mounted || picked == null) return;
      unawaited(Haptics.selection());
      _parseCurrentFile(data, account, picked);
    } catch (e) {
      if (mounted) {
        showSnack(
          context,
          context.l10n.importParseError('$e'),
          icon: AppIcons.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPasteDialog(FinanceData data, Account account) async {
    final controller = TextEditingController();
    final l10n = context.l10n;
    final text = await showAppSheet<String>(
      context,
      expand: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeader(
                title: l10n.importPasteCsv,
                subtitle: l10n.importPasteCsvHint,
              ),
              TextField(
                controller: controller,
                maxLines: 8,
                minLines: 5,
                decoration: InputDecoration(
                  hintText: 'Data;Descrizione;Importo\n04/12/2026;Esselunga;-54,20',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(controller.text),
                child: Text(l10n.importAnalyze),
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
    if (!mounted || text == null || text.trim().isEmpty) return;
    unawaited(Haptics.selection());
    _parseCurrentFile(
      data,
      account,
      StatementFile(
        name: 'incollato.csv',
        bytes: Uint8List.fromList(utf8.encode(text)),
      ),
    );
  }

  void _loadSample(FinanceData data, Account account) {
    Haptics.selection();
    final sample = StatementParser.sampleStatement(data, account);
    _parseCurrentFile(data, account, sample);
  }

  void _toggleRow(int index) {
    Haptics.selection();
    setState(() {
      _rows = [
        for (final r in _rows)
          if (r.index == index) r.copyWith(selected: !r.selected) else r,
      ];
    });
  }

  void _toggleAllShared(bool value) {
    Haptics.selection();
    setState(() {
      _shareAllExpenses = value;
      _rows = [
        for (final r in _rows)
          if (r.kind == TxKind.expense) r.copyWith(isShared: value) else r,
      ];
    });
  }

  Future<void> _editRow(ImportedRow row, Account account) async {
    final updated = await showAppSheet<ImportedRow>(
      context,
      builder: (_) => _EditImportedRowSheet(row: row, isJoint: account.isJoint),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _rows = [
        for (final r in _rows) if (r.index == updated.index) updated else r,
      ];
    });
  }

  Future<void> _confirmImport(FinanceData data, Account account) async {
    final count = _rows.where((r) => r.selected).length;
    if (count == 0) return;
    setState(() => _busy = true);
    try {
      final imported = await ref
          .read(statementImportServiceProvider)
          .importRows(data: data, account: account, rows: _rows);
      await Haptics.success();
      if (!mounted) return;
      showSnack(
        context,
        context.l10n.importSuccess(imported),
        icon: AppIcons.checkCircle,
      );
      if (context.canPop()) {
        context.pop(imported);
      } else {
        context.go('/transactions');
      }
    } catch (e) {
      await Haptics.error();
      if (mounted) {
        showSnack(context, '$e', icon: AppIcons.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.importTitle)),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final accounts = _editableAccounts(data);
          final account = _resolveAccount(data);
          if (account == null) {
            return EmptyState(
              icon: AppIcons.duoBank,
              title: l10n.settingsAccounts,
              message: l10n.txErrorAccount,
            );
          }

          final selectedCount = _rows.where((r) => r.selected).length;
          final duplicateCount = _rows
              .where((r) => r.duplicateStatus.isDuplicate)
              .length;
          final visibleRows = switch (_filter) {
            _RowFilter.all => _rows,
            _RowFilter.selected => _rows.where((r) => r.selected).toList(),
            _RowFilter.duplicates =>
              _rows.where((r) => r.duplicateStatus.isDuplicate).toList(),
          };

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    SectionHeader(l10n.importStepAccount),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: account.id,
                              items: [
                                for (final a in accounts)
                                  DropdownMenuItem(
                                    value: a.id,
                                    child: Row(
                                      children: [
                                        IconBadge(
                                          icon: a.type.icon,
                                          tint: accountColor(context, a, data),
                                          size: 28,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            a.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                              onChanged: (id) {
                                if (id == null || id == account.id) return;
                                final next = accounts.firstWhere(
                                  (a) => a.id == id,
                                );
                                setState(() => _accountId = id);
                                if (_file != null) {
                                  _parseCurrentFile(data, next, _file!);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          PrivacyBadge(account: account, data: data),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_result == null || _rows.isEmpty) ...[
                      AppCard(
                        onTap: _busy ? null : () => _pickFile(data, account),
                        child: Column(
                          children: [
                            const IconBadge(
                              icon: AppIcons.duoReceipt,
                              size: 52,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.importSelectFile,
                              style: context.text.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.importSelectFileHint,
                              style: context.text.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 14),
                            FilledButton(
                              onPressed: _busy
                                  ? null
                                  : () => _pickFile(data, account),
                              child: FittedIconLabel(
                                icon: AppIcons.unarchive,
                                label: l10n.importSelectFile,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => _openPasteDialog(data, account),
                            child: FittedIconLabel(
                              icon: AppIcons.notes,
                              label: l10n.importPasteCsv,
                            ),
                          ),
                          if (data.mode == DataMode.demo)
                            FilledButton.tonal(
                              onPressed: _busy
                                  ? null
                                  : () => _loadSample(data, account),
                              child: FittedIconLabel(
                                icon: AppIcons.flask,
                                label: l10n.importUseSample,
                              ),
                            ),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        MutedBox(
                          child: Row(
                            children: [
                              Icon(AppIcons.warning, color: context.fin.warning),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: context.text.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ] else ...[
                      _PreviewHeaderCard(
                        file: _file!,
                        result: _result!,
                        selectedCount: selectedCount,
                        duplicateCount: duplicateCount,
                        showColumns: _showColumns,
                        onToggleColumns: () =>
                            setState(() => _showColumns = !_showColumns),
                        onChangeFile: () => _pickFile(data, account),
                        onUpdateMapping: (next) => _parseCurrentFile(
                          data,
                          account,
                          _file!,
                          overrideMapping: next,
                        ),
                      ),
                      if (!account.isJoint) ...[
                        const SizedBox(height: 10),
                        AppCard(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: AppSwitchTile(
                            secondary: const Icon(AppIcons.users),
                            title: Text(l10n.importShareExpensesToggle),
                            subtitle: Text(l10n.importShareExpensesHint),
                            value: _shareAllExpenses,
                            onChanged: _toggleAllShared,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.importFilterAll(_rows.length)),
                            selected: _filter == _RowFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _RowFilter.all),
                          ),
                          ChoiceChip(
                            label: Text(
                              l10n.importFilterSelected(selectedCount),
                            ),
                            selected: _filter == _RowFilter.selected,
                            onSelected: (_) =>
                                setState(() => _filter = _RowFilter.selected),
                          ),
                          if (duplicateCount > 0)
                            ChoiceChip(
                              label: Text(
                                l10n.importFilterDuplicates(duplicateCount),
                              ),
                              selected: _filter == _RowFilter.duplicates,
                              onSelected: (_) => setState(
                                () => _filter = _RowFilter.duplicates,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          TextButton(
                            onPressed: () {
                              Haptics.selection();
                              setState(() {
                                _rows = [
                                  for (final r in _rows)
                                    r.copyWith(
                                      selected:
                                          r.duplicateStatus !=
                                              DuplicateStatus.likelyDuplicate &&
                                          r.duplicateStatus !=
                                              DuplicateStatus.duplicateInFile,
                                    ),
                                ];
                              });
                            },
                            child: Text(l10n.importSelectAll),
                          ),
                          TextButton(
                            onPressed: () {
                              Haptics.selection();
                              setState(() {
                                _rows = [
                                  for (final r in _rows)
                                    r.copyWith(selected: false),
                                ];
                              });
                            },
                            child: Text(l10n.importDeselectAll),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      for (final row in visibleRows)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ImportedRowCard(
                            row: row,
                            onToggle: () => _toggleRow(row.index),
                            onEdit: () => _editRow(row, account),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              if (_rows.isNotEmpty)
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      border: Border(
                        top: BorderSide(
                          color: context.colors.outline.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _busy || selectedCount == 0
                            ? null
                            : () => _confirmImport(data, account),
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.importCta(selectedCount)),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PreviewHeaderCard extends StatelessWidget {
  const _PreviewHeaderCard({
    required this.file,
    required this.result,
    required this.selectedCount,
    required this.duplicateCount,
    required this.showColumns,
    required this.onToggleColumns,
    required this.onChangeFile,
    required this.onUpdateMapping,
  });

  final StatementFile file;
  final StatementParseResult result;
  final int selectedCount;
  final int duplicateCount;
  final bool showColumns;
  final VoidCallback onToggleColumns;
  final VoidCallback onChangeFile;
  final ValueChanged<StatementColumnMapping> onUpdateMapping;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = result.mapping;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: file.isExcel ? AppIcons.exportExcel : AppIcons.exportCsv,
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      style: context.text.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.importSummary(selectedCount, duplicateCount),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                avatar: const Icon(AppIcons.filters, size: 16),
                label: Text(l10n.importColumnsToggle(result.detectedFormat)),
                onPressed: onToggleColumns,
              ),
              ActionChip(
                avatar: const Icon(AppIcons.refresh, size: 16),
                label: Text(l10n.importChangeFile),
                onPressed: onChangeFile,
              ),
            ],
          ),
          if (showColumns && result.headers.length >= 2) ...[
            const Divider(height: 20),
            _ColumnPicker(
              label: l10n.importColDate,
              headers: result.headers,
              value: m.dateCol,
              onChanged: (c) => onUpdateMapping(m.copyWith(dateCol: c)),
            ),
            const SizedBox(height: 8),
            _ColumnPicker(
              label: l10n.importColDescription,
              headers: result.headers,
              value: m.descriptionCol,
              onChanged: (c) => onUpdateMapping(m.copyWith(descriptionCol: c)),
            ),
            const SizedBox(height: 8),
            _ColumnPicker(
              label: l10n.importColAmount,
              headers: result.headers,
              value: m.amountCol ?? m.debitCol ?? 0,
              onChanged: (c) => onUpdateMapping(
                m.copyWith(amountCol: c, clearDualAmount: true),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ColumnPicker extends StatelessWidget {
  const _ColumnPicker({
    required this.label,
    required this.headers,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<String> headers;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = value.clamp(0, headers.length - 1);
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: context.text.labelMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<int>(
            initialValue: safeValue,
            isExpanded: true,
            isDense: true,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            items: [
              for (var i = 0; i < headers.length; i++)
                DropdownMenuItem(
                  value: i,
                  child: Text(headers[i], overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ],
    );
  }
}

class _ImportedRowCard extends StatelessWidget {
  const _ImportedRowCard({
    required this.row,
    required this.onToggle,
    required this.onEdit,
  });

  final ImportedRow row;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fin = context.fin;
    final isExpense = row.kind == TxKind.expense;
    final signed = isExpense ? -row.amountCents : row.amountCents;

    return Opacity(
      opacity: row.selected ? 1.0 : 0.62,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(6, 10, 12, 10),
        onTap: onEdit,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: row.selected,
              onChanged: (_) => onToggle(),
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.title,
                          style: context.text.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      MoneyText(
                        signed,
                        showSign: true,
                        colored: true,
                        animate: false,
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        Dates.day(row.date),
                        style: context.text.labelSmall?.copyWith(
                          color: fin.textSecondary,
                        ),
                      ),
                      if (isExpense && row.category != null)
                        StatusPill(
                          row.category!.shortLabel,
                          icon: row.category!.icon,
                          color: row.category!.colorFor(
                            Theme.of(context).brightness,
                          ),
                        ),
                      if (row.isShared)
                        StatusPill(
                          l10n.scopeCouple,
                          icon: AppIcons.users,
                          color: context.colors.primary,
                        ),
                      if (row.duplicateStatus ==
                          DuplicateStatus.likelyDuplicate)
                        StatusPill(
                          l10n.importDuplicatesBadge,
                          icon: AppIcons.warning,
                          color: fin.negative,
                        ),
                      if (row.duplicateStatus ==
                          DuplicateStatus.possibleDuplicate)
                        StatusPill(
                          l10n.importPossibleDuplicateBadge,
                          icon: AppIcons.warning,
                          color: fin.warning,
                        ),
                      if (row.duplicateStatus ==
                          DuplicateStatus.duplicateInFile)
                        StatusPill(
                          l10n.importInFileDuplicateBadge,
                          icon: AppIcons.copy,
                          color: fin.warning,
                        ),
                    ],
                  ),
                  if (row.duplicateStatus.isDuplicate &&
                      row.duplicateTitle != null &&
                      row.duplicateDate != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.importDuplicateMatchHint(
                        row.duplicateTitle!,
                        Dates.day(row.duplicateDate!),
                      ),
                      style: context.text.labelSmall?.copyWith(
                        color: fin.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditImportedRowSheet extends StatefulWidget {
  const _EditImportedRowSheet({required this.row, required this.isJoint});

  final ImportedRow row;
  final bool isJoint;

  @override
  State<_EditImportedRowSheet> createState() => _EditImportedRowSheetState();
}

class _EditImportedRowSheetState extends State<_EditImportedRowSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.row.title,
  );
  late Macroarea? _category = widget.row.category ?? Macroarea.shopping;
  late bool _shared = widget.row.isShared;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;
    final isExpense = widget.row.kind == TxKind.expense;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: l10n.importEditRowTitle,
              subtitle: Dates.full(widget.row.date),
            ),
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: l10n.commonDescription),
            ),
            if (isExpense) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in Macroarea.values)
                    ChoiceChip(
                      avatar: AppIcon(
                        m.icon,
                        size: 16,
                        color: m.colorFor(brightness),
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
              if (!widget.isJoint) ...[
                const SizedBox(height: 10),
                AppSwitchTile(
                  title: Text(l10n.txShared),
                  value: _shared,
                  onChanged: (v) => setState(() => _shared = v),
                ),
              ],
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                final clean = _title.text.trim();
                Navigator.of(context).pop(
                  widget.row.copyWith(
                    title: clean.isEmpty ? widget.row.title : clean,
                    category: isExpense ? _category : null,
                    isShared: widget.isJoint ? isExpense : _shared,
                  ),
                );
              },
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
  }
}
