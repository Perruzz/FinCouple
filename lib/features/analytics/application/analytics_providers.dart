import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/enums.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/utils/dates.dart';
import '../domain/analytics_engine.dart';

part 'analytics_providers.g.dart';

@riverpod
MonthlyReport? monthlyReport(Ref ref, DateTime month, BudgetScope scope) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? null : AnalyticsEngine(data).monthly(month, scope);
}

@riverpod
List<MonthTrend> monthTrend(Ref ref, DateTime month, BudgetScope scope) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? const [] : AnalyticsEngine(data).trend(month, scope);
}

@riverpod
List<MacroareaDelta> macroareaDeltas(
  Ref ref,
  DateTime month,
  BudgetScope scope,
) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null
      ? const []
      : AnalyticsEngine(data).monthOverMonth(month, scope);
}

@riverpod
List<NetWorthPoint> netWorthHistory(Ref ref, BudgetScope scope) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? const [] : NetWorthEngine(data).history(scope);
}

@riverpod
List<CategoryBudgetStatus> categoryBudgetStatuses(
  Ref ref,
  DateTime month,
  BudgetScope scope,
) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null
      ? const []
      : AnalyticsEngine(data).categoryBudgets(month, scope);
}

@riverpod
MonthlyComparison? monthlyComparison(
  Ref ref,
  DateTime month,
  BudgetScope scope,
) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? null : AnalyticsEngine(data).comparison(month, scope);
}

@riverpod
List<SmartInsight> monthlyInsights(
  Ref ref,
  DateTime month,
  BudgetScope scope,
) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? const [] : AnalyticsEngine(data).insights(month, scope);
}

@riverpod
RecurringSummary? recurringSummary(Ref ref, BudgetScope scope) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? null : AnalyticsEngine(data).recurringSummary(scope);
}

/// Mese selezionato nella schermata Analisi.
@Riverpod(keepAlive: true)
class AnalyticsMonth extends _$AnalyticsMonth {
  @override
  DateTime build() => Dates.startOfMonth(DateTime.now());

  void setMonth(DateTime month) {
    final target = Dates.startOfMonth(month);
    final current = Dates.startOfMonth(DateTime.now());
    state = target.isAfter(current) ? current : target;
  }

  void previous() => state = Dates.addMonths(state, -1, preferredDay: 1);

  void next() {
    final candidate = Dates.addMonths(state, 1, preferredDay: 1);
    if (!candidate.isAfter(Dates.startOfMonth(DateTime.now()))) {
      state = candidate;
    }
  }
}
