import 'dart:math' as math;

import 'package:intl/intl.dart';

/// Utility sulle date pensate per evitare i classici errori di ora legale:
/// le somme di giorni usano sempre il costruttore `DateTime(y, m, d + n)`.
abstract final class Dates {
  static DateTime today() => dateOnly(DateTime.now());

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  /// Giorno del mese limitato all'ultimo giorno valido (es. 31 → 28 febbraio).
  static DateTime clampedDay(int year, int month, int day) {
    final normalized = DateTime(year, month);
    final last = daysInMonth(normalized.year, normalized.month);
    return DateTime(normalized.year, normalized.month, math.min(day, last));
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
    return math.max(1, diff + (target.day >= now.day ? 1 : 0));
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
  static final DateFormat _day = DateFormat('d MMM', 'it_IT');
  static final DateFormat _dayYear = DateFormat('d MMM yyyy', 'it_IT');
  static final DateFormat _full = DateFormat('EEEE d MMMM', 'it_IT');
  static final DateFormat _month = DateFormat('MMMM yyyy', 'it_IT');
  static final DateFormat _monthShort = DateFormat('MMM yy', 'it_IT');
  static final DateFormat _monthOnly = DateFormat('MMM', 'it_IT');
  static final DateFormat _monthName = DateFormat('MMMM', 'it_IT');
  static final DateFormat _numeric = DateFormat('dd/MM/yyyy', 'it_IT');
  static final DateFormat _iso = DateFormat('yyyy-MM-dd');
  static final DateFormat _time = DateFormat('HH:mm', 'it_IT');

  static String day(DateTime d) => _day.format(d);
  static String dayYear(DateTime d) => _dayYear.format(d);
  static String full(DateTime d) => capitalize(_full.format(d));
  static String month(DateTime d) => capitalize(_month.format(d));
  static String monthShort(DateTime d) => capitalize(_monthShort.format(d));
  static String monthOnly(DateTime d) => capitalize(_monthOnly.format(d));

  /// Nome del mese per esteso e minuscolo ("dicembre").
  static String monthName(DateTime d) => _monthName.format(d);
  static String numeric(DateTime d) => _numeric.format(d);
  static String iso(DateTime d) => _iso.format(d);
  static String time(DateTime d) => _time.format(d);

  /// "Oggi alle 10:32", "Ieri alle 21:05", "3 dic alle 09:00".
  static String relativeWithTime(DateTime d, {DateTime? now}) =>
      '${relative(d, now: now)} alle ${time(d)}';

  /// "Oggi", "Ieri", "Domani" oppure la data breve.
  static String relative(DateTime d, {DateTime? now}) {
    final base = dateOnly(now ?? DateTime.now());
    final diff = daysBetween(base, d);
    if (diff == 0) return 'Oggi';
    if (diff == -1) return 'Ieri';
    if (diff == 1) return 'Domani';
    if (diff > 1 && diff < 7) return 'Tra $diff giorni';
    return d.year == base.year ? day(d) : dayYear(d);
  }

  /// "tra 3 mesi", "tra 12 giorni", "scaduto".
  static String countdown(DateTime target, {DateTime? now}) {
    final base = dateOnly(now ?? DateTime.now());
    final days = daysBetween(base, target);
    if (days < 0) return 'scaduto';
    if (days == 0) return 'oggi';
    if (days == 1) return 'domani';
    if (days < 45) return 'tra $days giorni';
    final months = (days / 30.4).round();
    if (months < 24) return 'tra $months mesi';
    final years = days / 365;
    return 'tra ${years.toStringAsFixed(1).replaceAll('.', ',')} anni';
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
