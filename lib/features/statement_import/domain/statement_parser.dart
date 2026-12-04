import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as xl;

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../ocr_scanner/domain/receipt_parser.dart';

/// File selezionato dall'utente (CSV o Excel `.xlsx`).
class StatementFile {
  const StatementFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  bool get isExcel {
    final lower = name.toLowerCase();
    return lower.endsWith('.xlsx') ||
        (bytes.length >= 4 &&
            bytes[0] == 0x50 &&
            bytes[1] == 0x4B &&
            bytes[2] == 0x03 &&
            bytes[3] == 0x04);
  }
}

/// Esito del controllo duplicati rispetto allo storico del conto o del file.
enum DuplicateStatus {
  /// Nessuna corrispondenza trovata.
  none,

  /// Stesso conto, stesso segno e importo entro ±2 giorni (deselezionato di default).
  likelyDuplicate,

  /// Stesso importo e segno entro ±3 giorni su un altro conto visibile.
  possibleDuplicate,

  /// Riga identica ripetuta all'interno dello stesso estratto conto.
  duplicateInFile;

  bool get isDuplicate => this != none;
}

/// Mappatura delle colonne rilevate (o regolate manualmente dall'utente).
class StatementColumnMapping {
  const StatementColumnMapping({
    required this.headerRowIndex,
    required this.dateCol,
    required this.descriptionCol,
    this.amountCol,
    this.debitCol,
    this.creditCol,
    this.statusCol,
    this.delimiter,
    this.sheetName,
  });

  /// Indice della riga di intestazione (-1 se il file non ha intestazioni).
  final int headerRowIndex;
  final int dateCol;
  final int descriptionCol;
  final int? amountCol;
  final int? debitCol;
  final int? creditCol;
  final int? statusCol;
  final String? delimiter;
  final String? sheetName;

  bool get hasDualAmount => debitCol != null || creditCol != null;

  StatementColumnMapping copyWith({
    int? headerRowIndex,
    int? dateCol,
    int? descriptionCol,
    int? amountCol,
    bool clearDualAmount = false,
  }) => StatementColumnMapping(
    headerRowIndex: headerRowIndex ?? this.headerRowIndex,
    dateCol: dateCol ?? this.dateCol,
    descriptionCol: descriptionCol ?? this.descriptionCol,
    amountCol: amountCol ?? this.amountCol,
    debitCol: clearDualAmount ? null : debitCol,
    creditCol: clearDualAmount ? null : creditCol,
    statusCol: statusCol,
    delimiter: delimiter,
    sheetName: sheetName,
  );
}

/// Singola riga estratta e pronta per anteprima, modifica categoria e import.
class ImportedRow {
  const ImportedRow({
    required this.index,
    required this.date,
    required this.rawDescription,
    required this.title,
    required this.amountCents,
    required this.kind,
    this.category,
    required this.isShared,
    required this.selected,
    required this.duplicateStatus,
    this.duplicateTitle,
    this.duplicateDate,
  });

  final int index;
  final DateTime date;
  final String rawDescription;
  final String title;

  /// Importo sempre positivo in centesimi.
  final int amountCents;
  final TxKind kind;
  final Macroarea? category;
  final bool isShared;
  final bool selected;
  final DuplicateStatus duplicateStatus;
  final String? duplicateTitle;
  final DateTime? duplicateDate;

  static const _keep = Object();

  ImportedRow copyWith({
    String? title,
    TxKind? kind,
    Object? category = _keep,
    bool? isShared,
    bool? selected,
  }) => ImportedRow(
    index: index,
    date: date,
    rawDescription: rawDescription,
    title: title ?? this.title,
    amountCents: amountCents,
    kind: kind ?? this.kind,
    category: identical(category, _keep) ? this.category : category as Macroarea?,
    isShared: isShared ?? this.isShared,
    selected: selected ?? this.selected,
    duplicateStatus: duplicateStatus,
    duplicateTitle: duplicateTitle,
    duplicateDate: duplicateDate,
  );
}

/// Risultato completo del parsing di un estratto conto bancario.
class StatementParseResult {
  const StatementParseResult({
    required this.rows,
    required this.rawTable,
    required this.headers,
    required this.mapping,
    required this.detectedFormat,
    required this.skippedRows,
  });

  final List<ImportedRow> rows;
  final List<List<Object?>> rawTable;
  final List<String> headers;
  final StatementColumnMapping mapping;
  final String detectedFormat;
  final int skippedRows;

  int get selectedCount => rows.where((r) => r.selected).length;
  int get duplicateCount =>
      rows.where((r) => r.duplicateStatus.isDuplicate).length;
}

/// Parser 100% locale per estratti conto bancari CSV ed Excel (`.xlsx`).
///
/// Supporta i formati delle principali banche italiane ed europee (Intesa
/// Sanpaolo, Fineco, UniCredit, Poste, Revolut, N26, BBVA, ING, Wise):
/// - auto-rilevamento delimitatore (`;`, `,`, `\t`) ed encoding UTF-8/Latin-1;
/// - skip di righe descrittive iniziali prima della vera intestazione;
/// - colonna importo unica con segno oppure doppia colonna Dare/Avere;
/// - date italiane (`dd/MM/yyyy`, `dd.MM.yy`) e internazionali (`yyyy-MM-dd`,
///   timestamp ISO, `MM/dd/yyyy`, date Excel native e seriali);
/// - pulizia descrizione bancaria, categorizzazione intelligente (storico
///   utente + dizionario bancario + [ReceiptParser]) e rilevamento duplicati.
abstract final class StatementParser {
  static const _dateHeaders = [
    'data contabile',
    'data operazione',
    'data valuta',
    'data movimento',
    'data',
    'started date',
    'completed date',
    'booking date',
    'value date',
    'transaction date',
    'date',
  ];

