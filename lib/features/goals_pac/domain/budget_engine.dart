import 'dart:math' as math;

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import 'goal_math.dart';

/// Voce di dettaglio del reverse budgeting (per spiegare i numeri in UI).
class BudgetLine {
  const BudgetLine(this.label, this.amountCents, {this.detail, this.refId});

  final String label;
  final int amountCents;
  final String? detail;
  final String? refId;
}

/// Risultato del reverse budgeting per un ambito (io / partner / coppia).
///
/// ```
///   Entrate mensili
/// − Spese fisse & ricorrenti (rate dei debiti incluse)
/// − Investimenti automatici già pianificati (PAC, conto deposito)
/// − Quota mensile accantonamento obiettivi
/// − Accantonamento spese programmate (stima prudenziale)
/// = Budget libero spendibile (Safe-to-Spend)
/// ```
class BudgetBreakdown {
  const BudgetBreakdown({
    required this.scope,
    required this.title,
    required this.income,
    required this.incomeLines,
    required this.fixedCosts,
    required this.fixedLines,
    required this.autoInvestments,
    required this.investmentLines,
    required this.goalsProvision,
    required this.goalLines,
    required this.scheduledProvision,
    required this.scheduledLines,
    required this.spentVariable,
    required this.daysLeft,
    required this.expectedVariable,
    required this.bufferRatio,
    required this.partial,
  });

  final BudgetScope scope;
  final String title;
  final int income;
  final List<BudgetLine> incomeLines;
  final int fixedCosts;
  final List<BudgetLine> fixedLines;
  final int autoInvestments;
  final List<BudgetLine> investmentLines;
  final int goalsProvision;
  final List<BudgetLine> goalLines;
  final int scheduledProvision;
  final List<BudgetLine> scheduledLines;

  /// Spese variabili già sostenute nel mese corrente.
  final int spentVariable;

  /// Giorni rimanenti nel mese, oggi incluso.
  final int daysLeft;

  /// Spesa variabile attesa (media ultimi 3 mesi o proiezione del mese).
  final int expectedVariable;
  final double bufferRatio;

  /// Vero se alcuni conti del partner non sono visibili (dati parziali).
  final bool partial;

  int get committed =>
      fixedCosts + autoInvestments + goalsProvision + scheduledProvision;

  /// Budget libero spendibile nel mese senza intaccare gli obiettivi.
  int get safeToSpendMonth => income - committed;

  /// Quanto resta da spendere nel mese.
  int get remainingMonth => safeToSpendMonth - spentVariable;

  /// Quanto si può spendere oggi (e ogni giorno da qui a fine mese).
  int get safeToSpendToday =>
      daysLeft <= 0 ? 0 : math.max(0, remainingMonth) ~/ daysLeft;

  /// Surplus investibile in sicurezza nel PAC ogni mese.
  int get pacCapacity =>
      (math.max(0, safeToSpendMonth - expectedVariable) * (1 - bufferRatio))
          .round();

  /// Cuscinetto trattenuto sulla capacità PAC (complemento esatto del surplus).
  int get bufferAmount =>
      math.max(0, safeToSpendMonth - expectedVariable) - pacCapacity;

  double get spentRatio => safeToSpendMonth <= 0
      ? 1
      : (spentVariable / safeToSpendMonth).clamp(0.0, 1.5);

  /// Tasso di risparmio previsto del mese (al netto di eventuale deficit).
  double get plannedSavingsRate => income <= 0
      ? 0
      : ((goalsProvision +
                    autoInvestments +
                    pacCapacity +
                    math.min(0, safeToSpendMonth)) /
                income)
            .clamp(0.0, 1.0);

  bool get isOverBudget => remainingMonth < 0;
}

/// Motore di reverse budgeting e capacità PAC.
class BudgetEngine {
  BudgetEngine(this.data);

  final FinanceData data;

  DateTime get _now => data.now;

