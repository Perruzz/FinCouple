import 'package:collection/collection.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/working_days.dart';

enum CalendarEventType {
  salary,
  extraSalary,
  recurring,
  transfer,
  scheduled,
  uncertain,
  goalDeadline,
  warranty;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      salary => l10n.eventSalary,
      extraSalary => l10n.eventExtraSalary,
      recurring => l10n.eventRecurring,
      transfer => l10n.eventTransfer,
      scheduled => l10n.eventScheduled,
      uncertain => l10n.eventUncertain,
      goalDeadline => l10n.eventGoalDeadline,
      warranty => l10n.eventWarranty,
    };
  }

  bool get isIncome => this == salary || this == extraSalary;
}

/// Evento finanziario mostrato sul calendario e usato dal motore previsionale.
class CalendarEvent {
  const CalendarEvent({
    required this.date,
    required this.type,
    required this.title,
    required this.amountCents,
    this.minCents,
    this.maxCents,
    this.refId,
    this.ownerId,
    this.accountId,
    this.toAccountId,
    this.isShared = false,
    this.isPaid = false,
    this.category,
    this.periodEnd,
  });

  final DateTime date;
  final CalendarEventType type;
  final String title;

  /// Importo (per le spese incerte: stima prudenziale = massimo).
  final int amountCents;
  final int? minCents;
  final int? maxCents;
  final String? refId;
  final String? ownerId;
  final String? accountId;
  final String? toAccountId;
  final bool isShared;

  /// Addebito già registrato (ricorrenze con registrazione automatica).
  final bool isPaid;
  final Macroarea? category;
  final DateTime? periodEnd;

  bool get isOutflow =>
      !type.isIncome &&
      type != CalendarEventType.goalDeadline &&
      type != CalendarEventType.warranty;

  bool get isUncertain => type == CalendarEventType.uncertain;

  int get optimisticCents => minCents ?? amountCents;
}

enum LiquidityLevel { ok, warning, danger }

enum LiquidityScopeKind { me, partner, joint }

/// Indicatore "Liquidità reale disponibile" per un ambito.
class LiquidityIndicator {
  const LiquidityIndicator({
    required this.kind,
    required this.label,
    required this.partner,
    required this.balance,
    required this.upcoming,
    required this.upcomingOptimistic,
    required this.inflows,
    required this.items,
    required this.accountIds,
    required this.partial,
    required this.horizonDays,
  });

  final LiquidityScopeKind kind;
  final String label;

  /// Partner dell'ambito (null per il conto cointestato, "Nostro").
  final Partner? partner;

  /// Saldo attuale dei conti liquidi dell'ambito.
  final int balance;

  /// Spese programmate imminenti (stima prudenziale).
  final int upcoming;
  final int upcomingOptimistic;

  /// Entrate previste nello stesso orizzonte (solo informative).
  final int inflows;
  final List<CalendarEvent> items;
  final List<String> accountIds;
  final bool partial;
  final int horizonDays;

  /// Saldo attuale − spese programmate imminenti.
  int get available => balance - upcoming;

  /// Quota del saldo già impegnata (≥ 1 significa che le spese superano il saldo).
  double get pressure {
    if (upcoming <= 0) return 0;
    if (balance <= 0) return 1.5;
    return upcoming / balance;
  }

  LiquidityLevel get level {
    if (available < 0 || pressure >= 1) return LiquidityLevel.danger;
    if (pressure >= 0.6) return LiquidityLevel.warning;
    return LiquidityLevel.ok;
  }

  bool get hasAccounts => accountIds.isNotEmpty;
}

/// Punto della proiezione di liquidità.
class ProjectionPoint {
  const ProjectionPoint(this.date, this.prudential, this.optimistic);

  final DateTime date;
  final int prudential;
  final int optimistic;
}

/// Motore previsionale: calendario degli eventi, liquidità reale e proiezioni.
class ForecastEngine {
  ForecastEngine(this.data);

  final FinanceData data;

  DateTime get _today => data.today;

  late final Set<String> _postedIds = {
    for (final t in data.allTransactions) t.id,
  };

