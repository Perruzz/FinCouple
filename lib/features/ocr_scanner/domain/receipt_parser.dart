import 'dart:math' as math;

import '../../../core/domain/macroarea.dart';
import '../../../core/utils/dates.dart';

/// Dati estratti da uno scontrino tramite OCR.
class ParsedReceipt {
  const ParsedReceipt({
    this.merchant,
    this.totalCents,
    this.date,
    this.category,
    this.suggestWarranty = false,
    this.confidence = 0,
    this.rawText = '',
  });

  final String? merchant;
  final int? totalCents;
  final DateTime? date;
  final Macroarea? category;

  /// Vero per elettronica ed elettrodomestici (garanzia legale 24 mesi).
  final bool suggestWarranty;

  /// Affidabilità complessiva 0–1 (quanti campi sono stati riconosciuti).
  final double confidence;
  final String rawText;

  bool get isEmpty => merchant == null && totalCents == null && date == null;
}

/// Parser euristico per scontrini italiani ("documento commerciale").
///
/// Funziona interamente sul dispositivo: riceve il testo riconosciuto da
/// ML Kit e ne estrae totale, data, esercente e la macroarea suggerita tramite
/// un dizionario semantico di insegne e parole chiave.
abstract final class ReceiptParser {
  static final RegExp _amount = RegExp(
    r'(?<![\d.,])(\d{1,3}(?:[.\s]\d{3})+|\d{1,3}(?:,\d{3})+|\d+)\s?([,.])\s?(\d{2})(?!\d)',
  );
  static final RegExp _numericDate = RegExp(
    r'\b(\d{1,2})\s?[/\-.]\s?(\d{1,2})\s?[/\-.]\s?(\d{2,4})\b',
  );
  static final RegExp _isoDate = RegExp(
    r'\b(20\d{2})[/\-.](\d{1,2})[/\-.](\d{1,2})\b',
  );
  static final RegExp _textDate = RegExp(
    r'\b(\d{1,2})\s*(gen|jan|feb|mar|apr|mag|may|giu|jun|lug|jul|ago|aug|set|sep|ott|oct|nov|dic|dec)[a-z]*\.?\s*(\d{2,4})\b',
    caseSensitive: false,
  );
  static final RegExp _monthFirstTextDate = RegExp(
    r'\b(gen|jan|feb|mar|apr|mag|may|giu|jun|lug|jul|ago|aug|set|sep|ott|oct|nov|dic|dec)[a-z]*\.?\s*(\d{1,2}),?\s*(\d{2,4})\b',
    caseSensitive: false,
  );

  static const _months = {
    'gen': 1,
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'mag': 5,
    'may': 5,
    'giu': 6,
    'jun': 6,
    'lug': 7,
    'jul': 7,
    'ago': 8,
    'aug': 8,
    'set': 9,
    'sep': 9,
    'ott': 10,
    'oct': 10,
    'nov': 11,
    'dic': 12,
    'dec': 12,
  };

  /// Parole chiave del totale, in ordine di priorità (IT + EN).
  static const _totalKeywords = [
    'totale complessivo',
    'importo pagato',
    'totale euro',
    'totale eur',
    'totale €',
    'totale',
    'tot. complessivo',
    'tot.',
    'grand total',
    'amount paid',
    'balance due',
    'total',
    'importo',
    'pagamento elettronico',
    'pagamento contante',
    'da pagare',
    'netto a pagare',
  ];

  static const _excludedTotalContext = [
    'subtotale',
    'subtotal',
    'iva',
    'vat',
    'imponibile',
    'resto',
    'change',
    'sconto',
    'discount',
    'pezzi',
    'articoli',
    'tot. pz',
    'n. ',
    'non riscosso',
  ];

  /// Espressioni che indicano "IVA già compresa nel totale" (non una riga IVA).
  static const _ivaIncludedPhrases = [
    'iva inclusa',
    'iva compresa',
    'iva incl',
    'vat included',
    'incl. vat',
  ];

