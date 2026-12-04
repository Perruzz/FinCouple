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
import '../../../core/domain/portfolio.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../couple_sync/domain/ledger_engine.dart';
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
  selectedMonth,
  currentMonth,
  lastThreeMonths,
  currentYear,
  all;

  String labelFor([DateTime? focusMonth]) {
    final l10n = L10n.current;
    return switch (this) {
      selectedMonth =>
        focusMonth == null
            ? l10n.exportPeriodMonth
            : l10n.exportPeriodSelectedMonth(Dates.month(focusMonth)),
      currentMonth => l10n.exportPeriodMonth,
      lastThreeMonths => l10n.exportPeriodThreeMonths,
      currentYear => l10n.exportPeriodYear,
      all => l10n.exportPeriodAll,
    };
  }

  String get label => labelFor();
}

/// Esportazione completa in CSV, Excel (.xlsx) e Report PDF mensile di coppia
/// (100% locale), rispettando la privacy: vengono esportati solo i dati
/// visibili al partner corrente. Intestazioni, etichette e formati seguono la
/// lingua attiva ([L10n]).
class ExportService {
  /// Righe massime della tabella movimenti nel PDF (l'elenco completo è
  /// sempre nel CSV e nell'Excel; oltre il limite il PDF lo segnala).
  static const pdfTransactionLimit = 1500;

  ExportService(
    this.data, {
    required this.period,
    required this.scope,
    this.focusMonth,
  });

  final FinanceData data;
  final ExportPeriod period;
  final BudgetScope scope;

  /// Mese di riferimento quando [period] è [ExportPeriod.selectedMonth].
  final DateTime? focusMonth;

  DateTime get _targetMonth => Dates.startOfMonth(focusMonth ?? data.today);

