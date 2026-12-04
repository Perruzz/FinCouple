import 'package:collection/collection.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/working_days.dart';

/// Mensilità aggiuntiva compresa nell'accredito di un mese.
class SalaryExtra {
  const SalaryExtra(this.label, this.key);

  /// Etichetta nella lingua attiva (es. "13ª mensilità").
  final String label;

  /// Chiave fissa (in italiano) dell'id deterministico dell'accredito.
  final String key;
}

/// Stipendio di una serie in un mese, con lo stato della conferma.
class SalaryOccurrence {
  const SalaryOccurrence({
    required this.income,
    required this.partner,
    required this.month,
    required this.payDate,
    required this.creditDate,
    required this.expectedCents,
    this.extras = const [],
    this.postedMain,
    this.postedExtras = const [],
    this.confirmation,
  });

  /// Versione dello stipendio valida nel giorno di paga.
  final Income income;
  final Partner partner;

  /// Mese di competenza (primo giorno).
  final DateTime month;

  /// Giorno di paga configurato (es. il 27).
  final DateTime payDate;

  /// Giorno dell'accredito: anticipato al lavorativo precedente se il
  /// giorno di paga cade nel weekend o in un festivo.
  final DateTime creditDate;

  /// Netto atteso nell'accredito (13ª/14ª comprese nel loro mese).
  final int expectedCents;
  final List<SalaryExtra> extras;

  /// Accredito già registrato in automatico (se presente).
  final FinTransaction? postedMain;
  final List<FinTransaction> postedExtras;
  final IncomeConfirmation? confirmation;

  String get seriesId => income.seriesId;
  String get key => FinanceData.confirmationKey(seriesId, month);
  bool get isAnticipated => !Dates.isSameDay(creditDate, payDate);
  bool get isConfirmed => confirmation != null;

  /// Id deterministico dell'accredito principale del mese.
  String get mainTransactionId => Ids.incomeOccurrence(seriesId, payDate);

  /// Giorni trascorsi dall'accredito previsto.
  int daysWaiting(DateTime today) => Dates.daysBetween(creditDate, today);

  /// Descrizione del movimento registrato alla conferma.
  String get merchant => extras.isEmpty
      ? income.label
      : L10n.current.salaryMerchantWithExtras(
          income.label,
          extras.map((e) => e.label).join(' + '),
        );
}

/// Stipendi da confermare nel "giorno di stipendio".
///
/// La card compare dal giorno dell'accredito (anche anticipato) e resta in
/// Home per [windowDays] giorni dopo il giorno di paga, finché lo stipendio
/// non viene confermato. In cloud ogni telefono gestisce solo gli stipendi
/// di chi lo usa; in demo e in locale quelli di entrambi i partner.
class SalaryEngine {
  SalaryEngine(this.data, {this.snoozed = const {}});

  final FinanceData data;

  /// Chiavi "serie|mese" rimandate a domani con "Più tardi".
  final Set<String> snoozed;

  /// Giorni dopo il giorno di paga in cui la conferma resta in sospeso.
  static const windowDays = 12;

  DateTime get _today => data.today;

  List<Partner> get _partners =>
      data.mode == DataMode.cloud ? [data.me] : data.partners;

  /// Serie di stipendi (con conto di accredito attivo) di un partner.
  Iterable<List<Income>> _salarySeries(Partner p) => groupBy(
    data
        .incomesOf(p.id)
        .where(
          (i) =>
              i.kind == IncomeKind.salary &&
              i.accountId != null &&
              data.accountById[i.accountId!]?.isArchived != true,
        ),
    (Income i) => i.seriesId,
  ).values;