  static const _merchantNoise = [
    'documento commerciale',
    'documento di vendita',
    'scontrino',
    'fiscale',
    'p.iva',
    'p. iva',
    'partita iva',
    'c.f.',
    'cod. fisc',
    'via ',
    'viale ',
    'piazza ',
    'corso ',
    'tel',
    'www',
    'http',
    'cassa',
    'operatore',
    'benvenuti',
    'grazie',
    'vendita',
    'rt ',
    'euro',
  ];

  /// Insegne note → nome canonico e macroarea.
  static const Map<String, (String, Macroarea)> _knownMerchants = {
    'esselunga': ('Esselunga', Macroarea.alimentari),
    'coop': ('Coop', Macroarea.alimentari),
    'conad': ('Conad', Macroarea.alimentari),
    'carrefour': ('Carrefour', Macroarea.alimentari),
    'lidl': ('Lidl', Macroarea.alimentari),
    'eurospin': ('Eurospin', Macroarea.alimentari),
    'pam ': ('Pam', Macroarea.alimentari),
    'despar': ('Despar', Macroarea.alimentari),
    'iper': ('Iper', Macroarea.alimentari),
    'md spa': ('MD', Macroarea.alimentari),
    'penny': ('Penny Market', Macroarea.alimentari),
    'aldi': ('Aldi', Macroarea.alimentari),
    'bennet': ('Bennet', Macroarea.alimentari),
    'tigros': ('Tigros', Macroarea.alimentari),
    'naturasi': ('NaturaSì', Macroarea.alimentari),
    'mcdonald': ("McDonald's", Macroarea.ristoranti),
    'burger king': ('Burger King', Macroarea.ristoranti),
    'autogrill': ('Autogrill', Macroarea.ristoranti),
    'starbucks': ('Starbucks', Macroarea.ristoranti),
    'roadhouse': ('Roadhouse', Macroarea.ristoranti),
    'old wild west': ('Old Wild West', Macroarea.ristoranti),
    'eni': ('Eni', Macroarea.trasporti),
    'enilive': ('Enilive', Macroarea.trasporti),
    'q8': ('Q8', Macroarea.trasporti),
    'tamoil': ('Tamoil', Macroarea.trasporti),
    'esso': ('Esso', Macroarea.trasporti),
    'ip ': ('IP', Macroarea.trasporti),
    'trenitalia': ('Trenitalia', Macroarea.trasporti),
    'italo': ('Italo', Macroarea.trasporti),
    'autostrade': ('Autostrade', Macroarea.trasporti),
    'telepass': ('Telepass', Macroarea.trasporti),
    'farmacia': ('Farmacia', Macroarea.salute),
    'parafarmacia': ('Parafarmacia', Macroarea.salute),
    'decathlon': ('Decathlon', Macroarea.salute),
    'mediaworld': ('MediaWorld', Macroarea.shopping),
    'unieuro': ('Unieuro', Macroarea.shopping),
    'euronics': ('Euronics', Macroarea.shopping),
    'expert': ('Expert', Macroarea.shopping),
    'trony': ('Trony', Macroarea.shopping),
    'zara': ('Zara', Macroarea.shopping),
    'h&m': ('H&M', Macroarea.shopping),
    'ovs': ('OVS', Macroarea.shopping),
    'feltrinelli': ('Feltrinelli', Macroarea.shopping),
    'mondadori': ('Mondadori', Macroarea.shopping),
    'ikea': ('IKEA', Macroarea.casa),
    'leroy merlin': ('Leroy Merlin', Macroarea.casa),
    'brico': ('Brico', Macroarea.casa),
    'obi ': ('OBI', Macroarea.casa),
    'tiger': ('Tiger', Macroarea.casa),
    'acqua & sapone': ('Acqua & Sapone', Macroarea.casa),
    'hotel': ('Hotel', Macroarea.viaggi),
  };

