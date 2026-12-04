import 'package:collection/collection.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/utils/dates.dart';

class MacroareaTotal {
  const MacroareaTotal(
    this.macroarea,
    this.amountCents,
    this.shareOfExpenses,
    this.shareOfIncome,
    this.count,
  );

  final Macroarea macroarea;
  final int amountCents;
  final double shareOfExpenses;
  final double shareOfIncome;
  final int count;
}

class MerchantTotal {
  const MerchantTotal(this.name, this.amountCents, this.count);

  final String name;
  final int amountCents;
  final int count;
}

/// Report di un mese per un ambito.
class MonthlyReport {
  const MonthlyReport({
    required this.month,
    required this.scope,
    required this.income,
    required this.expenses,
    required this.fixedExpenses,
    required this.variableExpenses,
    required this.sharedExpenses,
    required this.invested,
    required this.byMacroarea,
    required this.topMerchants,
    required this.transactionsCount,
  });

  final DateTime month;
  final BudgetScope scope;
  final int income;
  final int expenses;
  final int fixedExpenses;
  final int variableExpenses;
  final int sharedExpenses;

  /// Versamenti su obiettivi + trasferimenti verso PAC / conti deposito.
  final int invested;
  final List<MacroareaTotal> byMacroarea;
  final List<MerchantTotal> topMerchants;
  final int transactionsCount;

  int get net => income - expenses;

  /// Tasso di risparmio: (entrate − uscite) / entrate.
  double get savingsRate => income <= 0 ? 0 : (net / income).clamp(-1.0, 1.0);

  double get fixedRatio => expenses <= 0 ? 0 : fixedExpenses / expenses;

  int amountFor(Macroarea m) =>
      byMacroarea.firstWhereOrNull((t) => t.macroarea == m)?.amountCents ?? 0;
}

class MonthTrend {
  const MonthTrend(
    this.month,
    this.income,
    this.expenses,
    this.fixed,
    this.variable,
  );

  final DateTime month;
  final int income;
  final int expenses;
  final int fixed;
  final int variable;

  int get net => income - expenses;
}

/// Variazione mese su mese per macroarea.
class MacroareaDelta {
  const MacroareaDelta(this.macroarea, this.current, this.previous);

  final Macroarea macroarea;
  final int current;
  final int previous;

  int get delta => current - previous;

  double? get percent => previous == 0 ? null : delta / previous;
}

/// Stato di una soglia mensile di spesa per macroarea.
class CategoryBudgetStatus {
  const CategoryBudgetStatus({
    required this.budget,
    required this.macroarea,
    required this.spentCents,
  });

  final CategoryBudget budget;
  final Macroarea macroarea;
  final int spentCents;

  int get limitCents => budget.monthlyLimitCents;
  int get remainingCents => limitCents - spentCents;
  double get ratio =>
      limitCents <= 0 ? 1.0 : (spentCents / limitCents).clamp(0.0, 2.0);
  bool get isExceeded => spentCents > limitCents;
  bool get isWarning => !isExceeded && ratio >= 0.85;
}

/// Confronto sintetico tra il mese selezionato e il mese precedente (per i KPI).
class MonthlyComparison {
  const MonthlyComparison({
    required this.current,
    required this.previous,
  });

  final MonthlyReport current;
  final MonthlyReport previous;

  double? get incomeDeltaRatio => previous.income == 0
      ? null
      : (current.income - previous.income) / previous.income;

  double? get expensesDeltaRatio => previous.expenses == 0
      ? null
      : (current.expenses - previous.expenses) / previous.expenses;

  double? get netDeltaRatio => previous.net == 0
      ? null
      : (current.net - previous.net) / previous.net.abs();

  /// Differenza in punti percentuali del tasso di risparmio (es. +0,042 = +4,2 pp).
  double? get savingsRateDeltaPp =>
      (current.income == 0 || previous.income == 0)
      ? null
      : current.savingsRate - previous.savingsRate;
}

enum InsightKind {
  budgetExceeded,
  budgetNear,
  categorySpike,
  categorySaved,
  savingsRateUp,
  savingsRateDown,
}

