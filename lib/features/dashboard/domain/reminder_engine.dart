import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/planned_notification.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../analytics/domain/analytics_engine.dart';
import '../../calendar_forecast/domain/forecast_engine.dart';
import '../../couple_sync/domain/ledger_engine.dart';
import '../../goals_pac/domain/goal_math.dart';
import '../../salary/domain/salary_engine.dart';

enum ReminderKind {
  convertEstimate,
  scheduledDue,
  recurringDue,
  warranty,
  settlement,
  goalBehind,
  lowLiquidity,
  salary,
  budgetAlert,
}

enum ReminderSeverity { info, warning, critical }

/// Promemoria intelligente mostrato in Home (e programmato come notifica).
class SmartReminder {
  const SmartReminder({
    required this.id,
    required this.kind,
    required this.title,
    required this.message,
    required this.date,
    required this.severity,
    this.refId,
    this.route,
  });

  final String id;
  final ReminderKind kind;
  final String title;
  final String message;
  final DateTime date;
  final ReminderSeverity severity;
  final String? refId;

  /// Percorso go_router da aprire al tocco.
  final String? route;
}

/// Genera i promemoria intelligenti a partire dai dati della coppia, nella
/// lingua attiva ([L10n.current]).
class ReminderEngine {
  ReminderEngine(
    this.data, {
    required this.forecast,
    required this.ledger,
    this.hideAmounts = false,
  });

  final FinanceData data;
  final ForecastEngine forecast;
  final LedgerSummary ledger;

  /// "Privacy Occhio": niente importi nei testi (card in Home e notifiche,
  /// che compaiono anche sulla schermata di blocco).
  final bool hideAmounts;

  DateTime get _today => data.today;

  String _money(int cents) => hideAmounts ? Money.masked : Money.format(cents);

  String _rounded(int cents) =>
      hideAmounts ? Money.masked : Money.formatRounded(cents);

