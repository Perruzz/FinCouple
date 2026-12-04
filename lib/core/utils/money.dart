import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Utility per importi in centesimi di euro.
///
/// Tutta l'app ragiona in `int` centesimi per evitare errori di arrotondamento
/// in virgola mobile: la conversione a stringa avviene solo in UI ed export.
/// La valuta è sempre l'euro; separatori e posizione del simbolo seguono la
/// lingua attiva ([L10n]): `€ 1.250,50` in italiano, `€1,250.50` in inglese.
abstract final class Money {
  static final Map<String, NumberFormat> _formats = {};

  static NumberFormat _format(String pattern) {
    final locale = L10n.intlLocale;
    return _formats.putIfAbsent(
      '$locale|$pattern',
      () => NumberFormat(pattern, locale),
    );
  }

  static NumberFormat get _amount => _format('#,##0.00');
  static NumberFormat get _amountNoDecimals => _format('#,##0');
  static NumberFormat get _compact => _format('#,##0.#');

  /// Simbolo dell'euro con la spaziatura della lingua (`€ ` / `€`).
  static String get _euro => L10n.isEnglish ? '€' : '€ ';

  /// Segno meno tipografico seguito dalla spaziatura della lingua.
  static String get _minus => L10n.isEnglish ? '−' : '− ';

  /// `€ 1.250,50` — con [showSign] anche `+ € 1.250,50` / `− € 1.250,50`
  /// (in inglese `€1,250.50`, `+€1,250.50`, `−€1,250.50`).
  static String format(
    int cents, {
    bool showSign = false,
    bool decimals = true,
  }) {
    final roundedUnits = decimals ? cents.abs() : (cents.abs() / 100).round();
    final negative = cents < 0 && roundedUnits > 0;
    final body = decimals
        ? _amount.format(cents.abs() / 100)
        // Senza decimali l'importo viene arrotondato all'euro (KPI compatti).
        : _amountNoDecimals.format(roundedUnits);
    final plus = L10n.isEnglish ? '+' : '+ ';
    final sign = negative ? _minus : (showSign && cents > 0 && roundedUnits > 0 ? plus : '');
    return '$sign$_euro$body';
  }

  /// Formato senza decimali per importi tondi e grafici (`€ 1.250`).
  static String formatRounded(int cents) {
    final rounded = (cents.abs() / 100).round();
    final negative = cents < 0 && rounded > 0;
    final body = _amountNoDecimals.format(rounded);
    return '${negative ? _minus : ''}$_euro$body';
  }

  /// Formato compatto per assi dei grafici (`€ 1,2k`, `€ 3,4 Mln` /
  /// `€1.2k`, `€3.4M`).
  static String compact(int cents) {
    final euros = cents / 100;
    final abs = euros.abs();
    final millions = L10n.isEnglish ? 'M' : ' Mln';
    // Evita "€ 1.000k" a 999.950–999.999 € e "−€ 0" tra -49 e -1 centesimi.
    if (abs >= 999950) {
      final sign = euros < 0 ? _minus : '';
      return '$sign$_euro${_compact.format(abs / 1000000)}$millions';
    }
    if (abs >= 1000) {
      final sign = euros < 0 ? _minus : '';
      return '$sign$_euro${_compact.format(abs / 1000)}k';
    }
    final rounded = abs.round();
    final sign = euros < 0 && rounded > 0 ? _minus : '';
    return '$sign$_euro${_amountNoDecimals.format(rounded)}';
  }

  /// Segnaposto mostrato al posto degli importi con la "Privacy Occhio".
  static String get masked => L10n.isEnglish ? '€••••.••' : '€ ••••,••';

  /// Segnaposto compatto (assi dei grafici, chip).
  static String get maskedShort => L10n.isEnglish ? '€•••' : '€ •••';

  /// Solo la parte numerica (`1.250,50` / `1,250.50`), utile per campi di
  /// testo ed export.
  static String plain(int cents) {
    final s = _amount.format(cents.abs() / 100);
    return cents < 0 ? '-$s' : s;
  }

  /// Importo in euro come double (solo per grafici).
  static double toDouble(int cents) => cents / 100;

  /// Converte euro (double) in centesimi con arrotondamento commerciale.
  static int fromDouble(double euros) => (euros * 100).round();