/// Osservazione automatica sul mese (anomalie rispetto alla media a 3 mesi,
/// soglie di categoria, variazione del tasso di risparmio).
class SmartInsight {
  const SmartInsight({
    required this.kind,
    required this.positive,
    this.macroarea,
    this.amountCents = 0,
    this.baselineCents = 0,
    this.ratio = 0,
  });

  final InsightKind kind;
  final bool positive;
  final Macroarea? macroarea;
  final int amountCents;
  final int baselineCents;
  final double ratio;
}

/// Riepilogo delle spese ricorrenti, abbonamenti e investimenti automatici.
class RecurringSummary {
  const RecurringSummary({
    required this.fixedMonthlyCents,
    required this.subscriptionsMonthlyCents,
    required this.autoInvestMonthlyCents,
    required this.activeCount,
    required this.pausedCount,
    required this.monthlyIncomeCents,
  });

  final int fixedMonthlyCents;
  final int subscriptionsMonthlyCents;
  final int autoInvestMonthlyCents;
  final int activeCount;
  final int pausedCount;
  final int monthlyIncomeCents;

  int get totalExpensesMonthlyCents =>
      fixedMonthlyCents + subscriptionsMonthlyCents;
  int get totalMonthlyCents =>
      totalExpensesMonthlyCents + autoInvestMonthlyCents;
  int get totalAnnualCents => totalMonthlyCents * 12;
  double get burdenRatio => monthlyIncomeCents <= 0
      ? 0
      : (totalExpensesMonthlyCents / monthlyIncomeCents).clamp(0.0, 2.0);
}

/// Motore di analisi: spese per macroarea, confronto mensile, rapporto
/// fisse/variabili, soglie di categoria, insight e tasso di risparmio.
class AnalyticsEngine {
  AnalyticsEngine(this.data);

  final FinanceData data;

  static int _monthKey(DateTime d) => d.year * 12 + d.month;

  late final Map<int, List<FinTransaction>> _byMonth = groupBy(
    data.transactions,
    (FinTransaction t) => _monthKey(t.occurredOn),
  );

  List<FinTransaction> _inMonth(DateTime month) =>
      _byMonth[_monthKey(month)] ?? const [];

  MonthlyReport monthly(DateTime month, BudgetScope scope) {
    var income = 0;
    var expenses = 0;
    var fixed = 0;
    var shared = 0;
    var invested = 0;
    var count = 0;
    final byMacro = <Macroarea, int>{};
    final byMacroCount = <Macroarea, int>{};
    final merchants = <String, (int, int)>{};
    final displayNames = <String, String>{};

    for (final t in _inMonth(month)) {
      switch (t.kind) {
        case TxKind.income:
          final partner = data.partnerForScope(scope);
          final account = data.visibleAccountById[t.accountId];
          if (partner == null) {
            income += t.amountCents;
          } else if (account != null && account.isJoint) {
            final split = data.splitFor(t.amountCents, data.couple.splitMode);
            income += split.forRole(partner.role);
          } else if (data.ownerOf(t) == partner.id) {
            income += t.amountCents;
          }
        case TxKind.expense:
          final share = data.shareForScope(t, scope);
          if (share == 0) continue;
          count++;
          expenses += share;
          if (t.isFixed) fixed += share;
          if (t.isShared) shared += share;
          final macro = t.macroarea ?? Macroarea.shopping;
          byMacro[macro] = (byMacro[macro] ?? 0) + share;
          byMacroCount[macro] = (byMacroCount[macro] ?? 0) + 1;
          final name = (t.merchant ?? '').trim();
          if (name.isNotEmpty) {
            final key = name.toLowerCase();
            displayNames[key] ??= name;
            final current = merchants[key] ?? (0, 0);
            merchants[key] = (current.$1 + share, current.$2 + 1);
          }
        case TxKind.goalDeposit:
          invested += _investedShareForScope(t, scope);
        case TxKind.goalWithdrawal:
          invested -= _investedShareForScope(t, scope);
        case TxKind.transfer:
          final source = data.visibleAccountById[t.accountId];
          final target = data.visibleAccountById[t.toAccountId];
          final sourceIsSaving =
              source != null &&
              (source.type.isInvestment || source.type == AccountType.savings);
          final targetIsSaving =
              target != null &&
              (target.type.isInvestment || target.type == AccountType.savings);
          if (targetIsSaving && !sourceIsSaving) {
            invested += _investedShareForScope(t, scope);
          } else if (sourceIsSaving && !targetIsSaving) {
            invested -= _investedShareForScope(t, scope);
          }
        case TxKind.settlement:
        case TxKind.adjustment:
          break;
      }
    }

    final macroTotals = byMacro.entries
        .map(
          (e) => MacroareaTotal(
            e.key,
            e.value,
            expenses == 0 ? 0 : e.value / expenses,
            income == 0 ? 0 : e.value / income,
            byMacroCount[e.key] ?? 0,
          ),
        )
        .sorted((x, y) => y.amountCents.compareTo(x.amountCents));

    final topMerchants = merchants.entries
        .map(
          (e) => MerchantTotal(
            displayNames[e.key] ?? e.key,
            e.value.$1,
            e.value.$2,
          ),
        )
        .sorted((x, y) => y.amountCents.compareTo(x.amountCents))
        .take(5)
        .toList();

    return MonthlyReport(
      month: Dates.startOfMonth(month),
      scope: scope,
      income: income,
      expenses: expenses,
      fixedExpenses: fixed,
      variableExpenses: expenses - fixed,
      sharedExpenses: shared,
      invested: invested,
      byMacroarea: macroTotals,
      topMerchants: topMerchants,
      transactionsCount: count,
    );
  }

