import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/statement_parser.dart';

/// Salva in blocco le righe confermate di un estratto conto bancario in
/// un'unica transazione atomica Drift (e le accoda nell'outbox Firestore).
class StatementImportService {
  StatementImportService(this._ref);

  final Ref _ref;

  FinanceRepository get _repo => _ref.read(financeRepositoryProvider);

  Future<int> importRows({
    required FinanceData data,
    required Account account,
    required List<ImportedRow> rows,
  }) async {
    final selected = rows.where((r) => r.selected).toList();
    if (selected.isEmpty) return 0;

    final now = DateTime.now();
    final partnerId = account.ownerId ?? data.me.id;
    final defaultSplit = data.couple.splitMode;
    final toInsert = <FinTransaction>[];

    for (final row in selected) {
      final isExpense = row.kind == TxKind.expense;
      final shared = isExpense && (account.isJoint || row.isShared);
      var shareA = 0;
      var shareB = 0;
      if (shared) {
        final split = data.splitFor(row.amountCents, defaultSplit);
        shareA = split.a;
        shareB = split.b;
      }
      final rawDiffers =
          row.rawDescription.isNotEmpty &&
          row.rawDescription.toLowerCase() != row.title.toLowerCase();

      toInsert.add(
        FinTransaction(
          id: Ids.newId(),
          coupleId: data.couple.id,
          kind: row.kind,
          amountCents: row.amountCents,
          accountId: account.id,
          partnerId: partnerId,
          occurredOn: row.date,
          category: isExpense ? (row.category ?? Macroarea.shopping).name : null,
          merchant: row.title,
          note: rawDiffers ? row.rawDescription : null,
          isShared: shared,
          splitMode: shared ? defaultSplit : null,
          shareACents: shareA,
          shareBCents: shareB,
          isFixed: false,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    await _repo.saveBundle(EntityBundle(transactions: toInsert));
    return toInsert.length;
  }
}

final statementImportServiceProvider = Provider<StatementImportService>(
  StatementImportService.new,
);
