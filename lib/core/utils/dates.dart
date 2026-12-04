import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Utility sulle date pensate per evitare i classici errori di ora legale:
/// le somme di giorni usano sempre il costruttore `DateTime(y, m, d + n)`.
abstract final class Dates {
  static DateTime today() => dateOnly(DateTime.now());

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  /// Giorno del mese limitato all'intervallo valido (es. 31 → 28 febbraio).
  static DateTime clampedDay(int year, int month, int day) {
    final normalized = DateTime(year, month);
    final last = daysInMonth(normalized.year, normalized.month);
    return DateTime(normalized.year, normalized.month, day.clamp(1, last));
  }

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static DateTime addMonths(DateTime d, int months, {int? preferredDay}) =>
      clampedDay(d.year, d.month + months, preferredDay ?? d.day);

  static DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month);

  static DateTime endOfMonth(DateTime d) =>
      DateTime(d.year, d.month, daysInMonth(d.year, d.month));

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// Vero se [d] è compreso tra [from] e [to] (estremi inclusi, solo data).
  static bool isBetween(DateTime d, DateTime from, DateTime to) {
    final x = dateOnly(d);
    return !x.isBefore(dateOnly(from)) && !x.isAfter(dateOnly(to));
  }

  /// Numero di mesi "di calendario" tra due date (dicembre → marzo = 3).
  static int monthDiff(DateTime from, DateTime to) =>
      (to.year - from.year) * 12 + to.month - from.month;

  /// Mesi residui per un obiettivo, contando il mese corrente se non è finito.
  /// Minimo 1, così il calcolo della quota mensile non divide mai per zero.
  static int monthsLeftUntil(DateTime target, {DateTime? from}) {
    final now = dateOnly(from ?? DateTime.now());
    final diff = monthDiff(now, target);
    final targetLast = daysInMonth(target.year, target.month);
    final clampedNowDay = math.min(now.day, targetLast);
    return math.max(1, diff + (target.day >= clampedNowDay ? 1 : 0));
  }

  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Giorni rimanenti nel mese, oggi incluso.
  static int daysLeftInMonth(DateTime d) =>
      daysInMonth(d.year, d.month) - d.day + 1;

  // ------------------------------------------------------------------ format
  // I formati seguono la lingua attiva ([L10n]): "3 dic 2026" in italiano,
  // "Dec 3, 2026" in inglese.
  static final Map<String, DateFormat> _formats = {};

  static DateFormat _format(String it, String en) {
    final locale = L10n.intlLocale;
    final pattern = L10n.isEnglish ? en : it;
    return _formats.putIfAbsent(
      '$locale|$pattern',
      () => DateFormat(pattern, locale),
    );
  }

  static final DateFormat _iso = DateFormat('yyyy-MM-dd');

  static String day(DateTime d) => _format('d MMM', 'MMM d').format(d);
  static String dayYear(DateTime d) =>
      _format('d MMM yyyy', 'MMM d, yyyy').format(d);
  static String full(DateTime d) =>
      capitalize(_format('EEEE d MMMM', 'EEEE, MMMM d').format(d));
  static String month(DateTime d) =>
      capitalize(_format('MMMM yyyy', 'MMMM yyyy').format(d));
  static String monthShort(DateTime d) =>
      capitalize(_format('MMM yy', "MMM ''yy").format(d));
  static String monthOnly(DateTime d) =>
      capitalize(_format('MMM', 'MMM').format(d));

  /// Nome del mese per esteso ("dicembre" / "December").
  static String monthName(DateTime d) => _format('MMMM', 'MMMM').format(d);

  /// Iniziale del giorno della settimana per i calendari ("L" / "M").
  static String weekdayShort(DateTime d) =>
      capitalize(_format('EEE', 'EEE').format(d));
  static String numeric(DateTime d) =>
      _format('dd/MM/yyyy', 'MM/dd/yyyy').format(d);
  static String iso(DateTime d) => _iso.format(d);
  static String time(DateTime d) => _format('HH:mm', 'h:mm a').format(d);

  /// "Oggi alle 10:32", "Ieri alle 21:05", "3 dic alle 09:00".
  static String relativeWithTime(DateTime d, {DateTime? now}) =>
      L10n.current.dateAtTime(relative(d, now: now), time(d));

  /// "Oggi", "Ieri", "Domani" oppure la data breve.
  static String relative(DateTime d, {DateTime? now}) {
    final l10n = L10n.current;
    final base = dateOnly(now ?? DateTime.now());
    final diff = daysBetween(base, d);
    if (diff == 0) return l10n.dateToday;
    if (diff == -1) return l10n.dateYesterday;
    if (diff == 1) return l10n.dateTomorrow;
    if (diff > 1 && diff < 7) return l10n.dateInDays(diff);
    return d.year == base.year ? day(d) : dayYear(d);
  }

  /// Come [relative], ma da inserire a metà frase ("prossima: oggi",
  /// "next: in 2 days"): le parole relative perdono la maiuscola, le date
  /// restano come sono ("Dec 12" in inglese).
  static String relativeInline(DateTime d, {DateTime? now}) {
    final label = relative(d, now: now);
    final diff = daysBetween(dateOnly(now ?? DateTime.now()), d);
    if (diff < -1 || diff >= 7 || label.isEmpty) return label;
    return label[0].toLowerCase() + label.substring(1);
  }

  /// "tra 3 mesi", "tra 12 giorni", "scaduto".
  static String countdown(DateTime target, {DateTime? now}) {
    final l10n = L10n.current;
    final base = dateOnly(now ?? DateTime.now());
    final days = daysBetween(base, target);
    if (days < 0) return l10n.countdownExpired;
    if (days == 0) return l10n.countdownToday;
    if (days == 1) return l10n.countdownTomorrow;
    if (days < 45) return l10n.countdownDays(days);
    final months = (days / 30.4).round();
    if (months < 24) return l10n.countdownMonths(months);
    final years = (days / 365).toStringAsFixed(1);
    return l10n.countdownYears(L10n.isEnglish ? years : years.replaceAll('.', ','));
  }

  static String capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// Data ISO (`yyyy-MM-dd`) per colonne `date` di PostgreSQL.
  static String? toIsoDate(DateTime? d) => d == null ? null : iso(d);

  static DateTime? parseIsoDate(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;
    // Le colonne `date` non hanno fuso orario: si interpretano come data locale.
    return raw.length <= 10
        ? DateTime(parsed.year, parsed.month, parsed.day)
        : parsed.toLocal();
  }

  static DateTime? parseTimestamp(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