  static const _descHeaders = [
    'descrizione estesa',
    'descrizione',
    'dettagli',
    'causale',
    'operazione',
    'esercente',
    'beneficiario',
    'description',
    'details',
    'merchant',
    'payee',
    'narrative',
    'reference',
    'memo',
    'concept',
  ];

  static const _amountHeaders = [
    'importo eur',
    'importo (€)',
    'importo',
    'amount eur',
    'amount',
    'valore',
    'movimento',
    'totale',
  ];

  static const _debitHeaders = [
    'uscite',
    'dare',
    'addebiti',
    'addebito',
    'spese',
    'debit',
    'outflow',
    'paid out',
    'withdrawal',
  ];

  static const _creditHeaders = [
    'entrate',
    'avere',
    'accrediti',
    'accredito',
    'credit',
    'inflow',
    'paid in',
    'deposit',
  ];

  static const _statusHeaders = ['stato', 'state', 'status'];

  static const _ignoredStatuses = {
    'reverted',
    'failed',
    'declined',
    'cancelled',
    'canceled',
    'pending',
    'annullato',
    'annullata',
    'rifiutato',
    'rifiutata',
    'stornato',
    'in attesa',
  };

  /// Dizionario esteso di causali bancarie → macroarea.
  static const Map<String, Macroarea> _bankKeywords = {
    // Casa e utenze
    'affitto': Macroarea.casa,
    'canone locazione': Macroarea.casa,
    'mutuo': Macroarea.casa,
    'rata mutuo': Macroarea.casa,
    'condominio': Macroarea.casa,
    'spese condominiali': Macroarea.casa,
    'enel': Macroarea.casa,
    'plenitude': Macroarea.casa,
    'a2a': Macroarea.casa,
    'sorgenia': Macroarea.casa,
    'iren': Macroarea.casa,
    'hera': Macroarea.casa,
    'edison': Macroarea.casa,
    'acea': Macroarea.casa,
    'luce e gas': Macroarea.casa,
    'energia elettrica': Macroarea.casa,
    'acqua potabile': Macroarea.casa,
    'tari': Macroarea.casa,
    'imu': Macroarea.casa,
    'fastweb': Macroarea.casa,
    'fibra': Macroarea.casa,
    'tim fisso': Macroarea.casa,
    'vodafone': Macroarea.casa,
    'windtre': Macroarea.casa,
    'iliad': Macroarea.casa,
    // Alimentari
    'supermercato': Macroarea.alimentari,
    'esselunga': Macroarea.alimentari,
    'carrefour': Macroarea.alimentari,
    'conad': Macroarea.alimentari,
    'coop': Macroarea.alimentari,
    'lidl': Macroarea.alimentari,
    'eurospin': Macroarea.alimentari,
    'aldi': Macroarea.alimentari,
    'bennet': Macroarea.alimentari,
    'despar': Macroarea.alimentari,
    'tigros': Macroarea.alimentari,
    'penny': Macroarea.alimentari,
    'naturasi': Macroarea.alimentari,
    'pam': Macroarea.alimentari,
    'grocery': Macroarea.alimentari,
    'whole foods': Macroarea.alimentari,
    // Ristoranti e delivery
    'deliveroo': Macroarea.ristoranti,
    'glovo': Macroarea.ristoranti,
    'just eat': Macroarea.ristoranti,
    'justeat': Macroarea.ristoranti,
    'uber eats': Macroarea.ristoranti,
    'thefork': Macroarea.ristoranti,
    'ristorante': Macroarea.ristoranti,
    'pizzeria': Macroarea.ristoranti,
    'trattoria': Macroarea.ristoranti,
    'osteria': Macroarea.ristoranti,
    'sushi': Macroarea.ristoranti,
    'bar ': Macroarea.ristoranti,
    'cafe': Macroarea.ristoranti,
    'coffee': Macroarea.ristoranti,
    // Trasporti e auto
    'atm milano': Macroarea.trasporti,
    'trenord': Macroarea.trasporti,
    'trenitalia': Macroarea.trasporti,
    'italo': Macroarea.trasporti,
    'atac': Macroarea.trasporti,
    'telepass': Macroarea.trasporti,
    'unipolmove': Macroarea.trasporti,
    'autostrade': Macroarea.trasporti,
    'uber': Macroarea.trasporti,
    'bolt': Macroarea.trasporti,
    'freenow': Macroarea.trasporti,
    'enjoy': Macroarea.trasporti,
    'sharenow': Macroarea.trasporti,
    'q8': Macroarea.trasporti,
    'enilive': Macroarea.trasporti,
    'tamoil': Macroarea.trasporti,
    'esso': Macroarea.trasporti,
    'carburante': Macroarea.trasporti,
    'bollo auto': Macroarea.trasporti,
    'assicurazione auto': Macroarea.trasporti,
    'rca': Macroarea.trasporti,
    'parking': Macroarea.trasporti,
    'parcheggio': Macroarea.trasporti,
    // Viaggi
    'booking': Macroarea.viaggi,
    'airbnb': Macroarea.viaggi,
    'ryanair': Macroarea.viaggi,
    'easyjet': Macroarea.viaggi,
    'ita airways': Macroarea.viaggi,
    'lufthansa': Macroarea.viaggi,
    'vueling': Macroarea.viaggi,
    'wizz air': Macroarea.viaggi,
    'expedia': Macroarea.viaggi,
    'hotel': Macroarea.viaggi,
    'volo': Macroarea.viaggi,
    'flight': Macroarea.viaggi,
    // Salute e benessere
    'farmacia': Macroarea.salute,
    'parafarmacia': Macroarea.salute,
    'dentista': Macroarea.salute,
    'centro medico': Macroarea.salute,
    'ospedale': Macroarea.salute,
    'clinica': Macroarea.salute,
    'palestra': Macroarea.salute,
    'virgin active': Macroarea.salute,
    'mcfit': Macroarea.salute,
    'fitactive': Macroarea.salute,
    'decathlon': Macroarea.salute,
    'parrucchiere': Macroarea.salute,
    // Abbonamenti e servizi
    'netflix': Macroarea.abbonamenti,
    'spotify': Macroarea.abbonamenti,
    'disney': Macroarea.abbonamenti,
    'dazn': Macroarea.abbonamenti,
    'prime video': Macroarea.abbonamenti,
    'amazon prime': Macroarea.abbonamenti,
    'apple.com/bill': Macroarea.abbonamenti,
    'icloud': Macroarea.abbonamenti,
    'google one': Macroarea.abbonamenti,
    'youtube': Macroarea.abbonamenti,
    'openai': Macroarea.abbonamenti,
    'chatgpt': Macroarea.abbonamenti,
    'claude': Macroarea.abbonamenti,
    'canone mensile': Macroarea.abbonamenti,
    'imposta di bollo': Macroarea.abbonamenti,
    'commissione': Macroarea.abbonamenti,
    // Shopping
    'amazon': Macroarea.shopping,
    'amzn': Macroarea.shopping,
    'zalando': Macroarea.shopping,
    'vinted': Macroarea.shopping,
    'zara': Macroarea.shopping,
    'uniqlo': Macroarea.shopping,
    'h&m': Macroarea.shopping,
    'nike': Macroarea.shopping,
    'sephora': Macroarea.shopping,
    'apple store': Macroarea.shopping,
    'mediaworld': Macroarea.shopping,
    'unieuro': Macroarea.shopping,
    'temu': Macroarea.shopping,
    'shein': Macroarea.shopping,
    'paypal': Macroarea.shopping,
    // Risparmio e investimenti
    'directa': Macroarea.risparmio,
    'degiro': Macroarea.risparmio,
    'scalable': Macroarea.risparmio,
    'trade republic': Macroarea.risparmio,
    'fineco replay': Macroarea.risparmio,
    'moneyfarm': Macroarea.risparmio,
    'fondo pensione': Macroarea.risparmio,
    'pac ': Macroarea.risparmio,
  };