  /// Quota di un versamento/trasferimento verso risparmio o PAC attribuibile
  /// a [scope]: i movimenti cointestati o su obiettivi di coppia vengono
  /// ripartiti secondo la regola di coppia, evitando il doppio conteggio.
  int _investedShareForScope(FinTransaction t, BudgetScope scope) {
    final partner = data.partnerForScope(scope);
    if (partner == null) return t.amountCents;
    if (t.goalId != null) {
      final goal = data.goalById(t.goalId);
      if (goal != null) {
        return data.plannedShareForScope(
          amount: t.amountCents,
          ownerId: goal.ownerId,
          isShared: goal.isCouple,
          scope: scope,
        );
      }
    }
    final account = data.visibleAccountById[t.accountId];
    if (account != null && account.isJoint) {
      final split = data.splitFor(t.amountCents, data.couple.splitMode);
      return split.forRole(partner.role);
    }
    return data.ownerOf(t) == partner.id ? t.amountCents : 0;
  }

  /// Stato delle soglie mensili per macroarea nel mese [month].
  List<CategoryBudgetStatus> categoryBudgets(
    DateTime month,
    BudgetScope scope,
  ) {
    final budgets = data.categoryBudgetsForScope(scope);
    if (budgets.isEmpty) return const [];
    final report = monthly(month, scope);
    final result = <CategoryBudgetStatus>[];
    for (final b in budgets) {
      final m = b.macroarea;
      if (m == null) continue;
      result.add(
        CategoryBudgetStatus(
          budget: b,
          macroarea: m,
          spentCents: report.amountFor(m),
        ),
      );
    }
    result.sort((a, b) => b.ratio.compareTo(a.ratio));
    return result;
  }

  /// Confronto tra il mese [month] e il mese precedente.
  MonthlyComparison comparison(DateTime month, BudgetScope scope) {
    final current = monthly(month, scope);
    final prevMonth = Dates.addMonths(
      Dates.startOfMonth(month),
      -1,
      preferredDay: 1,
    );
    return MonthlyComparison(
      current: current,
      previous: monthly(prevMonth, scope),
    );
  }

