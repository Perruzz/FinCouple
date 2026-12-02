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

/// Motore di analisi: spese per macroarea, confronto mensile, rapporto
/// fisse/variabili e tasso di risparmio.
class AnalyticsEngine {
  AnalyticsEngine(this.data);

  final FinanceData data;

  Iterable<FinTransaction> _inMonth(DateTime month) =>
      data.transactions.where((t) => Dates.isSameMonth(t.occurredOn, month));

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

    for (final t in _inMonth(month)) {
      switch (t.kind) {
        case TxKind.income:
          final partner = data.partnerForScope(scope);
          if (partner == null || data.ownerOf(t) == partner.id) {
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
            final current = merchants[key] ?? (0, 0);
            merchants[key] = (current.$1 + share, current.$2 + 1);
          }
        case TxKind.goalDeposit:
          if (_belongsToScope(t, scope)) invested += t.amountCents;
        case TxKind.goalWithdrawal:
          if (_belongsToScope(t, scope)) invested -= t.amountCents;
        case TxKind.transfer:
          final target = data.accountById[t.toAccountId];
          if (target != null &&
              (target.type.isInvestment ||
                  target.type == AccountType.savings) &&
              _belongsToScope(t, scope)) {
            invested += t.amountCents;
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

    final displayNames = <String, String>{
      for (final t in _inMonth(month))
        if ((t.merchant ?? '').trim().isNotEmpty)
          t.merchant!.trim().toLowerCase(): t.merchant!.trim(),
    };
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

  bool _belongsToScope(FinTransaction t, BudgetScope scope) {
    final partner = data.partnerForScope(scope);
    if (partner == null) return true;
    final account = data.accountById[t.accountId];
    if (account != null && account.isJoint) return true;
    return data.ownerOf(t) == partner.id;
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
