import 'dates.dart';

/// Giorni lavorativi bancari in Italia (accrediti degli stipendi).
///
/// Se il giorno di paga cade di sabato, di domenica o in una festività
/// nazionale, lo stipendio viene di norma accreditato il giorno lavorativo
/// precedente: es. paga il 27, il 27 è sabato → accredito venerdì 26.
abstract final class WorkingDays {
  /// Festività nazionali fisse (mese, giorno).
  static const _fixedHolidays = <(int, int)>{
    (1, 1), // Capodanno
    (1, 6), // Epifania
    (4, 25), // Liberazione
    (5, 1), // Festa del lavoro
    (6, 2), // Festa della Repubblica
    (8, 15), // Ferragosto
    (11, 1), // Ognissanti
    (12, 8), // Immacolata
    (12, 25), // Natale
    (12, 26), // Santo Stefano
  };

  /// Domenica di Pasqua (algoritmo di Gauss/Meeus, calendario gregoriano).
  static DateTime easterSunday(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = (h + l - 7 * m + 114) % 31 + 1;
    return DateTime(year, month, day);
  }

  static bool isHoliday(DateTime date) {
    final d = Dates.dateOnly(date);
    if (_fixedHolidays.contains((d.month, d.day))) return true;
    final easter = easterSunday(d.year);
    // Venerdì Santo (chiusura SEPA/TARGET2) e Lunedì dell'Angelo (Pasquetta).
    return Dates.isSameDay(d, Dates.addDays(easter, -2)) ||
        Dates.isSameDay(d, Dates.addDays(easter, 1));
  }

  static bool isWorkingDay(DateTime date) =>
      date.weekday <= DateTime.friday && !isHoliday(date);

  /// [date] stesso se lavorativo, altrimenti il giorno lavorativo precedente.
  static DateTime onOrBefore(DateTime date) {
    var d = Dates.dateOnly(date);
    while (!isWorkingDay(d)) {
      d = Dates.addDays(d, -1);
    }
    return d;
  }
}
