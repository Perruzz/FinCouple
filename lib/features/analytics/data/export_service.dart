import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as xl;
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../goals_pac/domain/goal_math.dart';
import '../domain/analytics_engine.dart';

enum ExportFormat {
  csv('CSV', 'csv', 'text/csv'),
  xlsx(
    'Excel',
    'xlsx',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ),
  pdf('PDF', 'pdf', 'application/pdf');

  const ExportFormat(this.label, this.extension, this.mimeType);
  final String label;
  final String extension;
  final String mimeType;
}

enum ExportPeriod {
  currentMonth,
  lastThreeMonths,
  currentYear,
  all;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      currentMonth => l10n.exportPeriodMonth,
      lastThreeMonths => l10n.exportPeriodThreeMonths,
      currentYear => l10n.exportPeriodYear,
      all => l10n.exportPeriodAll,
    };
  }
}

/// Esportazione completa in CSV, Excel (.xlsx) e PDF, rispettando la
/// privacy: vengono esportati solo i dati visibili al partner corrente.
/// Intestazioni, etichette e formati seguono la lingua attiva ([L10n]).
class ExportService {
  /// Righe massime della tabella movimenti nel PDF (l'elenco completo è
  /// sempre nel CSV e nell'Excel; oltre il limite il PDF lo segnala).
  static const pdfTransactionLimit = 1500;

  ExportService(this.data, {required this.period, required this.scope});

  final FinanceData data;
  final ExportPeriod period;
  final BudgetScope scope;

  late final DateTime _from = switch (period) {
    ExportPeriod.currentMonth => Dates.startOfMonth(data.today),
    ExportPeriod.lastThreeMonths => Dates.addMonths(
      Dates.startOfMonth(data.today),
      -2,
      preferredDay: 1,
    ),
    ExportPeriod.currentYear => DateTime(data.today.year),
    ExportPeriod.all => () {
      if (data.transactions.isEmpty) return Dates.startOfMonth(data.today);
      var earliest = data.transactions.first.occurredOn;
      for (final t in data.transactions) {
        if (t.occurredOn.isBefore(earliest)) earliest = t.occurredOn;
      }
      return Dates.dateOnly(earliest);
    }(),
  };

  bool _matchesScope(FinTransaction t) {
    final partner = data.partnerForScope(scope);
    if (partner == null) return true;
    if (t.kind == TxKind.expense) return data.shareForScope(t, scope) != 0;
    final src = data.visibleAccountById[t.accountId];
    final dst = data.visibleAccountById[t.toAccountId];
    if (src != null && (src.isJoint || src.ownerId == partner.id)) return true;
    if (dst != null && (dst.isJoint || dst.ownerId == partner.id)) return true;
    return t.partnerId == partner.id;
  }

  late final List<FinTransaction> transactions =
      data.transactions
          .where(
            (t) =>
                !Dates.dateOnly(t.occurredOn).isBefore(_from) &&
                !Dates.dateOnly(t.occurredOn).isAfter(data.today),
          )
          .where(_matchesScope)
          .toList()
        ..sort((a, b) => a.occurredOn.compareTo(b.occurredOn));

  List<Goal> get _scopedGoals {
    final partner = data.partnerForScope(scope);
    if (partner == null) return data.goals;
    return data.goals
        .where((g) => g.isCouple || g.ownerId == partner.id)
        .toList();
  }

  List<Account> get _scopedAccounts {
    final partner = data.partnerForScope(scope);
    if (partner == null) return data.accounts;
    return data.accounts
        .where((a) => a.isJoint || a.ownerId == partner.id)
        .toList();
  }

  late final List<DateTime> _months = () {
    final first = transactions.isEmpty
        ? Dates.startOfMonth(data.today)
        : Dates.startOfMonth(transactions.first.occurredOn);
    final months = <DateTime>[];
    var m = first;
    while (!m.isAfter(data.today)) {
      months.add(m);
      m = Dates.addMonths(m, 1, preferredDay: 1);
    }
    return months;
  }();

  AppLocalizations get _l10n => L10n.current;

  String get fileBaseName =>
      'FinCouple_${data.scopeLabel(scope).replaceAll(RegExp(r'[^A-Za-z0-9]'), '')}_${Dates.iso(_from)}_${Dates.iso(data.today)}';