  List<SmartReminder> current({int liquidityHorizon = 30}) {
    final l10n = L10n.current;
    final list = <SmartReminder>[];

    // Spese "Da Definire" in avvicinamento: invito a convertire la stima.
    for (final s in data.scheduled) {
      if (!s.isPlanned) continue;
      final days = Dates.daysBetween(_today, s.dueDate);
      if (s.isUncertain && !_today.isBefore(s.reminderDate)) {
        list.add(
          SmartReminder(
            id: 'estimate-${s.id}',
            kind: ReminderKind.convertEstimate,
            title: days < 0
                ? l10n.reminderEstimateOverdue(s.title)
                : '${s.title} ${Dates.countdown(s.dueDate, now: _today)}',
            message: l10n.reminderEstimateMessage(
              _rounded(s.minAmountCents ?? s.amountCents),
              _rounded(s.maxAmountCents ?? s.amountCents),
            ),
            date: s.dueDate,
            severity: days <= 3
                ? ReminderSeverity.critical
                : ReminderSeverity.warning,
            refId: s.id,
            route: '/calendar/scheduled/${s.id}',
          ),
        );
      } else if (!s.isUncertain &&
          days >= 0 &&
          days <= s.reminderDaysBefore.clamp(0, 14)) {
        list.add(
          SmartReminder(
            id: 'scheduled-${s.id}',
            kind: ReminderKind.scheduledDue,
            title: '${s.title} ${Dates.countdown(s.dueDate, now: _today)}',
            message: l10n.reminderScheduledMessage(
              _money(s.amountCents),
              data.accountLabel(s.accountId),
            ),
            date: s.dueDate,
            severity: days <= 1
                ? ReminderSeverity.warning
                : ReminderSeverity.info,
            refId: s.id,
            route: '/calendar/scheduled/${s.id}',
          ),
        );
      } else if (!s.isUncertain && days < 0) {
        list.add(
          SmartReminder(
            id: 'overdue-${s.id}',
            kind: ReminderKind.scheduledDue,
            title: l10n.reminderOverdueTitle(s.title),
            message: l10n.reminderOverdueMessage,
            date: s.dueDate,
            severity: ReminderSeverity.warning,
            refId: s.id,
            route: '/calendar/scheduled/${s.id}',
          ),
        );
      }
    }

    // Addebiti ricorrenti nei prossimi giorni (solo propri o di coppia, non
    // già registrati e non su conti archiviati).
    final postedIds = {for (final t in data.allTransactions) t.id};
    for (final rule in data.recurring) {
      if (rule.isPaused || rule.reminderDaysBefore <= 0) continue;
      if (rule.ownerId != null &&
          rule.ownerId != data.me.id &&
          !rule.isShared) {
        continue;
      }
      final source = data.visibleAccountById[rule.accountId];
      if (source != null && source.isArchived) continue;
      final next = rule.nextOccurrence(_today);
      if (next == null) continue;
      if (postedIds.contains(Ids.recurringOccurrence(rule.id, next))) continue;
      final days = Dates.daysBetween(_today, next);
      if (days < 0 || days > rule.reminderDaysBefore) continue;
      list.add(
        SmartReminder(
          id: 'recurring-${rule.id}-${Dates.iso(next)}',
          kind: ReminderKind.recurringDue,
          title: '${rule.title} ${Dates.countdown(next, now: _today)}',
          message: l10n.reminderRecurringMessage(
            _money(rule.amountCents),
            data.accountLabel(rule.accountId),
          ),
          date: next,
          severity: ReminderSeverity.info,
          refId: rule.id,
          route: '/settings/recurring',
        ),
      );
    }

    // Garanzie in scadenza.
    for (final r in data.receipts) {
      if (r.warrantyStatus(now: _today) != WarrantyStatus.expiring) continue;
      list.add(
        SmartReminder(
          id: 'warranty-${r.id}',
          kind: ReminderKind.warranty,
          title: l10n.reminderWarrantyTitle(
            r.displayTitle,
            Dates.countdown(r.warrantyExpiresOn!, now: _today),
          ),
          message: l10n.reminderWarrantyMessage(
            Dates.dayYear(r.warrantyExpiresOn!),
          ),
          date: r.warrantyExpiresOn!,
          severity: ReminderSeverity.warning,
          refId: r.id,
          route: '/receipts/${r.id}',
        ),
      );
    }

    // Conti da saldare tra i partner.
    if (!ledger.isSettled && ledger.amount >= 2000) {
      list.add(
        SmartReminder(
          id: 'settlement',
          kind: ReminderKind.settlement,
          title: l10n.reminderSettlementTitle(
            ledger.debtor?.displayName ?? l10n.commonPartner,
            _money(ledger.amount),
            ledger.creditor?.displayName ?? l10n.commonPartner,
          ),
          message: l10n.reminderSettlementMessage,
          date: _today,
          severity: ledger.amount >= 20000
              ? ReminderSeverity.warning
              : ReminderSeverity.info,
          route: '/couple',
        ),
      );
    }

    // Obiettivi propri o di coppia in ritardo.
    for (final g in data.goals) {
      if (g.ownerId != null && g.ownerId != data.me.id) continue;
      final saved = data.savedFor(g);
      final health = GoalMath.health(g, saved, now: _today);
      if (health != GoalHealth.behind && health != GoalHealth.overdue) continue;
      list.add(
        SmartReminder(
          id: 'goal-${g.id}',
          kind: ReminderKind.goalBehind,
          title: l10n.reminderGoalBehindTitle(g.name),
          message: l10n.reminderGoalBehindMessage(
            _rounded(GoalMath.requiredMonthly(g, saved, now: _today)),
            Dates.monthShort(g.targetDate),
          ),
          date: g.targetDate,
          severity: health == GoalHealth.overdue
              ? ReminderSeverity.critical
              : ReminderSeverity.warning,
          refId: g.id,
          route: '/goals/${g.id}',
        ),
      );
    }

    // Soglie mensili per macroarea (di coppia o personali dell'utente) vicine
    // al limite (≥85%) o superate.
    final analytics = AnalyticsEngine(data);
    final month = Dates.startOfMonth(_today);
    for (final scope in const [BudgetScope.couple, BudgetScope.me]) {
      for (final status in analytics.categoryBudgets(month, scope)) {
        if (!status.isExceeded && !status.isWarning) continue;
        list.add(
          SmartReminder(
            id: 'budget-${status.budget.id}-${Dates.iso(month)}',
            kind: ReminderKind.budgetAlert,
            title: status.isExceeded
                ? l10n.reminderBudgetExceededTitle(status.macroarea.shortLabel)
                : l10n.reminderBudgetNearTitle(status.macroarea.shortLabel),
            message: l10n.reminderBudgetMessage(
              _rounded(status.spentCents),
              _rounded(status.limitCents),
            ),
            date: _today,
            severity: status.isExceeded
                ? ReminderSeverity.critical
                : ReminderSeverity.warning,
            refId: status.budget.id,
            route: '/analytics',
          ),
        );
      }
    }

    // Liquidità insufficiente per le spese programmate (non allerta sul
    // partner se i suoi conti sono parzialmente privati).
    for (final indicator in forecast.liquidityIndicators(
      horizonDays: liquidityHorizon,
    )) {
      if (indicator.level != LiquidityLevel.danger ||
          !indicator.hasAccounts ||
          indicator.partial) {
        continue;
      }
      list.add(
        SmartReminder(
          id: 'liquidity-${indicator.kind.name}',
          kind: ReminderKind.lowLiquidity,
          title: l10n.reminderLiquidityTitle(indicator.label),
          message: l10n.reminderLiquidityMessage(
            _rounded(indicator.upcoming),
            _rounded(indicator.balance),
          ),
          date: _today,
          severity: ReminderSeverity.critical,
          route: '/calendar',
        ),
      );
    }

    // Stipendio in arrivo (dal giorno dell'accredito c'è la card di conferma).
    for (final p in data.partners) {
      if (p.id != data.me.id) continue;
      final next = forecast.nextSalary(p.id);
      if (next == null) continue;
      final days = Dates.daysBetween(_today, next.date);
      if (days < 1 || days > 3) continue;
      list.add(
        SmartReminder(
          id: 'salary-${p.id}-${Dates.iso(next.date)}',
          kind: ReminderKind.salary,
          title: l10n.reminderSalaryTitle(
            p.displayName,
            Dates.countdown(next.date, now: _today),
          ),
          message: l10n.reminderSalaryMessage(
            _money(next.amountCents),
            data.accountLabel(next.accountId),
          ),
          date: next.date,
          severity: ReminderSeverity.info,
          route: '/calendar',
        ),
      );
    }

    list.sort((a, b) {
      final bySeverity = b.severity.index.compareTo(a.severity.index);
      return bySeverity != 0 ? bySeverity : a.date.compareTo(b.date);
    });
    return list;
  }