  BudgetBreakdown compute(BudgetScope scope) {
    final month = Dates.startOfMonth(_now);

    // ---------------------------------------------------------- entrate
    final incomeLines = <BudgetLine>[];
    final partnersInScope = data.partnerForScope(scope) == null
        ? data.partners
        : [data.partnerForScope(scope)!];
    for (final p in partnersInScope) {
      for (final income in data.incomesForMonth(p.id, month)) {
        // Stipendio confermato: entra l'importo reale del mese.
        final confirmation = data.confirmationFor(income.seriesId, month);
        final amount = data.incomeAmountForMonth(income, month);
        if (amount == 0 && confirmation == null) continue;
        incomeLines.add(
          BudgetLine(
            scope == BudgetScope.couple
                ? '${income.label} · ${p.displayName}'
                : income.label,
            amount,
            detail: confirmation != null
                ? (confirmation.isReceived
                      ? L10n.current.salaryBudgetDetail(
                          Dates.day(confirmation.payDate),
                        )
                      : L10n.current.salaryBudgetMissing)
                : income.amortizeExtras && income.extraMonthsCount > 0
                ? (income.extraMonthsCount == 2
                      ? L10n.current.budgetIncludesBothExtras
                      : L10n.current.budgetIncludesExtra)
                : L10n.current.incomesPayDay(income.payDay),
            refId: income.id,
          ),
        );
      }
    }
    final income = data.monthlyIncomeForScope(scope, month);

    // ------------------------------------------- spese fisse e investimenti
    final fixedLines = <BudgetLine>[];
    final investmentLines = <BudgetLine>[];
    for (final rule in data.recurring) {
      if (!rule.isActiveOn(_now) && !_startsThisMonth(rule, month)) continue;
      final source = data.visibleAccountById[rule.accountId];
      if (source != null && source.isArchived) continue;
      final share = data.plannedShareForScope(
        amount: rule.monthlyEquivalentCents,
        ownerId: rule.ownerId,
        isShared: rule.isShared || rule.ownerId == null,
        scope: scope,
        splitMode: rule.splitMode,
        splitRatioABp: rule.splitRatioABp,
      );
      if (share == 0) continue;
      final line = BudgetLine(
        rule.title,
        share,
        detail: rule.frequency.label,
        refId: rule.id,
      );
      if (rule.kind == RecurringKind.expense) {
        if (rule.isFixed) fixedLines.add(line);
        continue;
      }
      final target = data.visibleAccountById[rule.toAccountId];
      if (target == null) continue;
      if (target.type.isLiability) {
        fixedLines.add(line);
      } else if (target.type.isInvestment ||
          target.type == AccountType.savings) {
        investmentLines.add(line);
      }
    }
    // Eventuali spese fisse manuali registrate una tantum nel mese (non legate
    // a una ricorrenza né a una spesa programmata) entrano nelle spese fisse,
    // così non spariscono dal Safe-to-Spend.
    for (final t in data.transactions) {
      if (t.kind != TxKind.expense ||
          !t.isFixed ||
          t.recurringId != null ||
          t.scheduledId != null) {
        continue;
      }
      if (!Dates.isSameMonth(t.occurredOn, month)) continue;
      final share = data.shareForScope(t, scope);
      if (share == 0) continue;
      fixedLines.add(
        BudgetLine(
          t.title,
          share,
          detail: L10n.current.budgetRecordedThisMonth,
          refId: t.id,
        ),
      );
    }

    // ---------------------------------------------------------- obiettivi
    final goalLines = <BudgetLine>[];
    for (final goal in data.goals) {
      final saved = data.savedFor(goal);
      final monthly = GoalMath.plannedMonthly(goal, saved, now: _now);
      if (monthly == 0) continue;
      final share = data.plannedShareForScope(
        amount: monthly,
        ownerId: goal.ownerId,
        isShared: goal.isCouple,
        scope: scope,
      );
      if (share == 0) continue;
      goalLines.add(
        BudgetLine(
          goal.name,
          share,
          detail: L10n.current.budgetGoalBy(Dates.monthShort(goal.targetDate)),
          refId: goal.id,
        ),
      );
    }

    // ------------------------------------------------- spese programmate
    final scheduledLines = <BudgetLine>[];
    final horizon = Dates.addMonths(month, 24);
    for (final s in data.scheduled) {
      if (!s.isPlanned || s.dueDate.isAfter(horizon)) continue;
      final monthsUntil = math.max(1, Dates.monthDiff(month, s.dueDate) + 1);
      final provision = (s.prudentialCents / monthsUntil).ceil();
      final share = data.plannedShareForScope(
        amount: provision,
        ownerId: s.ownerId,
        isShared: s.isShared || s.ownerId == null,
        scope: scope,
        splitMode: s.splitMode,
        splitRatioABp: s.splitRatioABp,
      );
      if (share == 0) continue;
      scheduledLines.add(
        BudgetLine(
          s.title,
          share,
          detail: monthsUntil == 1
              ? L10n.current.budgetDueThisMonth
              : L10n.current.budgetProvisionMonths(monthsUntil),
          refId: s.id,
        ),
      );
    }
    // Le spese programmate già convertite in questo mese restano a carico
    // dell'accantonamento (non vengono contate come spesa variabile).
    for (final t in data.transactions) {
      if (t.scheduledId == null || t.kind != TxKind.expense) continue;
      if (!Dates.isSameMonth(t.occurredOn, month)) continue;
      final share = data.shareForScope(t, scope);
      if (share == 0) continue;
      scheduledLines.add(
        BudgetLine(
          t.title,
          share,
          detail: L10n.current.budgetRecordedThisMonth,
          refId: t.id,
        ),
      );
    }

    // ------------------------------------------------- spesa variabile
    final spent = variableSpending(scope, month);
    final expected = expectedVariable(scope, spent);

    final partnerInScope = data.partnerForScope(scope);
    return BudgetBreakdown(
      scope: scope,
      title: data.scopeLabel(scope),
      income: income,
      incomeLines: incomeLines,
      fixedCosts: _sum(fixedLines),
      fixedLines: _sorted(fixedLines),
      autoInvestments: _sum(investmentLines),
      investmentLines: _sorted(investmentLines),
      goalsProvision: _sum(goalLines),
      goalLines: _sorted(goalLines),
      scheduledProvision: _sum(scheduledLines),
      scheduledLines: _sorted(scheduledLines),
      spentVariable: spent,
      daysLeft: Dates.daysLeftInMonth(_now),
      expectedVariable: expected,
      bufferRatio: data.couple.safetyBuffer,
      partial: data.isPartialFor(partnerInScope?.id) && scope != BudgetScope.me,
    );
  }

