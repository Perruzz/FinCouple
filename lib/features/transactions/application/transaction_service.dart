import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/dates.dart';

part 'transaction_service.g.dart';

/// Dati raccolti dal form di inserimento rapido.
class TransactionDraft {
  TransactionDraft({
    this.id,
    this.kind = TxKind.expense,
    this.amountCents = 0,
    this.accountId,
    this.toAccountId,
    DateTime? date,
    this.category,
    this.subcategory,
    this.merchant,
    this.note,
    this.isShared = false,
    this.splitMode = SplitMode.proportional,
    this.customRatioBp,
    this.exactShareA,
    this.isFixed = false,
    this.receiptId,
    this.scheduledId,
    this.goalId,
    this.partnerId,
    this.createdAt,
  }) : date = date ?? Dates.today();

  /// Precompila il form a partire da un movimento esistente (modifica).
  factory TransactionDraft.fromTransaction(FinTransaction t) =>
      TransactionDraft(
        id: t.id,
        kind: t.kind,
        amountCents: t.amountCents.abs(),
        accountId: t.accountId,
        toAccountId: t.toAccountId,
        date: t.occurredOn,
        category: t.macroarea,
        subcategory: t.subcategory,
        merchant: t.merchant,
        note: t.note,
        isShared: t.isShared,
        splitMode: t.splitMode ?? SplitMode.proportional,
        exactShareA: t.splitMode == SplitMode.exact ? t.shareACents : null,
        isFixed: t.isFixed,
        receiptId: t.receiptId,
        scheduledId: t.scheduledId,
        goalId: t.goalId,
        partnerId: t.partnerId,
        createdAt: t.createdAt,
      );

  String? id;
  TxKind kind;
  int amountCents;
  String? accountId;
  String? toAccountId;
  DateTime date;
  Macroarea? category;
  String? subcategory;
  String? merchant;
  String? note;
  bool isShared;
  SplitMode splitMode;
  int? customRatioBp;
  int? exactShareA;
  bool isFixed;
  String? receiptId;
  String? scheduledId;
  String? goalId;
  String? partnerId;
  DateTime? createdAt;

  bool get isEdit => id != null;

  String? validate() {
    if (amountCents <= 0) return 'Inserisci un importo';
    if (accountId == null) return 'Scegli il conto';
    if (kind == TxKind.transfer &&
        (toAccountId == null || toAccountId == accountId)) {
      return 'Scegli un conto di destinazione diverso';
    }
    if (kind == TxKind.expense && category == null) {
      return 'Scegli la macroarea';
    }
    return null;
  }
}

@Riverpod(keepAlive: true)
TransactionService transactionService(Ref ref) => TransactionService(ref);

/// Casi d'uso sui movimenti: inserimento, modifica, pareggi, obiettivi.
class TransactionService {
  TransactionService(this._ref);

  final Ref _ref;

  FinanceRepository get _repo => _ref.read(financeRepositoryProvider);

  Future<FinTransaction> save(TransactionDraft d, FinanceData data) async {
    final error = d.validate();
    if (error != null) throw ArgumentError(error);
    final account = data.accountById[d.accountId];
    final shared = d.kind == TxKind.expense && d.isShared;
    var shareA = 0;
    var shareB = 0;
    if (shared) {
      final split = data.splitFor(
        d.amountCents,
        d.splitMode,
        overrideBp: d.splitMode == SplitMode.custom ? d.customRatioBp : null,
        exactShareA: d.exactShareA,
      );
      shareA = split.a;
      shareB = split.b;
    }
    final now = DateTime.now();
    final tx = FinTransaction(
      id: d.id ?? Ids.newId(),
      coupleId: data.couple.id,
      kind: d.kind,
      amountCents: d.amountCents,
      accountId: d.accountId!,
      toAccountId: d.kind.hasTarget ? d.toAccountId : null,
      partnerId: d.partnerId ?? account?.ownerId ?? data.me.id,
      occurredOn: Dates.dateOnly(d.date),
      category: d.kind == TxKind.transfer ? null : d.category?.name,
      subcategory: d.kind == TxKind.transfer ? null : _clean(d.subcategory),
      merchant: _clean(d.merchant),
      note: _clean(d.note),
      isShared: shared,
      splitMode: shared ? d.splitMode : null,
      shareACents: shareA,
      shareBCents: shareB,
      isFixed: d.isFixed,
      receiptId: d.receiptId,
      scheduledId: d.scheduledId,
      goalId: d.goalId,
      createdAt: d.createdAt ?? now,
      updatedAt: now,
    );
    await _repo.saveTransaction(tx);
    await _ref
        .read(settingsControllerProvider.notifier)
        .rememberQuickAdd(
          accountId: tx.accountId,
          category: d.kind == TxKind.expense ? tx.category : null,
        );
    return tx;
  }