  List<String> get _headers => [
    _l10n.exportColDate,
    _l10n.exportColType,
    _l10n.commonDescription,
    _l10n.commonMacroarea,
    _l10n.exportColSubcategory,
    _l10n.txFilterAccount,
    _l10n.txPaidBy,
    _l10n.txShared,
    _l10n.exportColSplit,
    _l10n.exportColShare(data.partnerA?.displayName ?? 'A'),
    _l10n.exportColShare(data.partnerB?.displayName ?? 'B'),
    _l10n.commonAmount,
    _l10n.exportColFixed,
    _l10n.txNoteLabel,
  ];

  String _yesNo(bool value) => value ? _l10n.commonYes : _l10n.commonNo;

  /// Importo testuale per il CSV: in italiano `1.250,50` (Excel italiano),
  /// in inglese `1250.50` (senza separatore delle migliaia, che col
  /// delimitatore "," renderebbe il numero ambiguo).
  String _csvMoney(int cents) =>
      L10n.isEnglish ? (cents / 100).toStringAsFixed(2) : Money.plain(cents);

  /// Protegge fogli CSV/Excel da formula injection (=, +, -, @, tab, cr).
  static String _spreadsheetSafe(String s) {
    if (s.isEmpty) return s;
    const triggers = {'=', '+', '-', '@', '\t', '\r'};
    return triggers.contains(s[0]) ? "'$s" : s;
  }

  String _accountCell(FinTransaction t) {
    final from = data.accountLabel(t.accountId);
    if (t.kind.hasTarget && t.toAccountId != null) {
      return '$from -> ${data.accountLabel(t.toAccountId)}';
    }
    return from;
  }

  int _signed(FinTransaction t) => switch (t.kind) {
    TxKind.income ||
    TxKind.goalWithdrawal ||
    TxKind.adjustment => t.amountCents,
    TxKind.transfer => t.amountCents,
    _ => -t.amountCents,
  };

  List<Object?> _row(FinTransaction t, {required bool numeric}) {
    Object money(int cents) => numeric ? cents / 100 : _csvMoney(cents);
    return [
      numeric ? t.occurredOn : Dates.numeric(t.occurredOn),
      t.kind.label,
      _spreadsheetSafe(t.title),
      t.macroarea?.label ?? '',
      t.subcategory == null ? '' : Macroarea.subcategoryLabel(t.subcategory!),
      _spreadsheetSafe(_accountCell(t)),
      _spreadsheetSafe(data.nameOf(t.partnerId)),
      _yesNo(t.isShared),
      t.splitMode == null ? '' : t.splitMode!.label,
      t.isShared ? money(t.shareACents) : '',
      t.isShared ? money(t.shareBCents) : '',
      money(_signed(t)),
      _yesNo(t.isFixed),
      _spreadsheetSafe(t.note ?? ''),
    ];
  }

  // ------------------------------------------------------------------- CSV
  Uint8List buildCsv() {
    final rows = <List<Object?>>[
      _headers,
      for (final t in transactions) _row(t, numeric: false),
    ];
    // BOM per gli accenti; separatore ";" per Excel in italiano (dove la
    // virgola è il separatore decimale), "," per Excel in inglese.
    final codec = L10n.isEnglish ? Csv(addBom: true) : Csv.excel();
    final text = codec.encode(rows);
    return Uint8List.fromList(utf8.encode(text));
  }

  // ------------------------------------------------------------------ XLSX
  Uint8List buildXlsx() {
    final book = xl.Excel.createExcel();
    final defaultSheet = book.getDefaultSheet() ?? 'Sheet1';
    final header = xl.CellStyle(
      bold: true,
      backgroundColorHex: xl.ExcelColor.fromHexString('#DCEBD6'),
      fontColorHex: xl.ExcelColor.fromHexString('#203C27'),
    );

    void writeSheet(
      String name,
      List<String> headers,
      List<List<xl.CellValue?>> rows, {
      List<double>? widths,
    }) {
      final sheet = book[name];
      for (var c = 0; c < headers.length; c++) {
        sheet.updateCell(
          xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0),
          xl.TextCellValue(headers[c]),
          cellStyle: header,
        );
      }
      for (final row in rows) {
        sheet.appendRow(row);
      }
      if (widths != null) {
        for (var c = 0; c < widths.length; c++) {
          sheet.setColumnWidth(c, widths[c]);
        }
      }
    }