  /// Analizza un file (CSV o `.xlsx`) e produce righe categorizzate con
  /// controllo duplicati.
  static StatementParseResult parseFile(
    StatementFile file, {
    FinanceData? data,
    Account? targetAccount,
    StatementColumnMapping? overrideMapping,
  }) {
    if (file.isExcel) {
      return parseXlsxBytes(
        file.bytes,
        data: data,
        targetAccount: targetAccount,
        overrideMapping: overrideMapping,
      );
    }
    return parseCsvBytes(
      file.bytes,
      data: data,
      targetAccount: targetAccount,
      overrideMapping: overrideMapping,
    );
  }

  /// Decodifica byte CSV (UTF-8 con/senza BOM, fallback Latin-1/Windows-1252).
  static StatementParseResult parseCsvBytes(
    Uint8List bytes, {
    FinanceData? data,
    Account? targetAccount,
    StatementColumnMapping? overrideMapping,
  }) {
    String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      text = latin1.decode(bytes);
    }
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    return parseCsvText(
      text,
      data: data,
      targetAccount: targetAccount,
      overrideMapping: overrideMapping,
    );
  }

  /// Analizza testo CSV bancario con auto-rilevamento separatore e colonne.
  static StatementParseResult parseCsvText(
    String text, {
    FinanceData? data,
    Account? targetAccount,
    StatementColumnMapping? overrideMapping,
  }) {
    final cleaned = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
    if (cleaned.isEmpty) {
      throw const FormatException('Empty CSV');
    }
    final delimiter = overrideMapping?.delimiter ?? detectDelimiter(cleaned);
    final decoded = Csv(
      fieldDelimiter: delimiter,
      autoDetect: false,
      dynamicTyping: false,
      skipEmptyLines: true,
    ).decode(cleaned);
    final rawTable = <List<Object?>>[
      for (final row in decoded)
        if (row.any((c) => c != null && c.toString().trim().isNotEmpty))
          row.map<Object?>((c) => c?.toString().trim() ?? '').toList(),
    ];
    return _buildResult(
      rawTable,
      detectedFormat: 'CSV ($delimiter)',
      delimiter: delimiter,
      data: data,
      targetAccount: targetAccount,
      overrideMapping: overrideMapping,
    );
  }

  /// Analizza un file Excel `.xlsx` bancario selezionando automaticamente il
  /// foglio con più movimenti.
  static StatementParseResult parseXlsxBytes(
    Uint8List bytes, {
    FinanceData? data,
    Account? targetAccount,
    StatementColumnMapping? overrideMapping,
  }) {
    final book = xl.Excel.decodeBytes(bytes);
    if (book.tables.isEmpty) {
      throw const FormatException('No sheets in workbook');
    }
    String? bestSheet = overrideMapping?.sheetName;
    if (bestSheet == null || !book.tables.containsKey(bestSheet)) {
      var maxRows = -1;
      for (final entry in book.tables.entries) {
        final nonEmpty = entry.value.rows
            .where((r) => r.any((c) => c?.value != null))
            .length;
        if (nonEmpty > maxRows) {
          maxRows = nonEmpty;
          bestSheet = entry.key;
        }
      }
    }
    final sheet = book.tables[bestSheet]!;
    final rawTable = <List<Object?>>[];
    for (final row in sheet.rows) {
      final values = row.map<Object?>((c) => _extractExcelCell(c?.value)).toList();
      if (values.any((v) => v != null && v.toString().trim().isNotEmpty)) {
        rawTable.add(values);
      }
    }
    return _buildResult(
      rawTable,
      detectedFormat: 'Excel (.xlsx)',
      sheetName: bestSheet,
      data: data,
      targetAccount: targetAccount,
      overrideMapping: overrideMapping,
    );
  }

  static Object? _extractExcelCell(xl.CellValue? value) => switch (value) {
    null => null,
    final xl.DateCellValue d => DateTime(d.year, d.month, d.day),
    final xl.DateTimeCellValue d => DateTime(d.year, d.month, d.day),
    final xl.DoubleCellValue d => d.value,
    final xl.IntCellValue i => i.value,
    final xl.TextCellValue t => t.value.toString().trim(),
    final xl.BoolCellValue b => b.value.toString(),
    final xl.FormulaCellValue f => f.formula,
    _ => value.toString().trim(),
  };

  /// Rileva il delimitatore CSV più coerente tra `;`, `,` e `\t`.
  static String detectDelimiter(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .take(25)
        .toList();
    if (lines.isEmpty) return ';';
    const candidates = [';', ',', '\t'];
    var best = ';';
    var bestScore = -1.0;
    for (final sep in candidates) {
      final counts = <int>[];
      for (final line in lines) {
        counts.add(_countOutsideQuotes(line, sep));
      }
      final nonZero = counts.where((c) => c > 0).toList();
      if (nonZero.isEmpty) continue;
      // Moda dei conteggi > 0: le righe tabellari hanno tutte lo stesso numero di separatori.
      final freq = <int, int>{};
      for (final c in nonZero) {
        freq[c] = (freq[c] ?? 0) + 1;
      }
      final top = freq.entries.reduce((a, b) => a.value >= b.value ? a : b);
      final score = top.value * 10.0 + top.key * 0.5;
      if (score > bestScore) {
        bestScore = score;
        best = sep;
      }
    }
    return best;
  }

  static int _countOutsideQuotes(String line, String sep) {
    var inQuotes = false;
    var count = 0;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (!inQuotes && ch == sep) {
        count++;
      }
    }
    return count;
  }

  static StatementParseResult _buildResult(
    List<List<Object?>> rawTable, {
    required String detectedFormat,
    String? delimiter,
    String? sheetName,
    FinanceData? data,
    Account? targetAccount,
    StatementColumnMapping? overrideMapping,
  }) {
    if (rawTable.isEmpty) {
      return StatementParseResult(
        rows: const [],
        rawTable: const [],
        headers: const [],
        mapping: StatementColumnMapping(
          headerRowIndex: -1,
          dateCol: 0,
          descriptionCol: 1,
          amountCol: 2,
          delimiter: delimiter,
          sheetName: sheetName,
        ),
        detectedFormat: detectedFormat,
        skippedRows: 0,
      );
    }

    final mapping =
        overrideMapping ??
        _detectMapping(rawTable, delimiter: delimiter, sheetName: sheetName);

    final colCount = rawTable.fold<int>(
      0,
      (m, r) => r.length > m ? r.length : m,
    );
    final headers = <String>[
      for (var c = 0; c < colCount; c++)
        mapping.headerRowIndex >= 0 && c < rawTable[mapping.headerRowIndex].length
            ? _cellText(rawTable[mapping.headerRowIndex][c]).isEmpty
                ? 'Col ${c + 1}'
                : _cellText(rawTable[mapping.headerRowIndex][c])
            : 'Col ${c + 1}',
    ];

    final startRow = mapping.headerRowIndex >= 0 ? mapping.headerRowIndex + 1 : 0;
    final dataRows = rawTable.skip(startRow).toList();

    // Auto-rileva se la colonna data è in formato americano MM/dd/yyyy.
    final monthFirst = _detectMonthFirst(dataRows, mapping.dateCol);

    // Mappa storica esercente normalizzato → (Macroarea?, bool isShared) per
    // imparare automaticamente dalle abitudini della coppia.
    final historyHints = _buildHistoryHints(data);
    final defaultShared = targetAccount?.isJoint ?? false;

    final seenInFile = <String>{};
    final rows = <ImportedRow>[];
    var skipped = 0;

    for (var i = 0; i < dataRows.length; i++) {
      final raw = dataRows[i];
      if (mapping.statusCol != null && mapping.statusCol! < raw.length) {
        final st = _cellText(raw[mapping.statusCol!]).toLowerCase();
        if (_ignoredStatuses.contains(st)) {
          skipped++;
          continue;
        }
      }
      final date = mapping.dateCol < raw.length
          ? parseDate(raw[mapping.dateCol], monthFirst: monthFirst)
          : null;
      if (date == null) {
        skipped++;
        continue;
      }

      final signedCents = _extractSignedAmount(raw, mapping);
      if (signedCents == null || signedCents == 0) {
        skipped++;
        continue;
      }

      final rawDesc = mapping.descriptionCol < raw.length
          ? _cellText(raw[mapping.descriptionCol])
          : '';
      final title = cleanBankDescription(rawDesc);
      final kind = signedCents < 0 ? TxKind.expense : TxKind.income;
      final amountCents = signedCents.abs();

      final normKey = _normalizeKey(title);
      final history = historyHints[normKey];
      final category = kind == TxKind.expense
          ? (history?.$1 ?? suggestCategory(title, rawDesc))
          : null;
      final isShared = kind == TxKind.expense &&
          (defaultShared || (history?.$2 ?? false));

      final fileKey =
          '${Dates.iso(date)}|${kind.name}|$amountCents|${rawDesc.toLowerCase()}';
      DuplicateStatus dupStatus;
      String? dupTitle;
      DateTime? dupDate;
      if (!seenInFile.add(fileKey)) {
        dupStatus = DuplicateStatus.duplicateInFile;
        dupTitle = title;
        dupDate = date;
      } else {
        final match = _findExistingDuplicate(
          data: data,
          targetAccount: targetAccount,
          date: date,
          kind: kind,
          amountCents: amountCents,
        );
        dupStatus = match.$1;
        dupTitle = match.$2;
        dupDate = match.$3;
      }

      final selected =
          dupStatus != DuplicateStatus.likelyDuplicate &&
          dupStatus != DuplicateStatus.duplicateInFile;

      rows.add(
        ImportedRow(
          index: rows.length,
          date: date,
          rawDescription: rawDesc,
          title: title.isEmpty
              ? (kind == TxKind.income
                    ? L10n.current.importKindIncome
                    : L10n.current.importKindExpense)
              : title,
          amountCents: amountCents,
          kind: kind,
          category: category,
          isShared: isShared,
          selected: selected,
          duplicateStatus: dupStatus,
          duplicateTitle: dupTitle,
          duplicateDate: dupDate,
        ),
      );
    }

    return StatementParseResult(
      rows: rows,
      rawTable: rawTable,
      headers: headers,
      mapping: mapping,
      detectedFormat: detectedFormat,
      skippedRows: skipped,
    );
  }

  static StatementColumnMapping _detectMapping(
    List<List<Object?>> table, {
    String? delimiter,
    String? sheetName,
  }) {
    // 1. Cerca una riga di intestazione tra le prime 20 righe.
    var bestHeaderIdx = -1;
    var bestScore = 0;
    StatementColumnMapping? best;

    final scanLimit = table.length < 20 ? table.length : 20;
    for (var r = 0; r < scanLimit; r++) {
      final row = table[r];
      if (row.length < 2) continue;
      final cells = [for (final c in row) _cellText(c).toLowerCase()];
      final dateCol = _matchHeader(cells, _dateHeaders);
      final descCol = _matchHeader(cells, _descHeaders, exclude: {?dateCol});
      final amountCol = _matchHeader(
        cells,
        _amountHeaders,
        exclude: {?dateCol, ?descCol},
      );
      final debitCol = _matchHeader(
        cells,
        _debitHeaders,
        exclude: {?dateCol, ?descCol, ?amountCol},
      );
      final creditCol = _matchHeader(
        cells,
        _creditHeaders,
        exclude: {?dateCol, ?descCol, ?amountCol, ?debitCol},
      );
      final statusCol = _matchHeader(
        cells,
        _statusHeaders,
        exclude: {?dateCol, ?descCol, ?amountCol, ?debitCol, ?creditCol},
      );

      var score = 0;
      if (dateCol != null) score += 3;
      if (descCol != null) score += 2;
      if (amountCol != null) score += 3;
      if (debitCol != null || creditCol != null) score += 3;
      if (score > bestScore &&
          dateCol != null &&
          (amountCol != null || debitCol != null || creditCol != null)) {
        bestScore = score;
        bestHeaderIdx = r;
        final fallbackDesc = _pickFallbackDescriptionCol(
          row.length,
          exclude: {dateCol, ?amountCol, ?debitCol, ?creditCol, ?statusCol},
        );
        best = StatementColumnMapping(
          headerRowIndex: bestHeaderIdx,
          dateCol: dateCol,
          descriptionCol: descCol ?? fallbackDesc,
          amountCol: amountCol,
          debitCol: debitCol,
          creditCol: creditCol,
          statusCol: statusCol,
          delimiter: delimiter,
          sheetName: sheetName,
        );
      }
    }
    if (best != null) return best;

    // 2. Fallback senza intestazioni: deduce colonne dai contenuti delle prime righe.
    final cols = table.fold<int>(0, (m, r) => r.length > m ? r.length : m);
    var dateCol = 0;
    var bestDateHits = -1;
    var amountCol = cols > 2 ? 2 : (cols - 1).clamp(0, cols);
    var bestAmtHits = -1;
    final sample = table.take(15).toList();
    for (var c = 0; c < cols; c++) {
      var dateHits = 0;
      var amtHits = 0;
      for (final row in sample) {
        if (c >= row.length) continue;
        if (parseDate(row[c]) != null) dateHits++;
        if (parseSignedAmountCents(row[c]) != null) amtHits++;
      }
      if (dateHits > bestDateHits) {
        bestDateHits = dateHits;
        dateCol = c;
      }
      if (c != dateCol && amtHits > bestAmtHits) {
        bestAmtHits = amtHits;
        amountCol = c;
      }
    }
    final descCol = _pickFallbackDescriptionCol(
      cols,
      exclude: {dateCol, amountCol},
    );
    return StatementColumnMapping(
      headerRowIndex: -1,
      dateCol: dateCol,
      descriptionCol: descCol,
      amountCol: amountCol,
      delimiter: delimiter,
      sheetName: sheetName,
    );
  }

  static int? _matchHeader(
    List<String> cells,
    List<String> keywords, {
    Set<int> exclude = const {},
  }) {
    // Prima corrispondenze esatte, poi sottostringa in ordine di priorità.
    for (final kw in keywords) {
      for (var i = 0; i < cells.length; i++) {
        if (exclude.contains(i)) continue;
        if (cells[i] == kw) return i;
      }
    }
    for (final kw in keywords) {
      for (var i = 0; i < cells.length; i++) {
        if (exclude.contains(i)) continue;
        if (cells[i].contains(kw)) return i;
      }
    }
    return null;
  }

  static int _pickFallbackDescriptionCol(
    int cols, {
    required Set<int> exclude,
  }) {
    for (var c = 0; c < cols; c++) {
      if (!exclude.contains(c)) return c;
    }
    return 0;
  }

  static int? _extractSignedAmount(
    List<Object?> row,
    StatementColumnMapping mapping,
  ) {
    if (mapping.amountCol != null && mapping.amountCol! < row.length) {
      final v = parseSignedAmountCents(row[mapping.amountCol!]);
      if (v != null && v != 0) return v;
    }
    if (mapping.hasDualAmount) {
      final debit =
          mapping.debitCol != null && mapping.debitCol! < row.length
          ? parseSignedAmountCents(row[mapping.debitCol!])
          : null;
      final credit =
          mapping.creditCol != null && mapping.creditCol! < row.length
          ? parseSignedAmountCents(row[mapping.creditCol!])
          : null;
      if (debit != null && debit != 0) return -debit.abs();
      if (credit != null && credit != 0) return credit.abs();
    }
    return null;
  }

  static bool _detectMonthFirst(List<List<Object?>> rows, int dateCol) {
    final slash = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{2,4})');
    var firstGt12 = 0;
    var secondGt12 = 0;
    for (final row in rows.take(40)) {
      if (dateCol >= row.length) continue;
      final s = _cellText(row[dateCol]);
      final m = slash.firstMatch(s);
      if (m == null) continue;
      final a = int.tryParse(m.group(1)!) ?? 0;
      final b = int.tryParse(m.group(2)!) ?? 0;
      if (a > 12) firstGt12++;
      if (b > 12) secondGt12++;
    }
    return secondGt12 > 0 && firstGt12 == 0;
  }

  /// Parsing robusto di date italiane, ISO, americane e seriali Excel.
  static DateTime? parseDate(Object? raw, {bool monthFirst = false}) {
    if (raw == null) return null;
    if (raw is DateTime) return Dates.dateOnly(raw);
    if (raw is num) {
      // Numero seriale Excel (1900 epoch: 25569 = 1970-01-01).
      final serial = raw.floor();
      if (serial >= 36526 && serial <= 73050) {
        final epoch = DateTime.utc(1899, 12, 30);
        final d = epoch.add(Duration(days: serial));
        return DateTime(d.year, d.month, d.day);
      }
      return null;
    }
    final s = raw.toString().trim();
    if (s.isEmpty) return null;

    // 1. ISO yyyy-MM-dd (anche con orario "2026-11-28 14:32:00" o "2026-11-28T...").
    final iso = RegExp(r'^(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})').firstMatch(s);
    if (iso != null) {
      return _validDate(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }

    // 2. Numerica dd/MM/yyyy, dd-MM-yyyy, dd.MM.yy (o MM/dd/yyyy se monthFirst).
    final numMatch = RegExp(
      r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})',
    ).firstMatch(s);
    if (numMatch != null) {
      final first = int.parse(numMatch.group(1)!);
      final second = int.parse(numMatch.group(2)!);
      var year = int.parse(numMatch.group(3)!);
      if (year < 100) year += 2000;
      final d = monthFirst ? second : first;
      final m = monthFirst ? first : second;
      return _validDate(year, m, d);
    }

    // 3. Date testuali IT/EN tramite ReceiptParser fallback.
    final parsed = ReceiptParser.parse(s);
    if (parsed.date != null) return Dates.dateOnly(parsed.date!);
    return null;
  }

  static DateTime? _validDate(int y, int m, int d) {
    if (y < 2000 || y > 2100 || m < 1 || m > 12 || d < 1) return null;
    if (d > Dates.daysInMonth(y, m)) return null;
    return DateTime(y, m, d);
  }

  /// Parsing robusto di importi con segno (IT `1.250,50`, EN `1,250.50`,
  /// contabile `(45,90)`, simboli `€`/`EUR`/`$`, numeri nativi Excel).
  static int? parseSignedAmountCents(Object? raw) {
    if (raw == null) return null;
    if (raw is num) {
      if (raw.isNaN || raw.isInfinite) return null;
      return (raw * 100).round();
    }
    var s = raw.toString().trim();
    if (s.isEmpty) return null;

    var negative = false;
    if (s.startsWith('(') && s.endsWith(')')) {
      negative = true;
      s = s.substring(1, s.length - 1).trim();
    }
    s = s
        .replaceAll('€', '')
        .replaceAll('\$', '')
        .replaceAll('£', '')
        .replaceAll(RegExp(r'\b(EUR|USD|GBP|CHF)\b', caseSensitive: false), '')
        .replaceAll('−', '-')
        .replaceAll('\u00A0', '')
        .replaceAll(' ', '')
        .trim();

    if (s.startsWith('-')) {
      negative = true;
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }
    if (s.endsWith('-')) {
      negative = true;
      s = s.substring(0, s.length - 1);
    }
    if (s.isEmpty) return null;

    // Verifica caratteri consentiti.
    if (!RegExp(r'^[0-9.,]+$').hasMatch(s)) return null;

    final lastComma = s.lastIndexOf(',');
    final lastDot = s.lastIndexOf('.');
    String normalized;
    if (lastComma >= 0 && lastDot >= 0) {
      // L'ultimo dei due è il separatore decimale.
      if (lastComma > lastDot) {
        normalized = s.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = s.replaceAll(',', '');
      }
    } else if (lastComma >= 0) {
      final frac = s.length - lastComma - 1;
      final commaCount = ','.allMatches(s).length;
      if (commaCount == 1 && frac <= 2) {
        normalized = s.replaceAll(',', '.');
      } else if (frac == 3) {
        // Es. "1,250" → migliaia EN
        normalized = s.replaceAll(',', '');
      } else {
        normalized = s.replaceAll(',', '.');
      }
    } else if (lastDot >= 0) {
      final frac = s.length - lastDot - 1;
      final dotCount = '.'.allMatches(s).length;
      if (dotCount == 1 && frac <= 2) {
        normalized = s;
      } else if (frac == 3) {
        // Es. "1.250" → migliaia IT
        normalized = s.replaceAll('.', '');
      } else {
        normalized = s;
      }
    } else {
      normalized = s;
    }

    final parsed = double.tryParse(normalized);
    if (parsed == null) return null;
    final cents = (parsed * 100).round();
    return negative ? -cents : cents;
  }

  /// Pulisce prefissi e rumore tipico delle causali bancarie italiane/UE.
  static String cleanBankDescription(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return '';
    final prefixes = [
      RegExp(
        r'^(pagamento\s+(pos|carta|contactless|bancomat|apple\s*pay|google\s*pay)|addebito\s+(diretto\s+)?sdd|bonifico\s+(sepa\s+)?(disposto|istantaneo|a\s+favore\s+di|da)?|accredito\s+bonifico|acquisto\s+carta|pos\s+internazionale|pos\s+|carta\s+\*?\d{4})\s*[:\-–]?\s*',
        caseSensitive: false,
      ),
      RegExp(r'^card\s+payment\s+to\s+', caseSensitive: false),
      RegExp(r'^direct\s+debit\s*[:\-–]?\s*', caseSensitive: false),
    ];
    for (var pass = 0; pass < 2; pass++) {
      for (final p in prefixes) {
        s = s.replaceFirst(p, '').trim();
      }
    }
    // Rimuove date ridondanti in testa o in coda (es. "DEL 28/11/2026").
    s = s
        .replaceAll(
          RegExp(r'\bdel\s+\d{1,2}[/\-.]\d{1,2}[/\-.]\d{2,4}\b', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
    if (s.length > 64) s = s.substring(0, 64).trim();
    // Se tutto MAIUSCOLO, applica Title Case leggibile.
    if (s.length >= 4 && s == s.toUpperCase() && s != s.toLowerCase()) {
      s = s
          .split(' ')
          .where((w) => w.isNotEmpty)
          .map(
            (w) => w.length <= 2
                ? w
                : w[0].toUpperCase() + w.substring(1).toLowerCase(),
          )
          .join(' ');
    }
    return s;
  }

  /// Suggerisce la macroarea combinando [ReceiptParser] e il dizionario bancario.
  static Macroarea? suggestCategory(String title, [String raw = '']) {
    final fromReceipt = ReceiptParser.suggestFromMerchant('$title $raw');
    if (fromReceipt != null) return fromReceipt;
    final lower = '$title $raw'.toLowerCase();
    for (final entry in _bankKeywords.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return null;
  }

  static Map<String, (Macroarea?, bool)> _buildHistoryHints(FinanceData? data) {
    if (data == null) return const {};
    final map = <String, (Macroarea?, bool)>{};
    for (final t in data.transactions) {
      if (t.kind != TxKind.expense) continue;
      final key = _normalizeKey(t.merchant ?? '');
      if (key.length < 3 || map.containsKey(key)) continue;
      map[key] = (t.macroarea, t.isShared);
    }
    return map;
  }

  static (DuplicateStatus, String?, DateTime?) _findExistingDuplicate({
    required FinanceData? data,
    required Account? targetAccount,
    required DateTime date,
    required TxKind kind,
    required int amountCents,
  }) {
    if (data == null) return (DuplicateStatus.none, null, null);
    final d0 = Dates.dateOnly(date);
    FinTransaction? possibleMatch;

    for (final existing in data.allTransactions) {
      if (existing.deletedAt != null) continue;
      if (existing.kind != kind) continue;
      if (existing.amountCents != amountCents) continue;
      final diffDays = Dates.dateOnly(existing.occurredOn).difference(d0).inDays.abs();
      if (targetAccount != null && existing.accountId == targetAccount.id) {
        if (diffDays <= 2) {
          return (
            DuplicateStatus.likelyDuplicate,
            existing.title,
            existing.occurredOn,
          );
        }
      } else if (diffDays <= 3 &&
          data.visibleAccountById.containsKey(existing.accountId)) {
        possibleMatch ??= existing;
      }
    }

    if (possibleMatch != null) {
      return (
        DuplicateStatus.possibleDuplicate,
        possibleMatch.title,
        possibleMatch.occurredOn,
      );
    }
    return (DuplicateStatus.none, null, null);
  }

  static String _normalizeKey(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9àèéìòù]+'), ' ')
      .trim();

  static String _cellText(Object? cell) => cell?.toString().trim() ?? '';

  /// Genera un estratto conto bancario CSV realistico per provare subito il
  /// flusso (inclusi 2 duplicati reali del conto scelto se presenti in [data]).
  static StatementFile sampleStatement(FinanceData data, Account account) {
    final en = L10n.isEnglish;
    final today = data.today;
    final rows = <String>[
      en
          ? 'Date,Description,Amount'
          : 'Data contabile;Descrizione;Importo',
    ];
    final sep = en ? ',' : ';';
    String fmtDate(DateTime d) => en
        ? Dates.iso(d)
        : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    String fmtAmt(int signedCents) {
      final sign = signedCents < 0 ? '-' : '';
      final abs = signedCents.abs();
      final whole = abs ~/ 100;
      final dec = (abs % 100).toString().padLeft(2, '0');
      return en ? '$sign$whole.$dec' : '$sign$whole,$dec';
    }

    // 1. Aggiunge fino a 2 movimenti già presenti sul conto per mostrare dal
    // vivo il rilevamento duplicati.
    final existing = data.transactions
        .where(
          (t) =>
              t.accountId == account.id &&
              (t.kind == TxKind.expense || t.kind == TxKind.income),
        )
        .take(2)
        .toList();
    for (final t in existing) {
      final signed = t.kind == TxKind.expense ? -t.amountCents : t.amountCents;
      final prefix = en ? 'CARD PAYMENT TO ' : 'PAGAMENTO POS ';
      rows.add('${fmtDate(t.occurredOn)}$sep$prefix${t.title.toUpperCase()}$sep${fmtAmt(signed)}');
    }

    // 2. Nuovi movimenti realistici da categorizzare.
    final samples = en
        ? [
            (Dates.addDays(today, -1), 'CARD PAYMENT TO ESSELUNGA MILANO', -6420),
            (Dates.addDays(today, -2), 'DIRECT DEBIT ENEL ENERGIA LUCE', -8950),
            (Dates.addDays(today, -3), 'DELIVEROO DINNER ORDER', -3240),
            (Dates.addDays(today, -4), 'ENILIVE SELF FUEL', -5500),
            (Dates.addDays(today, -6), 'SPOTIFY DUO SUBSCRIPTION', -1499),
            (Dates.addDays(today, -8), 'EXPENSE REIMBURSEMENT', 12000),
          ]
        : [
            (Dates.addDays(today, -1), 'PAGAMENTO POS ESSELUNGA MILANO', -6420),
            (Dates.addDays(today, -2), 'ADDEBITO SDD ENEL ENERGIA LUCE', -8950),
            (Dates.addDays(today, -3), 'PAGAMENTO CARTA DELIVEROO CENA', -3240),
            (Dates.addDays(today, -4), 'PAGAMENTO POS ENILIVE CARBURANTE', -5500),
            (Dates.addDays(today, -6), 'ADDEBITO SDD SPOTIFY DUO', -1499),
            (Dates.addDays(today, -8), 'BONIFICO SEPA RIMBORSO SPESE', 12000),
          ];
    for (final (d, desc, amt) in samples) {
      rows.add('${fmtDate(d)}$sep$desc$sep${fmtAmt(amt)}');
    }

    final csvText = '${rows.join('\n')}\n';
    return StatementFile(
      name: en ? 'bank_statement_demo.csv' : 'estratto_conto_demo.csv',
      bytes: Uint8List.fromList(utf8.encode(csvText)),
    );
  }
}