  /// Dizionario semantico: parola chiave → (macroarea, peso).
  static const Map<String, (Macroarea, int)> _keywords = {
    'supermercato': (Macroarea.alimentari, 3),
    'market': (Macroarea.alimentari, 2),
    'alimentari': (Macroarea.alimentari, 3),
    'panificio': (Macroarea.alimentari, 3),
    'panetteria': (Macroarea.alimentari, 3),
    'macelleria': (Macroarea.alimentari, 3),
    'frutta': (Macroarea.alimentari, 2),
    'verdura': (Macroarea.alimentari, 2),
    'latte': (Macroarea.alimentari, 1),
    'pane': (Macroarea.alimentari, 1),
    'ristorante': (Macroarea.ristoranti, 4),
    'trattoria': (Macroarea.ristoranti, 4),
    'osteria': (Macroarea.ristoranti, 4),
    'pizzeria': (Macroarea.ristoranti, 4),
    'pizza': (Macroarea.ristoranti, 2),
    'coperto': (Macroarea.ristoranti, 4),
    'bar ': (Macroarea.ristoranti, 3),
    'caffe': (Macroarea.ristoranti, 2),
    'caffè': (Macroarea.ristoranti, 2),
    'cappuccino': (Macroarea.ristoranti, 2),
    'gelateria': (Macroarea.ristoranti, 3),
    'cinema': (Macroarea.ristoranti, 3),
    'carburante': (Macroarea.trasporti, 4),
    'benzina': (Macroarea.trasporti, 4),
    'gasolio': (Macroarea.trasporti, 4),
    'diesel': (Macroarea.trasporti, 3),
    'self service': (Macroarea.trasporti, 2),
    'pedaggio': (Macroarea.trasporti, 4),
    'parcheggio': (Macroarea.trasporti, 4),
    'biglietto': (Macroarea.trasporti, 2),
    'officina': (Macroarea.trasporti, 3),
    'gommista': (Macroarea.trasporti, 4),
    'farmaco': (Macroarea.salute, 3),
    'ticket': (Macroarea.salute, 1),
    'medico': (Macroarea.salute, 3),
    'dentista': (Macroarea.salute, 4),
    'ottica': (Macroarea.salute, 3),
    'palestra': (Macroarea.salute, 4),
    'parrucchiere': (Macroarea.salute, 3),
    'estetica': (Macroarea.salute, 3),
    'abbonamento': (Macroarea.abbonamenti, 3),
    'netflix': (Macroarea.abbonamenti, 5),
    'spotify': (Macroarea.abbonamenti, 5),
    'ricarica': (Macroarea.abbonamenti, 2),
    'hotel': (Macroarea.viaggi, 4),
    'albergo': (Macroarea.viaggi, 4),
    'b&b': (Macroarea.viaggi, 4),
    'volo': (Macroarea.viaggi, 3),
    'souvenir': (Macroarea.viaggi, 3),
    'ferramenta': (Macroarea.casa, 4),
    'arredamento': (Macroarea.casa, 4),
    'detersivo': (Macroarea.casa, 2),
    'lampadina': (Macroarea.casa, 2),
    'bolletta': (Macroarea.casa, 4),
    'abbigliamento': (Macroarea.shopping, 4),
    'calzature': (Macroarea.shopping, 4),
    'libreria': (Macroarea.shopping, 3),
    'profumeria': (Macroarea.shopping, 3),
    'elettronica': (Macroarea.shopping, 4),
    'smartphone': (Macroarea.shopping, 4),
    'notebook': (Macroarea.shopping, 4),
    'televisore': (Macroarea.shopping, 4),
    'cuffie': (Macroarea.shopping, 3),
    'lavatrice': (Macroarea.shopping, 4),
    'frigorifero': (Macroarea.shopping, 4),
    'aspirapolvere': (Macroarea.shopping, 3),
    'giocattoli': (Macroarea.shopping, 3),
  };

  /// Parole che suggeriscono un prodotto con garanzia legale (24 mesi).
  static const _warrantyHints = [
    'mediaworld',
    'unieuro',
    'euronics',
    'expert',
    'trony',
    'apple store',
    'iphone',
    'ipad',
    'macbook',
    'airpods',
    'samsung',
    'elettronica',
    'elettrodomestico',
    'elettrodomestici',
    'smartphone',
    'notebook',
    'laptop',
    'tablet',
    'televisore',
    'tv',
    'cuffie',
    'lavatrice',
    'lavastoviglie',
    'frigorifero',
    'aspirapolvere',
    'asciugatrice',
    'forno elettrico',
    'forno incasso',
    'microonde',
    'console',
    'garanzia',
    'warranty',
  ];

