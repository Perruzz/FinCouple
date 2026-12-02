import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as xl;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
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
  currentMonth('Mese corrente'),
  lastThreeMonths('Ultimi 3 mesi'),
  currentYear('Anno in corso'),
  all('Tutto lo storico');

  const ExportPeriod(this.label);
  final String label;
}

/// Esportazione completa in CSV, Excel (.xlsx) e PDF, rispettando la
/// privacy: vengono esportati solo i dati visibili al partner corrente.
class ExportService {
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
    ExportPeriod.all => DateTime(2000),
  };

  late final List<FinTransaction> transactions =
      data.transactions
          .where((t) => !t.occurredOn.isBefore(_from))
          .where(
            (t) =>
                data.shareForScope(t, scope) != 0 || t.kind != TxKind.expense,
          )
          .toList()
        ..sort((a, b) => a.occurredOn.compareTo(b.occurredOn));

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

  String get fileBaseName =>
      'FinCouple_${data.scopeLabel(scope).replaceAll(' ', '')}_${Dates.iso(_from)}_${Dates.iso(data.today)}';

  List<String> get _headers => const [
    'Data',
    'Tipo',
    'Descrizione',
    'Macroarea',
    'Sottocategoria',
    'Conto',
    'Pagato da',
    'Di coppia',
    'Ripartizione',
    'Quota A',
    'Quota B',
    'Importo',
    'Fissa',
    'Note',
  ];

  int _signed(FinTransaction t) => switch (t.kind) {
    TxKind.income ||
    TxKind.goalWithdrawal ||
    TxKind.adjustment => t.amountCents,
    _ => -t.amountCents,
  };

  List<Object?> _row(FinTransaction t, {required bool numeric}) {
    Object money(int cents) => numeric ? cents / 100 : Money.plain(cents);
    return [
      numeric ? t.occurredOn : Dates.numeric(t.occurredOn),
      t.kind.label,
      t.title,
      t.macroarea?.label ?? '',
      t.subcategory ?? '',
      data.accountLabel(t.accountId),
      data.nameOf(t.partnerId),
      t.isShared ? 'Sì' : 'No',
      t.splitMode == null ? '' : data.splitModeLabel(t.splitMode!),
      t.isShared ? money(t.shareACents) : '',
      t.isShared ? money(t.shareBCents) : '',
      money(_signed(t)),
      t.isFixed ? 'Sì' : 'No',
      t.note ?? '',
    ];
  }

  // ------------------------------------------------------------------- CSV
  Uint8List buildCsv() {
    final rows = <List<Object?>>[
      _headers,
      for (final t in transactions) _row(t, numeric: false),
    ];
    // Separatore ";" + BOM: si apre correttamente con Excel in italiano.
    final text = Csv.excel().encode(rows);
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

    writeSheet(
      'Movimenti',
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
      'Mensile',
      const [
        'Mese',
        'Entrate',
        'Uscite',
        'Fisse',
        'Variabili',
        'Risparmio',
        'Tasso di risparmio',
      ],
      monthlyRows,
      widths: [18, 12, 12, 12, 12, 12, 18],
    );
    writeSheet(
      'Macroaree',
      const [
        'Macroarea',
        'Totale',
        'Movimenti',
        '% delle uscite',
        '% delle entrate',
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
      'Obiettivi',
      const [
        'Obiettivo',
        'Tipo',
        'Target',
        'Accantonato',
        'Avanzamento',
        'Scadenza',
        'Quota mensile',
      ],
      [
        for (final g in data.goals)
          [
            xl.TextCellValue(g.name),
            xl.TextCellValue(
              g.isCouple
                  ? 'Di coppia'
                  : 'Personale (${data.nameOf(g.ownerId)})',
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
      'Conti',
      const ['Conto', 'Tipo', 'Titolare', 'Visibilità', 'Saldo'],
      [
        for (final a in data.accounts)
          [
            xl.TextCellValue(a.name),
            xl.TextCellValue(a.type.label),
            xl.TextCellValue(
              a.isJoint ? 'Cointestato' : data.nameOf(a.ownerId),
            ),
            xl.TextCellValue(a.visibility.label),
            xl.DoubleCellValue(data.balanceOf(a.id) / 100),
          ],
      ],
      widths: [26, 20, 16, 14, 14],
    );

    if (defaultSheet != 'Movimenti') book.delete(defaultSheet);
    book.setDefaultSheet('Movimenti');
    final bytes = book.encode();
    if (bytes == null) throw StateError('Impossibile generare il file Excel');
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
    const accent = PdfColor.fromInt(0xFF5E8B65);
    const soft = PdfColor.fromInt(0xFFEDEADD);

    final doc = pw.Document(title: 'Report FinCouple', author: 'FinCouple');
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
              label,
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
        header: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: accent, width: 2)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'FinCouple - Report finanziario',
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
            'Generato il ${Dates.numeric(data.today)} - pagina ${context.pageNumber}/${context.pagesCount}',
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
            'Periodo: ${Dates.numeric(_from)} - ${Dates.numeric(data.today)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              kpi('Entrate', Money.format(income)),
              kpi('Uscite', Money.format(expenses)),
              kpi('Risparmio', Money.format(income - expenses)),
              kpi(
                'Tasso di risparmio',
                income == 0
                    ? '-'
                    : Money.percent((income - expenses) / income, decimals: 1),
              ),
            ],
          ),
          pw.Row(
            children: [
              kpi('Spese fisse', Money.format(fixed)),
              kpi('Spese variabili', Money.format(expenses - fixed)),
              kpi(
                'Fisse / totale',
                expenses == 0 ? '-' : Money.percent(fixed / expenses),
              ),
              kpi('Movimenti', '${transactions.length}'),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Spese per macroarea',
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
                          width: 260 * e.value / maxMacro,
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
            'Andamento mensile',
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
              'Mese',
              'Entrate',
              'Uscite',
              'Fisse',
              'Risparmio',
              'Tasso',
            ],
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
          if (data.goals.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              'Obiettivi',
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
              headers: ['Obiettivo', 'Target', 'Accantonato', '%', 'Scadenza'],
              data: [
                for (final g in data.goals)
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
            'Movimenti',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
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
            headers: ['Data', 'Descrizione', 'Macroarea', 'Conto', 'Importo'],
            data: [
              for (final t in transactions.reversed.take(400))
                [
                  Dates.numeric(t.occurredOn),
                  _pdfSafe(t.title),
                  _pdfSafe(t.macroarea?.shortLabel ?? t.kind.label),
                  _pdfSafe(data.accountLabel(t.accountId)),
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

  Future<void> share(ExportFormat format) async {
    final file = await writeFile(format);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: format.mimeType)],
        subject: 'Report FinCouple · ${period.label}',
        title: 'Esporta ${format.label}',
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