  /// Insight automatici: sforamenti soglie, anomalie rispetto alla media degli
  /// ultimi 3 mesi e variazione del tasso di risparmio.
  List<SmartInsight> insights(DateTime month, BudgetScope scope) {
    final list = <SmartInsight>[];
    final current = monthly(month, scope);

    // 1. Soglie di categoria superate o vicine al limite.
    for (final s in categoryBudgets(month, scope)) {
      if (s.isExceeded) {
        list.add(
          SmartInsight(
            kind: InsightKind.budgetExceeded,
            positive: false,
            macroarea: s.macroarea,
            amountCents: s.spentCents,
            baselineCents: s.limitCents,
            ratio: s.ratio,
          ),
        );
      } else if (s.isWarning) {
        list.add(
          SmartInsight(
            kind: InsightKind.budgetNear,
            positive: false,
            macroarea: s.macroarea,
            amountCents: s.spentCents,
            baselineCents: s.limitCents,
            ratio: s.ratio,
          ),
        );
      }
    }

    // 2. Anomalie di categoria rispetto alla media degli ultimi 3 mesi completi.
    final start = Dates.startOfMonth(month);
    final pastReports = <MonthlyReport>[];
    for (var i = 1; i <= 3; i++) {
      final r = monthly(Dates.addMonths(start, -i, preferredDay: 1), scope);
      if (r.expenses > 0) pastReports.add(r);
    }
    if (pastReports.isNotEmpty) {
      SmartInsight? biggestSpike;
      SmartInsight? biggestSaving;
      for (final m in Macroarea.values) {
        final avg =
            (pastReports.fold<int>(0, (s, r) => s + r.amountFor(m)) /
                    pastReports.length)
                .round();
        final cur = current.amountFor(m);
        if (avg < 3000) continue; // ignora micro-voci sotto € 30
        final deltaRatio = (cur - avg) / avg;
        if (deltaRatio >= 0.25 && (cur - avg) >= 2500) {
          if (biggestSpike == null || deltaRatio > biggestSpike.ratio) {
            biggestSpike = SmartInsight(
              kind: InsightKind.categorySpike,
              positive: false,
              macroarea: m,
              amountCents: cur,
              baselineCents: avg,
              ratio: deltaRatio,
            );
          }
        } else if (deltaRatio <= -0.20 &&
            (avg - cur) >= 2500 &&
            !Dates.isSameMonth(month, data.today)) {
          // Segnala il risparmio su mesi conclusi (a metà mese sarebbe fuorviante).
          if (biggestSaving == null || deltaRatio.abs() > biggestSaving.ratio) {
            biggestSaving = SmartInsight(
              kind: InsightKind.categorySaved,
              positive: true,
              macroarea: m,
              amountCents: cur,
              baselineCents: avg,
              ratio: deltaRatio.abs(),
            );
          }
        }
      }
      if (biggestSpike != null) list.add(biggestSpike);
      if (biggestSaving != null) list.add(biggestSaving);
    }

    // 3. Variazione significativa del tasso di risparmio (almeno 5 pp).
    final comp = comparison(month, scope);
    final pp = comp.savingsRateDeltaPp;
    if (pp != null && pp.abs() >= 0.05) {
      list.add(
        SmartInsight(
          kind: pp > 0
              ? InsightKind.savingsRateUp
              : InsightKind.savingsRateDown,
          positive: pp > 0,
          ratio: pp.abs(),
        ),
      );
    }

    return list.take(4).toList();
  }

  /// Riepilogo degli impegni ricorrenti e abbonamenti mensili/annuali.
  RecurringSummary recurringSummary(BudgetScope scope) {
    final now = data.now;
    final month = Dates.startOfMonth(now);
    var fixed = 0;
    var subscriptions = 0;
    var autoInvest = 0;
    var active = 0;
    var paused = 0;

    for (final rule in data.recurring) {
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
      if (rule.isPaused) {
        paused++;
        continue;
      }
      if (!rule.isActiveOn(now) && !Dates.isSameMonth(rule.startDate, month)) {
        continue;
      }
      active++;
      if (rule.kind == RecurringKind.transfer) {
        final target = data.visibleAccountById[rule.toAccountId];
        if (target == null) continue;
        if (target.type.isLiability) {
          fixed += share;
        } else if (target.type.isInvestment ||
            target.type == AccountType.savings) {
          autoInvest += share;
        }
      } else if (rule.macroarea == Macroarea.abbonamenti) {
        subscriptions += share;
      } else {
        fixed += share;
      }
    }

    return RecurringSummary(
      fixedMonthlyCents: fixed,
      subscriptionsMonthlyCents: subscriptions,
      autoInvestMonthlyCents: autoInvest,
      activeCount: active,
      pausedCount: paused,
      monthlyIncomeCents: data.monthlyIncomeForScope(scope, month),
    );
  }