  /// Notifiche future da programmare sul dispositivo (prossimi 120 giorni).
  List<PlannedNotification> upcomingNotifications() {
    final l10n = L10n.current;
    final list = <PlannedNotification>[];
    final limit = Dates.addDays(_today, 120);

    for (final s in data.scheduled) {
      if (!s.isPlanned || s.dueDate.isBefore(_today)) continue;
      if (s.ownerId != null && s.ownerId != data.me.id && !s.isShared) {
        continue;
      }
      final clamped = s.reminderDate.isBefore(_today);
      final when = clamped ? _today : s.reminderDate;
      if (when.isAfter(limit)) continue;
      list.add(
        PlannedNotification(
          key: 'scheduled-${s.id}',
          date: when,
          title: s.isUncertain
              ? l10n.notifEstimateTitle(s.title)
              : l10n.notifScheduledTitle(s.title),
          body: s.isUncertain
              ? l10n.notifEstimateBody(
                  _rounded(s.optimisticCents),
                  _rounded(s.prudentialCents),
                )
              : l10n.notifScheduledBody(
                  _money(s.amountCents),
                  Dates.day(s.dueDate),
                ),
          // Se il promemoria è già passato e siamo oltre le 9:00, non ripete
          // la notifica a ogni riapertura dell'app.
          allowLate: !clamped,
        ),
      );
    }

    for (final r in data.receipts) {
      final expiry = r.warrantyExpiresOn;
      if (expiry == null) continue;
      final when = Dates.addDays(expiry, -30);
      if (when.isBefore(_today) || when.isAfter(limit)) continue;
      list.add(
        PlannedNotification(
          key: 'warranty-${r.id}',
          date: when,
          title: l10n.notifWarrantyTitle,
          body: l10n.notifWarrantyBody(r.displayTitle, Dates.dayYear(expiry)),
        ),
      );
    }

    final postedIds = {for (final t in data.allTransactions) t.id};
    for (final rule in data.recurring) {
      if (rule.isPaused || rule.reminderDaysBefore <= 0) continue;
      if (rule.ownerId != null &&
          rule.ownerId != data.me.id &&
          !rule.isShared) {
        continue;
      }
      final source = data.visibleAccountById[rule.accountId];
      if (source != null && source.isArchived) continue;
      for (final date in rule.occurrencesBetween(
        _today,
        Dates.addDays(_today, 45),
      )) {
        if (postedIds.contains(Ids.recurringOccurrence(rule.id, date))) {
          continue;
        }
        final when = Dates.addDays(date, -rule.reminderDaysBefore);
        if (when.isBefore(_today)) continue;
        list.add(
          PlannedNotification(
            key: 'recurring-${rule.id}-${Dates.iso(date)}',
            date: when,
            title: l10n.notifRecurringTitle(rule.title, Dates.day(date)),
            body: l10n.notifRecurringBody(
              _money(rule.amountCents),
              data.accountLabel(rule.accountId),
            ),
          ),
        );
      }
    }

    for (final g in data.goals) {
      if (g.isCompleted) continue;
      if (g.ownerId != null && g.ownerId != data.me.id) continue;
      final when = Dates.addDays(g.targetDate, -30);
      if (when.isBefore(_today) || when.isAfter(limit)) continue;
      list.add(
        PlannedNotification(
          key: 'goal-${g.id}',
          date: when,
          title: l10n.notifGoalTitle(g.name),
          body: l10n.notifGoalBody(
            _rounded(GoalMath.remaining(g, data.savedFor(g))),
          ),
        ),
      );
    }

    // Giorno di stipendio: conferma dell'importo netto accreditato, poi un
    // promemoria al giorno finché non viene confermato (al massimo 2).
    final salaries = SalaryEngine(data);
    String salaryTitle(SalaryOccurrence o) => o.partner.id == data.me.id
        ? l10n.salaryDayTitle
        : l10n.salaryDayTitleOf(o.partner.displayName);
    for (final o in salaries.upcoming()) {
      if (o.creditDate.isAfter(limit)) continue;
      list.add(
        PlannedNotification(
          key: 'salary-${o.key}',
          date: o.creditDate,
          title: salaryTitle(o),
          body: l10n.notifSalaryBody(_money(o.expectedCents)),
          allowLate: false,
        ),
      );
    }
    for (final o in salaries.pending(includeSnoozed: true)) {
      for (var i = 1; i <= 2; i++) {
        final when = Dates.addDays(_today, i);
        if (when.isAfter(Dates.addDays(o.payDate, SalaryEngine.windowDays))) {
          break;
        }
        list.add(
          PlannedNotification(
            key: 'salary-reminder-${o.key}-$i',
            date: when,
            title: l10n.notifSalaryReminderTitle,
            body: l10n.notifSalaryReminderBody(
              o.income.label,
              Dates.monthName(o.month),
            ),
            allowLate: false,
          ),
        );
      }
    }

    list.sort((a, b) => a.date.compareTo(b.date));
    // iOS consente al massimo 64 notifiche programmate.
    return list.take(60).toList();
  }
}
