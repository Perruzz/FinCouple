import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers/data_providers.dart';
import '../domain/ledger_engine.dart';

part 'ledger_providers.g.dart';

/// Saldo dare/avere tra i partner ("Chi deve cosa").
@riverpod
LedgerSummary? ledger(Ref ref) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? null : LedgerEngine.compute(data);
}

/// Piano mensile di alimentazione del conto cointestato.
@riverpod
JointFundingPlan? jointFunding(Ref ref) {
  final data = ref.watch(financeDataOrNullProvider);
  return data == null ? null : LedgerEngine.jointFunding(data);
}