  /// Andamento degli ultimi [months] mesi (incluso quello di riferimento).
  List<MonthTrend> trend(
    DateTime reference,
    BudgetScope scope, {
    int months = 6,
  }) {
    final start = Dates.startOfMonth(reference);
    return [
      for (var i = months - 1; i >= 0; i--)
        () {
          final m = Dates.addMonths(start, -i, preferredDay: 1);
          final r = monthly(m, scope);
          return MonthTrend(
            m,
            r.income,
            r.expenses,
            r.fixedExpenses,
            r.variableExpenses,
          );
        }(),
    ];
  }

  /// Confronto mese su mese per macroarea.
  List<MacroareaDelta> monthOverMonth(DateTime month, BudgetScope scope) {
    final current = monthly(month, scope);
    final previous = monthly(
      Dates.addMonths(Dates.startOfMonth(month), -1, preferredDay: 1),
      scope,
    );
    return Macroarea.values
        .map(
          (m) => MacroareaDelta(m, current.amountFor(m), previous.amountFor(m)),
        )
        .where((d) => d.current != 0 || d.previous != 0)
        .sorted((x, y) => y.current.compareTo(x.current))
        .toList();
  }
}

/// Punto della serie storica del patrimonio netto.
class NetWorthPoint {
  const NetWorthPoint({
    required this.date,
    required this.liquidity,
    required this.goals,
    required this.investments,
    required this.debts,
  });

  final DateTime date;
  final int liquidity;
  final int goals;
  final int investments;

  /// Debiti residui (valore positivo).
  final int debts;

  int get netWorth => liquidity + goals + investments - debts;
}

/// Patrimonio netto = liquidità conti + salvadanai + PAC/investimenti − debiti.
class NetWorthEngine {
  NetWorthEngine(this.data);

  final FinanceData data;

  List<Account> _accounts(BudgetScope scope) {
    final partner = data.partnerForScope(scope);
    if (partner == null) return data.accounts;
    return data.accounts
        .where((a) => !a.isJoint && a.ownerId == partner.id)
        .toList();
  }

  List<Goal> _goals(BudgetScope scope) {
    final partner = data.partnerForScope(scope);
    if (partner == null) return data.goals;
    return data.goals.where((g) => g.ownerId == partner.id).toList();
  }

  NetWorthPoint at(DateTime date, BudgetScope scope, {bool current = false}) {
    var liquidity = 0;
    var investments = 0;
    var debts = 0;
    for (final a in _accounts(scope)) {
      final balance = current ? data.balanceOf(a.id) : data.balanceAt(a, date);
      if (a.type.isLiability) {
        debts += balance < 0 ? -balance : 0;
        if (balance > 0) liquidity += balance;
      } else if (a.type.isInvestment) {
        investments += balance;
      } else {
        liquidity += balance;
      }
    }
    var goals = 0;
    for (final g in _goals(scope)) {
      goals += current ? data.savedFor(g) : data.goalSavedAt(g, date);
    }
    return NetWorthPoint(
      date: Dates.dateOnly(date),
      liquidity: liquidity,
      goals: goals,
      investments: investments,
      debts: debts,
    );
  }

  NetWorthPoint current(BudgetScope scope) =>
      at(data.today, scope, current: true);

  /// Serie mensile (fine mese) degli ultimi [months] mesi + oggi.
  List<NetWorthPoint> history(BudgetScope scope, {int months = 12}) {
    final today = data.today;
    final points = <NetWorthPoint>[];
    for (var i = months - 1; i >= 1; i--) {
      final monthEnd = Dates.endOfMonth(
        Dates.addMonths(Dates.startOfMonth(today), -i, preferredDay: 1),
      );
      points.add(at(monthEnd, scope));
    }
    points.add(current(scope));
    return points;
  }
}