    xl.CellValue? cell(Object? v) => switch (v) {
      null => null,
      final DateTime d => xl.DateCellValue(
        year: d.year,
        month: d.month,
        day: d.day,
      ),
      final double d => xl.DoubleCellValue(d),
      final int i => xl.IntCellValue(i),
      _ => xl.TextCellValue(v.toString()),
    };

    final l10n = _l10n;
    final txSheet = l10n.exportSheetTransactions;
    writeSheet(
      txSheet,
      _headers,
      [for (final t in transactions) _row(t, numeric: true).map(cell).toList()],
      widths: [12, 18, 28, 26, 18, 24, 12, 10, 22, 10, 10, 12, 8, 30],
    );

    final engine = AnalyticsEngine(data);
    final macroTotals = <String, (int, int)>{};
    var totalIncome = 0;
    var totalExpenses = 0;
    final monthlyRows = <List<xl.CellValue?>>[];
    for (final m in _months) {
      final r = engine.monthly(m, scope);
      totalIncome += r.income;
      totalExpenses += r.expenses;
      for (final t in r.byMacroarea) {
        final cur = macroTotals[t.macroarea.label] ?? (0, 0);
        macroTotals[t.macroarea.label] = (
          cur.$1 + t.amountCents,
          cur.$2 + t.count,
        );
      }
      monthlyRows.add([
        xl.TextCellValue(Dates.month(m)),
        xl.DoubleCellValue(r.income / 100),
        xl.DoubleCellValue(r.expenses / 100),
        xl.DoubleCellValue(r.fixedExpenses / 100),
        xl.DoubleCellValue(r.variableExpenses / 100),
        xl.DoubleCellValue(r.net / 100),
        xl.TextCellValue(Money.percent(r.savingsRate, decimals: 1)),
      ]);
    }
    writeSheet(
      l10n.exportSheetMonthly,
      [
        l10n.exportColMonth,
        l10n.chartIncome,
        l10n.chartExpenses,
        l10n.exportColFixedPlural,
        l10n.exportColVariable,
        l10n.exportColSavings,
        l10n.exportColSavingsRate,
      ],
      monthlyRows,
      widths: [18, 12, 12, 12, 12, 12, 18],
    );
    writeSheet(
      l10n.exportSheetCategories,
      [
        l10n.commonMacroarea,
        l10n.receiptTotal,
        l10n.navTransactions,
        l10n.exportColShareOfExpenses,
        l10n.exportColShareOfIncome,
      ],
      [
        for (final e
            in macroTotals.entries.toList()
              ..sort((a, b) => b.value.$1.compareTo(a.value.$1)))
          [
            xl.TextCellValue(e.key),
            xl.DoubleCellValue(e.value.$1 / 100),
            xl.IntCellValue(e.value.$2),
            xl.TextCellValue(
              totalExpenses == 0
                  ? '-'
                  : Money.percent(e.value.$1 / totalExpenses, decimals: 1),
            ),
            xl.TextCellValue(
              totalIncome == 0
                  ? '-'
                  : Money.percent(e.value.$1 / totalIncome, decimals: 1),
            ),
          ],
      ],
      widths: [30, 12, 12, 16, 16],
    );
    writeSheet(
      l10n.navGoals,
      [
        l10n.exportColGoal,
        l10n.exportColType,
        l10n.goalFormTarget,
        l10n.exportColSaved,
        l10n.exportColProgress,
        l10n.goalDeadline,
        l10n.goalFormMonthly,
      ],
      [
        for (final g in _scopedGoals)
          [
            xl.TextCellValue(_spreadsheetSafe(g.name)),
            xl.TextCellValue(
              g.isCouple
                  ? l10n.goalsCouple
                  : l10n.goalPersonalOf(data.nameOf(g.ownerId)),
            ),
            xl.DoubleCellValue(g.targetCents / 100),
            xl.DoubleCellValue(data.savedFor(g) / 100),
            xl.TextCellValue(
              Money.percent(GoalMath.progress(g, data.savedFor(g))),
            ),
            xl.DateCellValue(
              year: g.targetDate.year,
              month: g.targetDate.month,
              day: g.targetDate.day,
            ),
            xl.DoubleCellValue(
              GoalMath.plannedMonthly(g, data.savedFor(g), now: data.today) /
                  100,
            ),
          ],
      ],
      widths: [32, 24, 12, 14, 14, 14, 14],
    );
    writeSheet(
      l10n.exportSheetAccounts,
      [
        l10n.txFilterAccount,
        l10n.exportColType,
        l10n.exportColOwner,
        l10n.exportColVisibility,
        l10n.exportColBalance,
      ],
      [
        for (final a in _scopedAccounts)
          [
            xl.TextCellValue(_spreadsheetSafe(a.name)),
            xl.TextCellValue(a.type.label),
            xl.TextCellValue(
              a.isJoint ? l10n.accountsJointLabel : data.nameOf(a.ownerId),
            ),
            xl.TextCellValue(a.visibility.label),
            xl.DoubleCellValue(data.balanceOf(a.id) / 100),
          ],
      ],
      widths: [26, 20, 16, 14, 14],
    );