  /// Tutti gli eventi nell'intervallo (estremi inclusi), ordinati per data.
  List<CalendarEvent> eventsBetween(
    DateTime from,
    DateTime to, {
    bool includePaid = true,
  }) {
    final start = Dates.dateOnly(from);
    final end = Dates.dateOnly(to);
    final events = <CalendarEvent>[
      ..._incomeEvents(start, end),
      ..._recurringEvents(start, end),
      ..._scheduledEvents(start, end),
      ..._goalEvents(start, end),
      ..._warrantyEvents(start, end),
    ];
    if (!includePaid) events.removeWhere((e) => e.isPaid);
    events.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.type.index.compareTo(b.type.index);
    });
    return events;
  }

  Map<DateTime, List<CalendarEvent>> eventsByDay(DateTime from, DateTime to) =>
      groupBy(
        eventsBetween(from, to),
        (CalendarEvent e) => Dates.dateOnly(e.date),
      );

  Iterable<CalendarEvent> _incomeEvents(DateTime start, DateTime end) sync* {
    // Estende al mese successivo: uno stipendio con paga il 1° che cade in un
    // festivo o weekend (es. 1° gennaio) può essere anticipato a fine mese.
    final monthLimit = Dates.addMonths(
      Dates.startOfMonth(end),
      1,
      preferredDay: 1,
    );
    for (final partner in data.partners) {
      final bySeries = groupBy(
        data.incomesOf(partner.id),
        (Income i) => i.seriesId,
      );
      for (final versions in bySeries.values) {
        final sorted = versions.sorted(
          (a, b) => b.validFrom.compareTo(a.validFrom),
        );
        var month = Dates.startOfMonth(start);
        while (!month.isAfter(monthLimit)) {
          Income? v;
          for (final candidate in sorted) {
            final payDate = Dates.clampedDay(
              month.year,
              month.month,
              candidate.payDay,
            );
            if (candidate.isValidOn(payDate)) {
              v = candidate;
              break;
            }
          }
          if (v != null) {
            final payDate = Dates.clampedDay(month.year, month.month, v.payDay);
            // Weekend o festivo: l'accredito arriva il giorno lavorativo prima.
            final creditDate = WorkingDays.onOrBefore(payDate);
            final confirmation = data.confirmationFor(v.seriesId, month);
            if (confirmation != null) {
              // Stipendio confermato: un solo evento con l'importo reale
              // nella data di accredito confermata.
              if (confirmation.isReceived &&
                  Dates.isBetween(confirmation.payDate, start, end)) {
                yield CalendarEvent(
                  date: confirmation.payDate,
                  type: CalendarEventType.salary,
                  title: '${v.label} · ${partner.displayName}',
                  amountCents: confirmation.amountCents,
                  refId: v.id,
                  ownerId: partner.id,
                  accountId: confirmation.accountId ?? v.accountId,
                  isPaid: true,
                );
              }
            } else if (Dates.isBetween(creditDate, start, end)) {
              final paid = _postedIds.contains(
                Ids.incomeOccurrence(v.seriesId, payDate),
              );
              yield CalendarEvent(
                date: creditDate,
                type: CalendarEventType.salary,
                title: '${v.label} · ${partner.displayName}',
                amountCents: v.amountCents,
                refId: v.id,
                ownerId: partner.id,
                accountId: v.accountId,
                isPaid: paid,
              );
              // (etichetta, chiave fissa dell'id dell'accredito registrato)
              final extras = <(String, String)>[
                if (v.hasThirteenth && month.month == v.thirteenthMonth)
                  (L10n.current.incomesThirteenth, '13ª mensilità'),
                if (v.hasFourteenth && month.month == v.fourteenthMonth)
                  (L10n.current.incomesFourteenth, '14ª mensilità'),
              ];
              for (final (label, extra) in extras) {
                yield CalendarEvent(
                  date: creditDate,
                  type: CalendarEventType.extraSalary,
                  title: '$label · ${partner.displayName}',
                  amountCents: v.amountCents,
                  refId: v.id,
                  ownerId: partner.id,
                  accountId: v.accountId,
                  isPaid: _postedIds.contains(
                    Ids.incomeOccurrence(v.seriesId, payDate, extra: extra),
                  ),
                );
              }
            }
          }
          month = Dates.addMonths(month, 1, preferredDay: 1);
        }
      }
    }
  }

  Iterable<CalendarEvent> _recurringEvents(DateTime start, DateTime end) sync* {
    for (final rule in data.recurring) {
      if (rule.isPaused) continue;
      final source = data.visibleAccountById[rule.accountId];
      if (source != null && source.isArchived) continue;
      for (final date in rule.occurrencesBetween(start, end)) {
        yield CalendarEvent(
          date: date,
          type: rule.kind == RecurringKind.transfer
              ? CalendarEventType.transfer
              : CalendarEventType.recurring,
          title: rule.title,
          amountCents: rule.amountCents,
          refId: rule.id,
          ownerId: rule.ownerId,
          accountId: rule.accountId,
          toAccountId: rule.toAccountId,
          isShared: rule.isShared,
          isPaid: _postedIds.contains(Ids.recurringOccurrence(rule.id, date)),
          category: rule.macroarea,
        );
      }
    }
  }

  Iterable<CalendarEvent> _scheduledEvents(DateTime start, DateTime end) sync* {
    for (final s in data.scheduled) {
      if (!s.isPlanned || !Dates.isBetween(s.dueDate, start, end)) continue;
      yield CalendarEvent(
        date: s.dueDate,
        type: s.isUncertain
            ? CalendarEventType.uncertain
            : CalendarEventType.scheduled,
        title: s.title,
        amountCents: s.prudentialCents,
        minCents: s.isUncertain ? s.optimisticCents : null,
        maxCents: s.isUncertain ? s.prudentialCents : null,
        refId: s.id,
        ownerId: s.ownerId,
        accountId: s.accountId,
        isShared: s.isShared,
        category: s.macroarea,
        periodEnd: s.periodEnd,
      );
    }
  }

  Iterable<CalendarEvent> _goalEvents(DateTime start, DateTime end) sync* {
    for (final g in data.goals) {
      if (g.isCompleted || !Dates.isBetween(g.targetDate, start, end)) continue;
      yield CalendarEvent(
        date: g.targetDate,
        type: CalendarEventType.goalDeadline,
        title: g.name,
        amountCents: g.targetCents,
        refId: g.id,
        ownerId: g.ownerId,
        isShared: g.isCouple,
      );
    }
  }

  Iterable<CalendarEvent> _warrantyEvents(DateTime start, DateTime end) sync* {
    for (final r in data.receipts) {
      final expiry = r.warrantyExpiresOn;
      if (expiry == null || !Dates.isBetween(expiry, start, end)) continue;
      yield CalendarEvent(
        date: expiry,
        type: CalendarEventType.warranty,
        title: L10n.current.eventWarrantyTitle(r.displayTitle),
        amountCents: r.totalCents ?? 0,
        refId: r.id,
        ownerId: r.ownerId,
        category: r.macroarea,
      );
    }
  }

  // ----------------------------------------------------------- liquidità
  List<String> _liquidAccountIds(LiquidityScopeKind kind) {
    final accounts = switch (kind) {
      LiquidityScopeKind.me => data.accountsOf(data.me.id),
      LiquidityScopeKind.partner =>
        data.other == null ? <Account>[] : data.accountsOf(data.other!.id),
      LiquidityScopeKind.joint => data.jointAccounts,
    };
    return accounts.where((a) => a.type.isLiquid).map((a) => a.id).toList();
  }

  LiquidityScopeKind? _scopeOfAccount(String? accountId) {
    final account = data.visibleAccountById[accountId];
    if (account == null) return null;
    if (account.isJoint) return LiquidityScopeKind.joint;
    if (account.ownerId == data.me.id) return LiquidityScopeKind.me;
    return LiquidityScopeKind.partner;
  }

  /// Ambito di un conto solo se liquido (conto corrente, prepagata, contanti):
  /// i giroconti verso PAC, prestiti o conti deposito escono dalla liquidità
  /// e non devono annullarsi a zero nella proiezione.
  LiquidityScopeKind? _liquidScopeOfAccount(String? accountId) {
    final account = data.visibleAccountById[accountId];
    if (account == null || !account.type.isLiquid) return null;
    return _scopeOfAccount(accountId);
  }

  LiquidityScopeKind _scopeOfEvent(CalendarEvent e) {
    final byAccount = _scopeOfAccount(e.accountId);
    if (byAccount != null) return byAccount;
    if (e.ownerId == null || e.isShared) {
      if (data.jointAccounts.isNotEmpty) return LiquidityScopeKind.joint;
      if (e.ownerId != null) {
        return e.ownerId == data.me.id
            ? LiquidityScopeKind.me
            : LiquidityScopeKind.partner;
      }
      return LiquidityScopeKind.me;
    }
    return e.ownerId == data.me.id
        ? LiquidityScopeKind.me
        : LiquidityScopeKind.partner;
  }

  bool _leavesLiquidScope(CalendarEvent e, LiquidityScopeKind kind) {
    if (!e.isOutflow) return false;
    // Se il conto di origine è noto ma non liquido (es. conto deposito →
    // conto corrente), non è un'uscita di liquidità.
    if (e.accountId != null) {
      final src = data.visibleAccountById[e.accountId];
      if (src != null && !src.type.isLiquid) return false;
    }
    if (_scopeOfEvent(e) != kind) return false;
    // Un giroconto interno tra due conti liquidi dello stesso ambito
    // (es. conto corrente → carta prepagata) non riduce la liquidità totale.
    if (e.type == CalendarEventType.transfer &&
        _liquidScopeOfAccount(e.toAccountId) == kind) {
      return false;
    }
    return true;
  }

  bool _entersLiquidScope(CalendarEvent e, LiquidityScopeKind kind) {
    if (e.type.isIncome) {
      if (e.accountId != null) {
        final acc = data.visibleAccountById[e.accountId];
        if (acc != null && !acc.type.isLiquid) return false;
      }
      return _scopeOfEvent(e) == kind;
    }
    if (e.type == CalendarEventType.transfer) {
      final targetScope = _liquidScopeOfAccount(e.toAccountId);
      if (targetScope != kind) return false;
      // Esclude i giroconti liquidi interni allo stesso ambito.
      return _liquidScopeOfAccount(e.accountId) != kind;
    }
    return false;
  }

  /// Indicatori per me, il partner e i conti cointestati.
  List<LiquidityIndicator> liquidityIndicators({int horizonDays = 30}) {
    final end = Dates.addDays(_today, horizonDays);
    final events = eventsBetween(_today, end, includePaid: false);
    final kinds = [
      LiquidityScopeKind.me,
      if (data.other != null) LiquidityScopeKind.partner,
      if (data.jointAccounts.isNotEmpty) LiquidityScopeKind.joint,
    ];
    return [for (final kind in kinds) _indicator(kind, events, horizonDays)];
  }

  LiquidityIndicator _indicator(
    LiquidityScopeKind kind,
    List<CalendarEvent> events,
    int horizonDays,
  ) {
    final accountIds = _liquidAccountIds(kind);
    final balance = accountIds.fold<int>(0, (s, id) => s + data.balanceOf(id));
    final outflows = events
        .where((e) => _leavesLiquidScope(e, kind))
        .toList();
    final inflowEvents = events.where((e) => _entersLiquidScope(e, kind));
    final (label, partner) = switch (kind) {
      LiquidityScopeKind.me => (data.me.displayName, data.me),
      LiquidityScopeKind.partner => (
        data.other?.displayName ?? L10n.current.commonPartner,
        data.other,
      ),
      LiquidityScopeKind.joint => (L10n.current.eventJointAccount, null),
    };
    return LiquidityIndicator(
      kind: kind,
      label: label,
      partner: partner,
      balance: balance,
      upcoming: outflows.fold(0, (s, e) => s + e.amountCents),
      upcomingOptimistic: outflows.fold(0, (s, e) => s + e.optimisticCents),
      inflows: inflowEvents.fold(0, (s, e) => s + e.amountCents),
      items: outflows,
      accountIds: accountIds,
      partial:
          kind == LiquidityScopeKind.partner &&
          data.isPartialFor(data.other?.id),
      horizonDays: horizonDays,
    );
  }

  /// Proiezione giornaliera della liquidità (prudenziale e ottimistica).
  List<ProjectionPoint> projection(LiquidityScopeKind kind, {int days = 60}) {
    final accountIds = _liquidAccountIds(kind);
    var prudential = accountIds.fold<int>(0, (s, id) => s + data.balanceOf(id));
    var optimistic = prudential;
    final end = Dates.addDays(_today, days);
    final byDay = groupBy(
      eventsBetween(_today, end, includePaid: false),
      (CalendarEvent e) => Dates.dateOnly(e.date),
    );
    final points = <ProjectionPoint>[];
    for (var i = 0; i <= days; i++) {
      final day = Dates.addDays(_today, i);
      for (final e in byDay[day] ?? const <CalendarEvent>[]) {
        if (_entersLiquidScope(e, kind)) {
          prudential += e.amountCents;
          optimistic += e.amountCents;
        }
        if (_leavesLiquidScope(e, kind)) {
          prudential -= e.amountCents;
          optimistic -= e.optimisticCents;
        }
      }
      points.add(ProjectionPoint(day, prudential, optimistic));
    }
    return points;
  }

  /// Punto minimo della proiezione (utile per gli avvisi).
  static ProjectionPoint? lowestPoint(List<ProjectionPoint> points) =>
      points.isEmpty
      ? null
      : points.reduce((a, b) => a.prudential <= b.prudential ? a : b);

  /// Prossimo stipendio del partner indicato (non ancora accreditato).
  CalendarEvent? nextSalary(String partnerId) {
    final events = eventsBetween(
      _today,
      Dates.addMonths(_today, 2),
      includePaid: false,
    );
    return events.firstWhereOrNull(
      (e) => e.type == CalendarEventType.salary && e.ownerId == partnerId,
    );
  }
}