  static final Map<String, RegExp> _wordRegexCache = {};

  /// Verifica che [needle] compaia come parola/espressione intera (evita
  /// falsi positivi come "DOMENICA" → "eni", "ESPRESSO" → "esso", "TAVOLO" → "volo").
  static bool _containsWord(String text, String needle) {
    final trimmed = needle.trim();
    if (trimmed.isEmpty) return false;
    final pattern = _wordRegexCache.putIfAbsent(
      trimmed,
      () => RegExp(
        '(?:^|[^\\p{L}\\p{N}])${RegExp.escape(trimmed)}(?:\$|[^\\p{L}\\p{N}])',
        unicode: true,
      ),
    );
    return pattern.hasMatch(text);
  }

  static ParsedReceipt parse(String rawText, {DateTime? today}) {
    final now = Dates.dateOnly(today ?? DateTime.now());
    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final lower = rawText.toLowerCase();

    final known = _findKnownMerchant(lower);
    final merchant = known?.$1 ?? _guessMerchant(lines);
    final total = _findTotal(lines);
    final date = _findDate(rawText, now);
    final category = known?.$2 ?? _suggestCategory('${merchant ?? ''}\n$lower');
    final warranty = _warrantyHints.any((h) => _containsWord(lower, h));

    final found = [
      merchant != null,
      total != null,
      date != null,
      category != null,
    ].where((x) => x).length;
    return ParsedReceipt(
      merchant: merchant,
      totalCents: total,
      date: date,
      category: category,
      suggestWarranty: warranty,
      confidence: found / 4,
      rawText: rawText,
    );
  }

  static (String, Macroarea)? _findKnownMerchant(String lower) {
    for (final entry in _knownMerchants.entries) {
      if (_containsWord(lower, entry.key)) return entry.value;
    }
    return null;
  }

  static String? _guessMerchant(List<String> lines) {
    for (final line in lines.take(6)) {
      final l = line.toLowerCase();
      if (_merchantNoise.any(l.contains)) continue;
      final letters = RegExp(
        '[a-zà-ü]',
        caseSensitive: false,
      ).allMatches(line).length;
      if (letters < 3 || letters < line.length * 0.5) continue;
      if (_amount.hasMatch(line) ||
          _numericDate.hasMatch(line) ||
          _isoDate.hasMatch(line)) {
        continue;
      }
      return _titleCase(
        line.replaceAll(RegExp(r'[^\w\sàèéìòù&\x27.-]'), '').trim(),
      );
    }
    return null;
  }

  static bool _isExcludedTotalLine(String lower, {String keyword = ''}) {
    // Rimuove espressioni "IVA inclusa" prima di controllare i contesti IVA.
    var cleaned = lower;
    for (final phrase in _ivaIncludedPhrases) {
      cleaned = cleaned.replaceAll(phrase, '');
    }
    return _excludedTotalContext.any(
      (x) => cleaned.contains(x) && !keyword.contains(x),
    );
  }

  static int? _findTotal(List<String> lines) {
    // 1. Cerca le parole chiave del totale (stessa riga o riga successiva).
    for (final keyword in _totalKeywords) {
      for (var i = 0; i < lines.length; i++) {
        final l = lines[i].toLowerCase();
        if (!_containsWord(l, keyword)) continue;
        if (_isExcludedTotalLine(l, keyword: keyword)) continue;
        final sameLine = _amountsIn(lines[i]);
        if (sameLine.isNotEmpty) return sameLine.last;
        if (i + 1 < lines.length) {
          final next = _amountsIn(lines[i + 1]);
          if (next.isNotEmpty) return next.first;
        }
      }
    }
    // 2. Fallback: l'importo più alto plausibile dello scontrino.
    final all = <int>[];
    for (final line in lines) {
      final l = line.toLowerCase();
      if (_isExcludedTotalLine(l) || l.contains('tel')) continue;
      if (_numericDate.hasMatch(line) || _isoDate.hasMatch(line)) continue;
      all.addAll(_amountsIn(line));
    }
    if (all.isEmpty) return null;
    return all
        .where((x) => x < 2000000)
        .fold<int?>(null, (m, x) => m == null ? x : math.max(m, x));
  }