    if (defaultSheet != txSheet) book.delete(defaultSheet);
    book.setDefaultSheet(txSheet);
    final bytes = book.encode();
    if (bytes == null) throw StateError(_l10n.exportFailed('XLSX'));
    return Uint8List.fromList(bytes);
  }

  // ------------------------------------------------------------------- PDF
  /// Il font PDF standard non supporta emoji e alcuni simboli tipografici.
  static String _pdfSafe(String s) => s
      .replaceAll('−', '-')
      .replaceAll('–', '-')
      .replaceAll('•', '-')
      .replaceAll(RegExp(r'[^\u0000-ÿ€]'), '')
      .trim();

  Future<Uint8List> buildPdf() async {
    final l10n = _l10n;
    final engine = AnalyticsEngine(data);
    final reports = [for (final m in _months) engine.monthly(m, scope)];
    final income = reports.fold<int>(0, (s, r) => s + r.income);
    final expenses = reports.fold<int>(0, (s, r) => s + r.expenses);
    final fixed = reports.fold<int>(0, (s, r) => s + r.fixedExpenses);
    final macro = <String, int>{};
    for (final r in reports) {
      for (final t in r.byMacroarea) {
        macro[t.macroarea.label] =
            (macro[t.macroarea.label] ?? 0) + t.amountCents;
      }
    }
    final sortedMacro = macro.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxMacro = sortedMacro.isEmpty ? 1 : sortedMacro.first.value;
    const accent = PdfColor.fromInt(0xFF527958);
    const soft = PdfColor.fromInt(0xFFEDEADD);

    final doc = pw.Document(title: l10n.exportPdfTitle, author: 'FinCouple');
    pw.Widget kpi(String label, String value) => pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.all(4),
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: soft,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              _pdfSafe(label),
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              _pdfSafe(value),
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        // Abbastanza pagine per l'elenco completo dei movimenti.
        maxPages: 200,
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: accent, width: 2)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                _pdfSafe(l10n.exportPdfHeader),
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: accent,
                ),
              ),
              pw.Text(
                _pdfSafe('${data.scopeLabel(scope)} - ${period.label}'),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
          ),
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            _pdfSafe(
              l10n.exportPdfFooter(
                Dates.numeric(data.today),
                context.pageNumber,
                context.pagesCount,
              ),
            ),
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.Text(
            _pdfSafe(data.couple.name),
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            _pdfSafe(
              l10n.exportPdfPeriod(
                Dates.numeric(_from),
                Dates.numeric(data.today),
              ),
            ),
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              kpi(l10n.chartIncome, Money.format(income)),
              kpi(l10n.chartExpenses, Money.format(expenses)),
              kpi(l10n.exportColSavings, Money.format(income - expenses)),
              kpi(
                l10n.exportColSavingsRate,
                income == 0
                    ? '-'
                    : Money.percent(
                        ((income - expenses) / income).clamp(-1.0, 1.0),
                        decimals: 1,
                      ),
              ),
            ],
          ),
          pw.Row(
            children: [
              kpi(l10n.homeFixedCosts, Money.format(fixed)),
              kpi(l10n.exportVariableCosts, Money.format(expenses - fixed)),
              kpi(
                l10n.exportFixedShare,
                expenses == 0 ? '-' : Money.percent(fixed / expenses),
              ),
              kpi(l10n.navTransactions, '${transactions.length}'),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            _pdfSafe(l10n.exportPdfByCategory),
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          for (final e in sortedMacro)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 3),
              child: pw.Row(
                children: [
                  pw.SizedBox(
                    width: 150,
                    child: pw.Text(
                      _pdfSafe(e.key),
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Stack(
                      children: [
                        pw.Container(
                          height: 10,
                          decoration: pw.BoxDecoration(
                            color: soft,
                            borderRadius: pw.BorderRadius.circular(5),
                          ),
                        ),
                        pw.Container(
                          height: 10,
                          width: 240 * e.value / maxMacro,
                          decoration: pw.BoxDecoration(
                            color: accent,
                            borderRadius: pw.BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(
                    width: 80,
                    child: pw.Text(
                      _pdfSafe(Money.format(e.value)),
                      textAlign: pw.TextAlign.right,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ),
                  pw.SizedBox(
                    width: 44,
                    child: pw.Text(
                      expenses == 0 ? '' : Money.percent(e.value / expenses),
                      textAlign: pw.TextAlign.right,
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          pw.SizedBox(height: 18),
          pw.Text(
            _pdfSafe(l10n.exportPdfMonthly),
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: accent),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              for (var i = 1; i < 6; i++) i: pw.Alignment.centerRight,
            },
            headers: [
              l10n.exportColMonth,
              l10n.chartIncome,
              l10n.chartExpenses,
              l10n.exportColFixedPlural,
              l10n.exportColSavings,
              l10n.exportColRate,
            ].map(_pdfSafe).toList(),
            data: [
              for (final r in reports)
                [
                  _pdfSafe(Dates.month(r.month)),
                  _pdfSafe(Money.format(r.income)),
                  _pdfSafe(Money.format(r.expenses)),
                  _pdfSafe(Money.format(r.fixedExpenses)),
                  _pdfSafe(Money.format(r.net)),
                  r.income == 0 ? '-' : Money.percent(r.savingsRate),
                ],
            ],
          ),
          if (_scopedGoals.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              _pdfSafe(l10n.navGoals),
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: accent),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headers: [
                l10n.exportColGoal,
                l10n.goalFormTarget,
                l10n.exportColSaved,
                '%',
                l10n.goalDeadline,
              ].map(_pdfSafe).toList(),
              data: [
                for (final g in _scopedGoals)
                  [
                    _pdfSafe(g.name),
                    _pdfSafe(Money.formatRounded(g.targetCents)),
                    _pdfSafe(Money.formatRounded(data.savedFor(g))),
                    Money.percent(GoalMath.progress(g, data.savedFor(g))),
                    _pdfSafe(Dates.month(g.targetDate)),
                  ],
              ],
            ),
          ],
          pw.SizedBox(height: 18),
          pw.Text(
            _pdfSafe(l10n.navTransactions),
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          if (transactions.length > pdfTransactionLimit)
            pw.Text(
              _pdfSafe(l10n.exportPdfTruncated(pdfTransactionLimit)),
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: accent),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignments: {4: pw.Alignment.centerRight},
            headers: [
              l10n.exportColDate,
              l10n.commonDescription,
              l10n.commonMacroarea,
              l10n.txFilterAccount,
              l10n.commonAmount,
            ].map(_pdfSafe).toList(),
            data: [
              for (final t in transactions.reversed.take(pdfTransactionLimit))
                [
                  Dates.numeric(t.occurredOn),
                  _pdfSafe(t.title),
                  _pdfSafe(t.macroarea?.shortLabel ?? t.kind.label),
                  _pdfSafe(_accountCell(t)),
                  _pdfSafe(Money.format(_signed(t))),
                ],
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }

  // ----------------------------------------------------------------- share
  Future<File> writeFile(ExportFormat format) async {
    final bytes = switch (format) {
      ExportFormat.csv => buildCsv(),
      ExportFormat.xlsx => buildXlsx(),
      ExportFormat.pdf => await buildPdf(),
    };
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, '$fileBaseName.${format.extension}'));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Condivide il file (salva su File/Drive, invia…). [origin] è l'area del
  /// pulsante che ha aperto la condivisione: su iPad è obbligatoria.
  Future<void> share(ExportFormat format, {Rect? origin}) async {
    final file = await writeFile(format);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: format.mimeType)],
        subject: _l10n.exportShareSubject(period.label),
        title: _l10n.exportShareTitle(format.label),
        sharePositionOrigin: origin,
      ),
    );
  }

  /// Anteprima di stampa del report PDF (stampa, salva o condividi dal
  /// dialogo nativo di iOS/Android).
  Future<void> printPdf() async {
    final bytes = await buildPdf();
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: '$fileBaseName.pdf',
    );
  }
}
