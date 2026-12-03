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
    final negative = cents < 0;
    final body = decimals
        ? _amount.format(cents.abs() / 100)
        // Senza decimali l'importo viene arrotondato all'euro (KPI compatti).
        : _amountNoDecimals.format((cents.abs() / 100).round());
    final plus = L10n.isEnglish ? '+' : '+ ';
    final sign = negative ? _minus : (showSign && cents > 0 ? plus : '');
    return '$sign$_euro$body';
  }

  /// Formato senza decimali per importi tondi e grafici (`€ 1.250`).
  static String formatRounded(int cents) {
    final negative = cents < 0;
    final body = _amountNoDecimals.format((cents.abs() / 100).round());
    return '${negative ? _minus : ''}$_euro$body';
  }

  /// Formato compatto per assi dei grafici (`€ 1,2k`, `€ 3,4 Mln` /
  /// `€1.2k`, `€3.4M`).
  static String compact(int cents) {
    final euros = cents / 100;
    final abs = euros.abs();
    final sign = euros < 0 ? '−' : '';
    final millions = L10n.isEnglish ? 'M' : ' Mln';
    if (abs >= 1000000) {
      return '$sign$_euro${_compact.format(abs / 1000000)}$millions';
    }
    if (abs >= 1000) return '$sign$_euro${_compact.format(abs / 1000)}k';
    return '$sign$_euro${_amountNoDecimals.format(abs)}';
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
        .replaceAll('EUR', '')
        .replaceAll(RegExp(r'\s'), '')
        .replaceAll('−', '-');
    if (s.isEmpty) return null;
    var negative = false;
    if (s.startsWith('-')) {
      negative = true;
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
      integerPart = s.substring(0, lastComma).replaceAll(',', '');
      decimalPart = s.substring(lastComma + 1);
    } else if (lastDot >= 0) {
      final after = s.substring(lastDot + 1);
      final dotCount = '.'.allMatches(s).length;
      // `1.250` o `1.250.000` → separatore delle migliaia (stile italiano).
      if (after.length == 3 && (dotCount > 1 || s.length > 4)) {
        integerPart = s.replaceAll('.', '');
      } else if (dotCount > 1) {
        integerPart = s.replaceAll('.', '');
      } else {
        integerPart = s.substring(0, lastDot);
        decimalPart = after;
      }
    } else {
      integerPart = s;
    }

    if (integerPart.isEmpty) integerPart = '0';
    if (decimalPart.length > 2) decimalPart = decimalPart.substring(0, 2);
    decimalPart = decimalPart.padRight(2, '0');

    final whole = int.tryParse(integerPart);
    final fraction = int.tryParse(decimalPart);
    if (whole == null || fraction == null) return null;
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

  /// Numero decimale nella lingua attiva (`1,5` / `1.5`).
  static String decimal(double value, {int decimals = 1}) =>
      value.toStringAsFixed(decimals).replaceAll('.', L10n.isEnglish ? '.' : ',');
}