  static List<int> _amountsIn(String line) {
    final result = <int>[];
    for (final m in _amount.allMatches(line)) {
      final wholeRaw = m.group(1)!;
      final decSep = m.group(2)!;
      // Scarta pattern incoerenti come "1.234.56" o "1,234,56" usati come codici.
      if (wholeRaw.contains(decSep)) continue;
      final wholeDigits = wholeRaw.replaceAll(RegExp(r'[.,\s]'), '');
      if (wholeDigits.length > 9) continue;
      final whole = int.tryParse(wholeDigits);
      final cents = int.tryParse(m.group(3)!);
      if (whole == null || cents == null) continue;
      final total = whole * 100 + cents;
      if (total > 0) result.add(total);
    }
    return result;
  }

  static DateTime? _findDate(String text, DateTime today) {
    final candidates = <DateTime>[];
    for (final m in _isoDate.allMatches(text)) {
      final y = int.tryParse(m.group(1)!);
      final mo = int.tryParse(m.group(2)!);
      final d = int.tryParse(m.group(3)!);
      if (y == null || mo == null || d == null) continue;
      final date = _validDate(y, mo, d);
      if (date != null) candidates.add(date);
    }
    for (final m in _numericDate.allMatches(text)) {
      final d = int.tryParse(m.group(1)!);
      final mo = int.tryParse(m.group(2)!);
      var y = int.tryParse(m.group(3)!);
      if (d == null || mo == null || y == null) continue;
      if (y < 100) y += 2000;
      final date = _validDate(y, mo, d);
      if (date != null) candidates.add(date);
    }
    for (final m in _textDate.allMatches(text)) {
      final d = int.tryParse(m.group(1)!);
      final mo = _months[m.group(2)!.toLowerCase().substring(0, 3)];
      var y = int.tryParse(m.group(3)!);
      if (d == null || mo == null || y == null) continue;
      if (y < 100) y += 2000;
      final date = _validDate(y, mo, d);
      if (date != null) candidates.add(date);
    }
    for (final m in _monthFirstTextDate.allMatches(text)) {
      final mo = _months[m.group(1)!.toLowerCase().substring(0, 3)];
      final d = int.tryParse(m.group(2)!);
      var y = int.tryParse(m.group(3)!);
      if (d == null || mo == null || y == null) continue;
      if (y < 100) y += 2000;
      final date = _validDate(y, mo, d);
      if (date != null) candidates.add(date);
    }
    // Preferisce date non future e recenti (entro 3 anni, sicuro anche il 29 feb).
    final cutoff = Dates.clampedDay(today.year - 3, today.month, today.day);
    final plausible = candidates
        .where((d) => !d.isAfter(today) && d.isAfter(cutoff))
        .toList();
    if (plausible.isNotEmpty) return plausible.first;
    return candidates.isEmpty ? null : candidates.first;
  }

  static DateTime? _validDate(int y, int m, int d) {
    if (y < 2000 || y > 2100 || m < 1 || m > 12 || d < 1) return null;
    if (d > Dates.daysInMonth(y, m)) return null;
    return DateTime(y, m, d);
  }

  static Macroarea? _suggestCategory(String text) {
    final lower = text.toLowerCase();
    final scores = <Macroarea, int>{};
    for (final entry in _keywords.entries) {
      if (_containsWord(lower, entry.key)) {
        scores[entry.value.$1] = (scores[entry.value.$1] ?? 0) + entry.value.$2;
      }
    }
    if (scores.isEmpty) return null;
    return scores.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  static String _titleCase(String s) => s
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map(
        (w) => w.length <= 2 && w.toUpperCase() == w
            ? w
            : w[0].toUpperCase() + w.substring(1).toLowerCase(),
      )
      .join(' ');

  /// Suggerimento di macroarea a partire dal solo nome esercente (inserimento manuale).
  static Macroarea? suggestFromMerchant(String merchant) {
    final lower = merchant.toLowerCase();
    return _findKnownMerchant(lower)?.$2 ?? _suggestCategory(lower);
  }
}