  /// Occorrenza della serie [versions] nel mese [month].
  SalaryOccurrence? occurrence(
    Partner partner,
    List<Income> versions,
    DateTime month,
  ) {
    final m = Dates.startOfMonth(month);
    Income? version;
    DateTime? payDate;
    for (final v in versions.sorted(
      (a, b) => b.validFrom.compareTo(a.validFrom),
    )) {
      final day = Dates.clampedDay(m.year, m.month, v.payDay);
      if (v.isValidOn(day) && v.accountId != null) {
        version = v;
        payDate = day;
        break;
      }
    }
    if (version == null || payDate == null) return null;
    final extras = [
      if (version.hasThirteenth && m.month == version.thirteenthMonth)
        SalaryExtra(L10n.current.incomesThirteenth, '13ª mensilità'),
      if (version.hasFourteenth && m.month == version.fourteenthMonth)
        SalaryExtra(L10n.current.incomesFourteenth, '14ª mensilità'),
    ];
    final mainId = Ids.incomeOccurrence(version.seriesId, payDate);
    return SalaryOccurrence(
      income: version,
      partner: partner,
      month: m,
      payDate: payDate,
      creditDate: WorkingDays.onOrBefore(payDate),
      expectedCents: version.amountForMonth(m, amortized: false),
      extras: extras,
      postedMain: data.transactionById(mainId),
      postedExtras: [
        for (final e in extras)
          ?data.transactionById(
            Ids.incomeOccurrence(version.seriesId, payDate, extra: e.key),
          ),
      ],
      confirmation: data.confirmationFor(version.seriesId, m),
    );
  }

  /// Stipendi arrivati e non ancora confermati, dal più vecchio.
  List<SalaryOccurrence> pending({bool includeSnoozed = false}) {
    final result = <SalaryOccurrence>[];
    final thisMonth = Dates.startOfMonth(_today);
    final months = [
      Dates.addMonths(thisMonth, -1, preferredDay: 1),
      thisMonth,
      // Paga al giorno 1 anticipata agli ultimi giorni del mese precedente.
      Dates.addMonths(thisMonth, 1, preferredDay: 1),
    ];
    for (final partner in _partners) {
      for (final versions in _salarySeries(partner)) {
        final seriesCreated = versions
            .map((v) => Dates.dateOnly(v.createdAt))
            .reduce((a, b) => a.isBefore(b) ? a : b);
        for (final month in months) {
          final occ = occurrence(partner, versions, month);
          if (occ == null || occ.isConfirmed) continue;
          if (_today.isBefore(occ.creditDate)) continue;
          if (_today.isAfter(Dates.addDays(occ.payDate, windowDays))) continue;
          // Serie creata dopo il giorno di paga: niente da confermare.
          if (seriesCreated.isAfter(occ.payDate)) continue;
          if (!includeSnoozed && snoozed.contains(occ.key)) continue;
          result.add(occ);
        }
      }
    }
    result.sort((a, b) => a.creditDate.compareTo(b.creditDate));
    return result;
  }

  /// Prossimi accrediti non ancora confermati (per le notifiche locali).
  List<SalaryOccurrence> upcoming({int months = 2}) {
    final result = <SalaryOccurrence>[];
    final thisMonth = Dates.startOfMonth(_today);
    for (final partner in _partners) {
      for (final versions in _salarySeries(partner)) {
        for (var i = 0; i <= months; i++) {
          final occ = occurrence(
            partner,
            versions,
            Dates.addMonths(thisMonth, i, preferredDay: 1),
          );
          if (occ == null || occ.isConfirmed) continue;
          if (occ.creditDate.isBefore(_today)) continue;
          result.add(occ);
        }
      }
    }
    result.sort((a, b) => a.creditDate.compareTo(b.creditDate));
    return result;
  }

  /// Stato dello stipendio di una serie nel mese corrente (impostazioni).
  SalaryOccurrence? currentMonth(Partner partner, String seriesId) {
    final versions = data
        .incomesOf(partner.id)
        .where((i) => i.seriesId == seriesId)
        .toList();
    if (versions.isEmpty) return null;
    return occurrence(partner, versions, _today);
  }
}
