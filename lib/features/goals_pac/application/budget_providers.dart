import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/enums.dart';
import '../../../core/providers/data_providers.dart';
import '../domain/budget_engine.dart';

part 'budget_providers.g.dart';

/// Reverse budgeting per un ambito (io / partner / coppia).
@riverpod
BudgetBreakdown? budget(Ref ref, BudgetScope scope) {
  final data = ref.watch(financeDataOrNullProvider);
  if (data == null) return null;
  if (scope == BudgetScope.partner && data.other == null) return null;
  return BudgetEngine(data).compute(scope);
}

/// Ambito selezionato nelle card di budget (condiviso tra Home e Obiettivi).
@Riverpod(keepAlive: true)
class SelectedBudgetScope extends _$SelectedBudgetScope {
  @override
  BudgetScope build() => BudgetScope.me;

  void select(BudgetScope scope) => state = scope;
}