  static String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  Future<void> delete(FinTransaction t) => _repo.deleteTransaction(t);

  /// Annulla una cancellazione (snackbar "Annulla").
  Future<void> restore(FinTransaction t) =>
      _repo.saveTransaction(t.copyWith(deletedAt: null));

  /// "Salda il conto": registra il bonifico di pareggio tra i partner.
  Future<FinTransaction> settle({
    required FinanceData data,
    required String debtorId,
    required int amountCents,
    required String fromAccountId,
    String? toAccountId,
    DateTime? date,
  }) async {
    final now = DateTime.now();
    final tx = FinTransaction(
      id: Ids.newId(),
      coupleId: data.couple.id,
      kind: TxKind.settlement,
      amountCents: amountCents,
      accountId: fromAccountId,
      toAccountId: toAccountId,
      partnerId: debtorId,
      occurredOn: Dates.dateOnly(date ?? now),
      merchant: 'Pareggio conti',
      isShared: false,
      shareACents: 0,
      shareBCents: 0,
      isFixed: false,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveTransaction(tx);
    return tx;
  }

  /// Versamento (o prelievo) su un salvadanaio.
  Future<FinTransaction> moveGoalMoney({
    required FinanceData data,
    required Goal goal,
    required int amountCents,
    required String accountId,
    bool withdraw = false,
  }) async {
    final now = DateTime.now();
    final account = data.accountById[accountId];
    final tx = FinTransaction(
      id: Ids.newId(),
      coupleId: data.couple.id,
      kind: withdraw ? TxKind.goalWithdrawal : TxKind.goalDeposit,
      amountCents: amountCents,
      accountId: accountId,
      partnerId: account?.ownerId ?? data.me.id,
      occurredOn: Dates.today(),
      merchant: '${withdraw ? 'Prelievo da' : 'Versamento su'} ${goal.name}',
      isShared: false,
      shareACents: 0,
      shareBCents: 0,
      isFixed: false,
      goalId: goal.id,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveTransaction(tx);

    // Completa (o riapre) l'obiettivo in base al nuovo saldo.
    final saved = data.savedFor(goal) + (withdraw ? -amountCents : amountCents);
    if (!goal.isCompleted && saved >= goal.targetCents) {
      await _repo.saveGoal(goal.copyWith(completedAt: now));
    } else if (goal.isCompleted && saved < goal.targetCents) {
      await _repo.saveGoal(goal.copyWith(completedAt: null));
    }
    return tx;
  }

  /// Converte una spesa programmata (anche "Da Definire") nella spesa reale.
  Future<FinTransaction> convertScheduled(
    ScheduledExpense s,
    TransactionDraft d,
    FinanceData data,
  ) async {
    d.scheduledId = s.id;
    final tx = await save(d, data);
    await _repo.saveScheduled(
      s.copyWith(
        status: ScheduledStatus.converted,
        convertedTransactionId: tx.id,
      ),
    );
    return tx;
  }

  /// Rettifica del saldo (es. valore di mercato del PAC).
  Future<FinTransaction?> adjustBalance({
    required FinanceData data,
    required Account account,
    required int newBalanceCents,
  }) async {
    final delta = newBalanceCents - data.balanceOf(account.id);
    if (delta == 0) return null;
    final now = DateTime.now();
    final tx = FinTransaction(
      id: Ids.newId(),
      coupleId: data.couple.id,
      kind: TxKind.adjustment,
      amountCents: delta,
      accountId: account.id,
      partnerId: account.ownerId ?? data.me.id,
      occurredOn: Dates.today(),
      merchant: account.type.isInvestment
          ? 'Aggiornamento valore di mercato'
          : 'Rettifica saldo',
      isShared: false,
      shareACents: 0,
      shareBCents: 0,
      isFixed: false,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveTransaction(tx);
    return tx;
  }
}