  late final DateTime _from = switch (period) {
    ExportPeriod.selectedMonth => _targetMonth,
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

  late final DateTime _to = switch (period) {
    ExportPeriod.selectedMonth => () {
      final end = Dates.endOfMonth(_targetMonth);
      return end.isAfter(data.today) ? data.today : end;
    }(),
    _ => data.today,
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
                !Dates.dateOnly(t.occurredOn).isAfter(_to),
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
    if (period == ExportPeriod.selectedMonth ||
        period == ExportPeriod.currentMonth) {
      return [Dates.startOfMonth(_from)];
    }
    final first = transactions.isEmpty
        ? Dates.startOfMonth(_from)
        : Dates.startOfMonth(transactions.first.occurredOn);
    final months = <DateTime>[];
    var m = first;
    while (!m.isAfter(_to)) {
      months.add(m);
      m = Dates.addMonths(m, 1, preferredDay: 1);
    }
    return months;
  }();

  AppLocalizations get _l10n => L10n.current;

  String get fileBaseName =>
      'FinCouple_${data.scopeLabel(scope).replaceAll(RegExp(r'[^A-Za-z0-9]'), '')}_${Dates.iso(_from)}_${Dates.iso(_to)}';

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
  /// Il font PDF standard Helvetica (WinAnsi) non include il glifo Unicode `€`
  /// né alcuni simboli tipografici: li converte in testo stampabile pulito.
  static String _pdfSafe(String s) => s
      .replaceAll('€', 'EUR ')
      .replaceAll('−', '-')
      .replaceAll('–', '-')
      .replaceAll('•', '-')
      .replaceAll('·', '-')
      .replaceAll(RegExp(r'[^\u0000-ÿ]'), '')
      .replaceAll(RegExp(r' {2,}'), ' ')
      .trim();

  Future<Uint8List> buildPdf() async {
    final l10n = _l10n;
    final engine = AnalyticsEngine(data);
    final reports = [for (final m in _months) engine.monthly(m, scope)];
    final isSingleMonth = reports.length == 1;
    final refMonth = _months.last;
    final comparison = isSingleMonth ? engine.comparison(refMonth, scope) : null;
    final budgetStatuses = engine.categoryBudgets(refMonth, scope);
    final ledger = LedgerEngine.compute(data);
    final jointFunding = LedgerEngine.jointFunding(data);
    final netWorth = NetWorthEngine(data).current(scope);

    // Portafoglio aggregato sui soli Conti Titoli visibili con accesso completo.
    final visibleHoldings = <Holding>[
      for (final a in _scopedAccounts)
        if (a.type.isInvestment && data.accessFor(a) == AccountAccess.full)
          ...data.holdingsOf(a.id),
    ];
    final portfolio = visibleHoldings.isEmpty
        ? null
        : PortfolioMath.summarize(visibleHoldings, data.quotes);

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

    const accent = PdfColor.fromInt(0xFF486E50);
    const soft = PdfColor.fromInt(0xFFF3F0E6);
    const softBorder = PdfColor.fromInt(0xFFDCD8C8);
    const positiveColor = PdfColor.fromInt(0xFF2D6E41);
    const warningColor = PdfColor.fromInt(0xFF9C6B14);
    const negativeColor = PdfColor.fromInt(0xFFB53E36);

    final periodLabel = period.labelFor(focusMonth);
    final headerTitle = isSingleMonth
        ? l10n.pdfMonthlyTitle
        : l10n.exportPdfHeader;

    final doc = pw.Document(
      title: _pdfSafe('$headerTitle - ${data.couple.name}'),
      author: 'FinCouple',
    );

    String? ratioDelta(double? r) {
      if (r == null || r.abs() < 0.005) return null;
      final sign = r > 0 ? '+' : '-';
      return '$sign${Money.percent(r.abs())}';
    }

    String? ppDelta(double? pp) {
      if (pp == null || pp.abs() < 0.005) return null;
      final sign = pp > 0 ? '+' : '-';
      return '$sign${(pp.abs() * 100).toStringAsFixed(1)} pp';
    }

    pw.Widget sectionTitle(String title) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 8),
      child: pw.Row(
        children: [
          pw.Container(
            width: 4,
            height: 14,
            decoration: pw.BoxDecoration(
              color: accent,
              borderRadius: pw.BorderRadius.circular(2),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Text(
            _pdfSafe(title),
            style: pw.TextStyle(
              fontSize: 12.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey900,
            ),
          ),
        ],
      ),
    );

    pw.Widget kpi(
      String label,
      String value, {
      String? sub,
      PdfColor? valueColor,
    }) => pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.all(3),
        padding: const pw.EdgeInsets.all(9),
        decoration: pw.BoxDecoration(
          color: soft,
          border: pw.Border.all(color: softBorder, width: 0.6),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              _pdfSafe(label),
              style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              _pdfSafe(value),
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: valueColor ?? PdfColors.grey900,
              ),
            ),
            if (sub != null) ...[
              pw.SizedBox(height: 2),
              pw.Text(
                _pdfSafe(sub),
                style: const pw.TextStyle(
                  fontSize: 7.5,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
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
                _pdfSafe(headerTitle),
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                  color: accent,
                ),
              ),
              pw.Text(
                _pdfSafe('${data.scopeLabel(scope)} - $periodLabel'),
                style: const pw.TextStyle(fontSize: 9.5),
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
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    _pdfSafe(data.couple.name),
                    style: pw.TextStyle(
                      fontSize: 19,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    _pdfSafe(
                      l10n.exportPdfPeriod(
                        Dates.numeric(_from),
                        Dates.numeric(_to),
                      ),
                    ),
                    style: const pw.TextStyle(
                      fontSize: 9.5,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              if (isSingleMonth)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    color: accent,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text(
                    _pdfSafe(Dates.month(refMonth)),
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
            ],
          ),
          pw.SizedBox(height: 10),
          // 1. Quadro economico + delta MoM
          pw.Row(
            children: [
              kpi(
                l10n.chartIncome,
                Money.format(income),
                sub: ratioDelta(comparison?.incomeDeltaRatio),
                valueColor: positiveColor,
              ),
              kpi(
                l10n.chartExpenses,
                Money.format(expenses),
                sub: ratioDelta(comparison?.expensesDeltaRatio),
              ),
              kpi(
                l10n.exportColSavings,
                Money.format(income - expenses),
                sub: ratioDelta(comparison?.netDeltaRatio),
                valueColor: income - expenses >= 0
                    ? positiveColor
                    : negativeColor,
              ),
              kpi(
                l10n.exportColSavingsRate,
                income == 0
                    ? '-'
                    : Money.percent(
                        ((income - expenses) / income).clamp(-1.0, 1.0),
                        decimals: 1,
                      ),
                sub: ppDelta(comparison?.savingsRateDeltaPp),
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
          // 2. Categorie
          if (sortedMacro.isNotEmpty) ...[
            sectionTitle(l10n.exportPdfByCategory),
            for (final e in sortedMacro)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 3),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: 145,
                      child: pw.Text(
                        _pdfSafe(e.key),
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Stack(
                        children: [
                          pw.Container(
                            height: 9,
                            decoration: pw.BoxDecoration(
                              color: soft,
                              borderRadius: pw.BorderRadius.circular(5),
                            ),
                          ),
                          pw.Container(
                            height: 9,
                            width: 220 * e.value / maxMacro,
                            decoration: pw.BoxDecoration(
                              color: accent,
                              borderRadius: pw.BorderRadius.circular(5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(
                      width: 76,
                      child: pw.Text(
                        _pdfSafe(Money.format(e.value)),
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                    pw.SizedBox(
                      width: 40,
                      child: pw.Text(
                        expenses == 0 ? '' : Money.percent(e.value / expenses),
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          // 3. Stato delle soglie mensili
          if (budgetStatuses.isNotEmpty) ...[
            sectionTitle(l10n.pdfSectionBudgets),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: accent),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.center,
              },
              headers: [
                l10n.pdfColCategory,
                l10n.pdfColSpent,
                l10n.pdfColLimit,
                l10n.pdfColDelta,
                l10n.pdfColStatus,
              ].map(_pdfSafe).toList(),
              data: [
                for (final b in budgetStatuses)
                  [
                    _pdfSafe(b.macroarea.label),
                    _pdfSafe(Money.formatRounded(b.spentCents)),
                    _pdfSafe(Money.formatRounded(b.limitCents)),
                    _pdfSafe(Money.formatRounded(b.remainingCents)),
                    _pdfSafe(
                      b.isExceeded
                          ? l10n.pdfBudgetStatusOver
                          : b.isWarning
                          ? l10n.pdfBudgetStatusWarn
                          : l10n.pdfBudgetStatusOk,
                    ),
                  ],
              ],
            ),
          ],
          // 4. Pareggio tra partner ("Chi deve cosa") e conto cointestato
          if (scope == BudgetScope.couple && ledger.partnerB != null) ...[
            sectionTitle(l10n.pdfSectionLedger),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: soft,
                border: pw.Border.all(color: softBorder, width: 0.6),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        _pdfSafe(l10n.pdfLedgerBalance),
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.Text(
                        _pdfSafe(
                          ledger.isSettled
                              ? l10n.widgetCoupleEven
                              : '${l10n.widgetCoupleOwes(ledger.debtor!.displayName, ledger.creditor!.displayName)} · ${Money.format(ledger.amount)}',
                        ),
                        style: pw.TextStyle(
                          fontSize: 10.5,
                          fontWeight: pw.FontWeight.bold,
                          color: ledger.isSettled
                              ? positiveColor
                              : warningColor,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    _pdfSafe(
                      '${l10n.pdfLedgerPaidThisMonth}: '
                      '${ledger.partnerA?.displayName ?? 'A'} ${Money.format(ledger.paidByAThisMonth)}  |  '
                      '${ledger.partnerB!.displayName} ${Money.format(ledger.paidByBThisMonth)}',
                    ),
                    style: const pw.TextStyle(fontSize: 8.5),
                  ),
                  if (jointFunding != null) ...[
                    pw.SizedBox(height: 4),
                    pw.Text(
                      _pdfSafe(
                        l10n.pdfJointFundingLine(
                          jointFunding.primaryJointAccount.name,
                          Money.formatRounded(
                            jointFunding.transferredA +
                                jointFunding.transferredB,
                          ),
                          Money.formatRounded(jointFunding.monthlyNeeded),
                        ),
                      ),
                      style: const pw.TextStyle(
                        fontSize: 8.5,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          // 5. Fotografia Patrimonio Netto & Conto Titoli
          sectionTitle(l10n.pdfSectionNetWorth),
          pw.Row(
            children: [
              kpi(l10n.pdfNetWorthLiquidity, Money.formatRounded(netWorth.liquidity)),
              kpi(l10n.pdfNetWorthGoals, Money.formatRounded(netWorth.goals)),
              kpi(
                l10n.pdfNetWorthInvestments,
                Money.formatRounded(netWorth.investments),
              ),
              kpi(
                l10n.pdfNetWorthTotal,
                Money.formatRounded(netWorth.netWorth),
                sub: netWorth.debts > 0
                    ? '${l10n.pdfNetWorthDebts}: -${Money.formatRounded(netWorth.debts)}'
                    : null,
                valueColor: accent,
              ),
            ],
          ),
          if (portfolio != null && !portfolio.isEmpty) ...[
            sectionTitle(l10n.pdfSectionPortfolio),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: soft,
                border: pw.Border.all(color: softBorder, width: 0.6),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    _pdfSafe(
                      l10n.pdfPortfolioSummary(
                        Money.format(portfolio.valueCents),
                        portfolio.hasCost
                            ? Money.format(portfolio.costCents)
                            : '-',
                        portfolio.hasCost
                            ? '${Money.format(portfolio.gainCents, showSign: true)}${portfolio.gainRatio != null ? ' (${Money.percent(portfolio.gainRatio!, decimals: 1)})' : ''}'
                            : '-',
                      ),
                    ),
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  if (portfolio.currencyExposure.isNotEmpty) ...[
                    pw.SizedBox(height: 4),
                    pw.Text(
                      _pdfSafe(
                        '${l10n.portfolioCurrencyExposure}: '
                        '${portfolio.currencyExposure.map((c) => '${c.currency} ${Money.percent(c.share)}').join(' · ')}',
                      ),
                      style: const pw.TextStyle(
                        fontSize: 8.5,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (_scopedAccounts.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: accent),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellAlignments: {3: pw.Alignment.centerRight},
              headers: [
                l10n.txFilterAccount,
                l10n.exportColType,
                l10n.exportColOwner,
                l10n.exportColBalance,
              ].map(_pdfSafe).toList(),
              data: [
                for (final a in _scopedAccounts)
                  [
                    _pdfSafe(a.name),
                    _pdfSafe(a.type.label),
                    _pdfSafe(
                      a.isJoint
                          ? l10n.accountsJointLabel
                          : data.nameOf(a.ownerId),
                    ),
                    _pdfSafe(Money.format(data.balanceOf(a.id))),
                  ],
              ],
            ),
          ],
          // 6. Andamento mensile (solo se multi-mese)
          if (!isSingleMonth) ...[
            sectionTitle(l10n.exportPdfMonthly),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: accent),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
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
          ],
          // 7. Obiettivi
          if (_scopedGoals.isNotEmpty) ...[
            sectionTitle(l10n.navGoals),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: accent),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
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
          // 8. Movimenti del periodo
          sectionTitle(l10n.navTransactions),
          if (transactions.length > pdfTransactionLimit)
            pw.Text(
              _pdfSafe(l10n.exportPdfTruncated(pdfTransactionLimit)),
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),
          pw.SizedBox(height: 4),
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
        subject: _l10n.exportShareSubject(period.labelFor(focusMonth)),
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