  /// Interpreta input italiani e internazionali:
  /// `1.250,50` · `1250,5` · `1250.50` · `€ 12` · `12,` → centesimi.
  /// Restituisce `null` se il testo non è un importo valido.
  ///
  /// I casi ambigui (`1.250`, `1,250`) seguono le convenzioni di [english]
  /// (di default la lingua attiva): in italiano il punto separa le migliaia,
  /// in inglese la virgola. Gli scontrini (OCR) passano `english: false`.
  static int? parse(String? input, {bool? english}) {
    if (input == null) return null;
    if (english ?? L10n.isEnglish) {
      // Scambia i ruoli di punto e virgola e riusa le regole italiane.
      input = input.replaceAllMapped(
        RegExp('[.,]'),
        (m) => m.group(0) == '.' ? ',' : '.',
      );
    }
    var s = input
        .replaceAll('€', '')
        .replaceAll(RegExp('eur', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s'), '')
        .replaceAll('−', '-');
    if (s.isEmpty) return null;
    var negative = false;
    if (s.startsWith('-')) {
      negative = true;
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }
    if (s.isEmpty || RegExp(r'[^0-9.,]').hasMatch(s)) return null;

    final lastComma = s.lastIndexOf(',');
    final lastDot = s.lastIndexOf('.');
    String integerPart;
    String decimalPart = '';

    if (lastComma >= 0 && lastDot >= 0) {
      // Il separatore che compare per ultimo è quello decimale.
      final decimalIndex = lastComma > lastDot ? lastComma : lastDot;
      integerPart = s
          .substring(0, decimalIndex)
          .replaceAll(RegExp(r'[.,]'), '');
      decimalPart = s.substring(decimalIndex + 1);
    } else if (lastComma >= 0) {
      if (','.allMatches(s).length > 1) return null;
      integerPart = s.substring(0, lastComma);
      decimalPart = s.substring(lastComma + 1);
    } else if (lastDot >= 0) {
      final parts = s.split('.');
      final dotCount = parts.length - 1;
      final after = parts.last;
      final validThousands =
          parts.first.isNotEmpty &&
          parts.first != '0' &&
          parts.skip(1).every((g) => g.length == 3);
      // `1.250` o `1.250.000` → separatore delle migliaia (stile italiano);
      // `0.250` resta decimale e `1.234.56` viene rifiutato.
      if (dotCount > 1) {
        if (!validThousands) return null;
        integerPart = s.replaceAll('.', '');
      } else if (after.length == 3 && validThousands && s.length > 4) {
        integerPart = s.replaceAll('.', '');
      } else {
        integerPart = s.substring(0, lastDot);
        decimalPart = after;
      }
    } else {
      integerPart = s;
    }

    if (integerPart.isEmpty) integerPart = '0';
    var whole = int.tryParse(integerPart);
    if (whole == null) return null;

    int fraction;
    if (decimalPart.isEmpty) {
      fraction = 0;
    } else if (decimalPart.length <= 2) {
      final parsed = int.tryParse(decimalPart.padRight(2, '0'));
      if (parsed == null) return null;
      fraction = parsed;
    } else {
      // Arrotondamento commerciale alla seconda cifra decimale (es. 12,999 → 13,00).
      final head = int.tryParse(decimalPart.substring(0, 2));
      final third = int.tryParse(decimalPart[2]);
      if (head == null || third == null) return null;
      fraction = head + (third >= 5 ? 1 : 0);
      if (fraction >= 100) {
        whole += 1;
        fraction -= 100;
      }
    }
    final cents = whole * 100 + fraction;
    return negative ? -cents : cents;
  }

  /// Percentuale nella lingua attiva (`42,5%` / `42.5%`).
  static String percent(double ratio, {int decimals = 0}) {
    final f = NumberFormat.decimalPercentPattern(
      locale: L10n.intlLocale,
      decimalDigits: decimals,
    );
    return f.format(ratio);
  }

  /// Quote di uno strumento con fino a [maxDecimals] decimali e senza zeri
  /// finali (`12,4508`, `10.000` / `12.4508`, `10,000`).
  static String quantity(double value, {int maxDecimals = 8}) {
    final pattern = '#,##0.${'#' * maxDecimals}';
    return _format(pattern).format(value);
  }

  /// Quantità per i campi di testo: senza separatore delle migliaia, così
  /// [parseQuantity] la rilegge identica (`10000`, `12,4508`).
  static String quantityInput(double value) {
    final text = _format('0.########').format(value);
    return text;
  }

  /// Interpreta una quantità decimale: un solo separatore (punto o
  /// virgola) è sempre quello decimale (`12,4508` = `12.4508`); separatori
  /// ripetuti sono migliaia (`1.000.000`); con entrambi l'ultimo è decimale
  /// (`1.000,50`, `1,000.50`).
  static double? parseQuantity(String? input) {
    if (input == null) return null;
    var s = input.replaceAll(RegExp(r'\s'), '');
    if (s.isEmpty || RegExp(r'[^0-9.,]').hasMatch(s)) return null;
    final commas = ','.allMatches(s).length;
    final dots = '.'.allMatches(s).length;
    if (commas > 0 && dots > 0) {
      final decimal = s.lastIndexOf(',') > s.lastIndexOf('.') ? ',' : '.';
      final thousands = decimal == ',' ? '.' : ',';
      s = s.replaceAll(thousands, '').replaceAll(decimal, '.');
    } else if (commas > 1 || dots > 1) {
      s = s.replaceAll(RegExp('[.,]'), '');
    } else {
      s = s.replaceAll(',', '.');
    }
    if (s.startsWith('.')) s = '0$s';
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return double.tryParse(s);
  }

  /// Prezzo unitario in una valuta qualsiasi (`€ 169,34`, `\$346,85`,
  /// `£10,72`): 4 decimali sotto l'unità, altrimenti 2.
  static String unitPrice(double value, String currency) {
    final decimals = value.abs() < 1 ? 4 : 2;
    final body = _format('#,##0.${'0' * decimals}').format(value.abs());
    final code = currency.toUpperCase();
    final symbol = switch (code) {
      'EUR' => '€',
      'USD' => '\$',
      'GBP' => '£',
      'JPY' => '¥',
      _ => '$code ',
    };
    final space = code == 'EUR' && !L10n.isEnglish ? ' ' : '';
    final sign = value < 0 ? _minus : '';
    return '$sign$symbol$space$body';
  }

  /// Numero decimale nella lingua attiva (`1,5` / `1.5`).
  static String decimal(double value, {int decimals = 1}) => value
      .toStringAsFixed(decimals)
      .replaceAll('.', L10n.isEnglish ? '.' : ',');
}