  bool _startsThisMonth(RecurringRule rule, DateTime month) =>
      !rule.isPaused && Dates.isSameMonth(rule.startDate, month);

  /// Spesa variabile (non fissa, non programmata) di un ambito in un mese.
  int variableSpending(BudgetScope scope, DateTime month) {
    var total = 0;
    for (final t in data.transactions) {
      if (t.kind != TxKind.expense || t.isFixed || t.scheduledId != null) {
        continue;
      }
      if (!Dates.isSameMonth(t.occurredOn, month)) continue;
      total += data.shareForScope(t, scope);
    }
    return total;
  }

  /// Media della spesa variabile degli ultimi 3 mesi completi (o proiezione).
  int expectedVariable(BudgetScope scope, int spentThisMonth) {
    final month = Dates.startOfMonth(_now);
    final history = <int>[];
    for (var i = 1; i <= 3; i++) {
      final m = Dates.addMonths(month, -i);
      final hasData = data.transactions.any(
        (t) =>
            Dates.isSameMonth(t.occurredOn, m) &&
            (t.kind == TxKind.expense || t.kind == TxKind.income) &&
            data.shareForScope(t, scope) > 0,
      );
      if (hasData) history.add(variableSpending(scope, m));
    }
    final dayOfMonth = _now.day;
    final daysInMonth = Dates.daysInMonth(_now.year, _now.month);
    final projection = dayOfMonth >= 7
        ? (spentThisMonth / dayOfMonth * daysInMonth).round()
        : spentThisMonth;
    if (history.isEmpty) return math.max(spentThisMonth, projection);
    final average = (history.reduce((a, b) => a + b) / history.length).round();
    return math.max(average, spentThisMonth);
  }

  static int _sum(List<BudgetLine> lines) =>
      lines.fold(0, (s, l) => s + l.amountCents);

  static List<BudgetLine> _sorted(List<BudgetLine> lines) =>
      [...lines]..sort((a, b) => b.amountCents.compareTo(a.amountCents));
}
