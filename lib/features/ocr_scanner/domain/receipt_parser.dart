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
    r'(?<![\d.,])(\d{1,3}(?:[.\s]\d{3})+|\d+)\s?[,.]\s?(\d{2})(?!\d)',
  );
  static final RegExp _numericDate = RegExp(
    r'\b(\d{1,2})\s?[/\-.]\s?(\d{1,2})\s?[/\-.]\s?(\d{2,4})\b',
  );
  static final RegExp _textDate = RegExp(
    r'\b(\d{1,2})\s*(gen|feb|mar|apr|mag|giu|lug|ago|set|ott|nov|dic)[a-z]*\.?\s*(\d{2,4})\b',
    caseSensitive: false,
  );

  static const _months = {
    'gen': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'mag': 5,
    'giu': 6,
    'lug': 7,
    'ago': 8,
    'set': 9,
    'ott': 10,
    'nov': 11,
    'dic': 12,
  };

  /// Parole chiave del totale, in ordine di priorità.
  static const _totalKeywords = [
    'totale complessivo',
    'importo pagato',
    'totale euro',
    'totale eur',
    'totale €',
    'totale',
    'tot. complessivo',
    'tot.',
    'importo',
    'pagamento elettronico',
    'pagamento contante',
    'da pagare',
    'netto a pagare',
  ];

  static const _excludedTotalContext = [
    'subtotale',
    'iva',
    'imponibile',
    'resto',
    'sconto',
    'pezzi',
    'articoli',
    'tot. pz',
    'n. ',
    'non riscosso',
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
    'apple',
    'samsung',
    'elettronica',
    'elettrodomestic',
    'smartphone',
    'notebook',
    'laptop',
    'tablet',
    'televisore',
    ' tv ',
    'cuffie',
    'lavatrice',
    'lavastoviglie',
    'frigorifero',
    'aspirapolvere',
    'asciugatrice',
    'forno',
    'microonde',
    'console',
    'garanzia',
  ];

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
    final warranty = _warrantyHints.any(lower.contains);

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
    final padded = ' ${lower.replaceAll('\n', ' ')} ';
    for (final entry in _knownMerchants.entries) {
      final key = entry.key;
      final needle = key.endsWith(' ') ? ' $key' : key;
      if (padded.contains(needle)) return entry.value;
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
      if (_amount.hasMatch(line) || _numericDate.hasMatch(line)) continue;
      return _titleCase(
        line.replaceAll(RegExp(r'[^\w\sàèéìòù&\x27.-]'), '').trim(),
      );
    }
    return null;
  }

  static int? _findTotal(List<String> lines) {
    // 1. Cerca le parole chiave del totale (stessa riga o riga successiva).
    for (final keyword in _totalKeywords) {
      for (var i = 0; i < lines.length; i++) {
        final l = lines[i].toLowerCase();
        if (!l.contains(keyword)) continue;
        if (_excludedTotalContext.any(
          (x) => l.contains(x) && !keyword.contains(x),
        )) {
          continue;
        }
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
      if (_excludedTotalContext.any(l.contains) ||
          l.contains('tel') ||
          l.contains('iva')) {
        continue;
      }
      if (_numericDate.hasMatch(line)) continue;
      all.addAll(_amountsIn(line));
    }
    if (all.isEmpty) return null;
    return all
        .where((x) => x < 2000000)
        .fold<int?>(null, (m, x) => m == null ? x : math.max(m, x));
  }

  static List<int> _amountsIn(String line) {
    return _amount
        .allMatches(line)
        .map((m) {
          final whole = m.group(1)!.replaceAll(RegExp(r'[.\s]'), '');
          return int.parse(whole) * 100 + int.parse(m.group(2)!);
        })
        .where((c) => c > 0)
        .toList();
  }

  static DateTime? _findDate(String text, DateTime today) {
    final candidates = <DateTime>[];
    for (final m in _numericDate.allMatches(text)) {
      final d = int.parse(m.group(1)!);
      final mo = int.parse(m.group(2)!);
      var y = int.parse(m.group(3)!);
      if (y < 100) y += 2000;
      final date = _validDate(y, mo, d);
      if (date != null) candidates.add(date);
    }
    for (final m in _textDate.allMatches(text)) {
      final d = int.parse(m.group(1)!);
      final mo = _months[m.group(2)!.toLowerCase().substring(0, 3)];
      var y = int.parse(m.group(3)!);
      if (y < 100) y += 2000;
      if (mo == null) continue;
      final date = _validDate(y, mo, d);
      if (date != null) candidates.add(date);
    }
    // Preferisce date non future e recenti (entro 3 anni).
    final plausible = candidates
        .where(
          (d) =>
              !d.isAfter(today) &&
              d.isAfter(DateTime(today.year - 3, today.month, today.day)),
        )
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
    final scores = <Macroarea, int>{};
    for (final entry in _keywords.entries) {
      if (text.contains(entry.key)) {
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
