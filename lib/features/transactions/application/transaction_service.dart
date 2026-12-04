import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/domain/portfolio.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/l10n/l10n.dart';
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
    this.recurringId,
    this.scheduledId,
    this.goalId,
    this.holdingId,
    this.quantity,
    this.isNegativeAdjustment = false,
    this.partnerId,
    this.createdAt,
    this.originalAmountCents,
    this.originalShareACents,
    this.originalSplitMode,
  }) : date = date ?? Dates.today();

  /// Precompila il form a partire da un movimento esistente (modifica).
  factory TransactionDraft.fromTransaction(
    FinTransaction t,
  ) => TransactionDraft(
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
    // Percentuale personalizzata "congelata" al momento della registrazione.
    customRatioBp: t.isShared && t.splitMode == SplitMode.custom
        ? _frozenRatioBp(t.amountCents, t.shareACents)
        : null,
    exactShareA: t.splitMode == SplitMode.exact ? t.shareACents : null,
    isFixed: t.isFixed,
    receiptId: t.receiptId,
    recurringId: t.recurringId,
    scheduledId: t.scheduledId,
    goalId: t.goalId,
    holdingId: t.holdingId,
    quantity: t.quantity,
    isNegativeAdjustment: t.kind == TxKind.adjustment && t.amountCents < 0,
    partnerId: t.partnerId,
    createdAt: t.createdAt,
    originalAmountCents: t.isShared ? t.amountCents : null,
    originalShareACents: t.isShared ? t.shareACents : null,
    originalSplitMode: t.isShared ? t.splitMode : null,
  );

  /// Precompila una nuova registrazione duplicando un movimento esistente.
  factory TransactionDraft.duplicateOf(FinTransaction t) => TransactionDraft(
    kind: t.kind == TxKind.adjustment || t.kind == TxKind.settlement
        ? TxKind.expense
        : t.kind,
    amountCents: t.amountCents.abs(),
    accountId: t.accountId,
    toAccountId: t.kind.hasTarget ? t.toAccountId : null,
    date: Dates.today(),
    category: t.macroarea,
    subcategory: t.subcategory,
    merchant: t.merchant,
    note: t.note,
    isShared: t.isShared,
    splitMode: t.splitMode ?? SplitMode.proportional,
    customRatioBp: t.isShared && t.splitMode == SplitMode.custom
        ? _frozenRatioBp(t.amountCents, t.shareACents)
        : null,
    exactShareA: t.splitMode == SplitMode.exact ? t.shareACents : null,
    isFixed: t.isFixed,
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
  String? recurringId;
  String? scheduledId;
  String? goalId;
  String? holdingId;
  double? quantity;
  bool isNegativeAdjustment;
  String? partnerId;
  DateTime? createdAt;

  /// Quote originali di una spesa condivisa in modifica: la ripartizione è
  /// "congelata" alla registrazione, quindi correggere nota o data di una
  /// vecchia spesa proporzionale non la ricalcola con gli stipendi di oggi.
  final int? originalAmountCents;
  final int? originalShareACents;
  final SplitMode? originalSplitMode;

  bool get isEdit => id != null;

  static int? _frozenRatioBp(int amount, int shareA) => amount > 0
      ? (shareA * SplitCalculator.fullBp / amount).round().clamp(
          0,
          SplitCalculator.fullBp,
        )
      : null;

  /// Quota di A già congelata da riusare in modifica (null = calcolo nuovo).
  int? frozenShareA() {
    final originalAmount = originalAmountCents;
    final originalShareA = originalShareACents;
    if (!isEdit ||
        originalAmount == null ||
        originalShareA == null ||
        originalSplitMode != splitMode ||
        splitMode == SplitMode.exact) {
      return null;
    }
    final ratio = _frozenRatioBp(originalAmount, originalShareA);
    // Percentuale personalizzata cambiata dall'utente: nuovo calcolo.
    if (splitMode == SplitMode.custom && customRatioBp != ratio) return null;
    if (amountCents == originalAmount) return originalShareA;
    return ratio == null ? null : SplitCalculator.split(amountCents, ratio).a;
  }

  String? validate() {
    final l10n = L10n.current;
    if (amountCents <= 0) return l10n.txErrorAmount;
    if (accountId == null) return l10n.txErrorAccount;
    if (kind == TxKind.transfer &&
        (toAccountId == null || toAccountId == accountId)) {
      return l10n.recurringDifferentTarget;
    }
    if (kind == TxKind.expense && category == null) {
      return l10n.txErrorCategory;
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
      final frozenA = d.frozenShareA();
      if (frozenA != null) {
        shareA = frozenA;
        shareB = d.amountCents - frozenA;
      } else {
        final split = data.splitFor(
          d.amountCents,
          d.splitMode,
          overrideBp: d.splitMode == SplitMode.custom ? d.customRatioBp : null,
          exactShareA: d.exactShareA,
        );
        shareA = split.a;
        shareB = split.b;
      }
    }
    final now = DateTime.now();
    final signedAmount =
        d.kind == TxKind.adjustment && d.isNegativeAdjustment
        ? -d.amountCents.abs()
        : d.amountCents.abs();
    final tx = FinTransaction(
      id: d.id ?? Ids.newId(),
      coupleId: data.couple.id,
      kind: d.kind,
      amountCents: signedAmount,
      accountId: d.accountId!,
      toAccountId: d.kind.hasTarget ? d.toAccountId : null,
      partnerId: account?.ownerId ?? d.partnerId ?? data.me.id,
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
      recurringId: d.recurringId,
      scheduledId: d.scheduledId,
      goalId: d.goalId,
      holdingId: d.holdingId,
      quantity: d.quantity,
      createdAt: d.createdAt ?? now,
      updatedAt: now,
    );
    await _repo.saveTransaction(tx);
    await _ref
        .read(settingsControllerProvider.notifier)
        .rememberQuickAdd(
          accountId: tx.accountId,
          category: d.kind == TxKind.expense ? tx.category : null,
          shared: tx.isShared,
        );
    return tx;
  }

  static String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// Elimina un movimento mantenendo coerenti spese programmate e obiettivi:
  /// una spesa nata dalla conversione di una spesa programmata la riporta a
  /// "pianificata" (torna nelle previsioni e nella liquidità reale) e un
  /// versamento su obiettivo aggiorna lo stato "completato".
  Future<void> delete(FinTransaction t, {FinanceData? data}) async {
    final actor = data?.mode == DataMode.cloud ? data!.me.id : null;
    await _repo.inTransaction(() async {
      await _repo.deleteTransaction(t, actorPartnerId: actor);
      await _afterRemovalChange(t, data, removed: true);
    });
  }

  /// Annulla una cancellazione (snackbar "Annulla").
  Future<void> restore(FinTransaction t, {FinanceData? data}) async {
    final actor = data?.mode == DataMode.cloud ? data!.me.id : null;
    await _repo.inTransaction(() async {
      await _repo.saveTransaction(t.copyWith(deletedAt: null));
      if (t.receiptId != null) {
        final receipt = await _repo.getReceipt(t.receiptId!);
        if (receipt != null &&
            receipt.deletedAt == null &&
            (actor == null || receipt.ownerId == actor)) {
          await _repo.saveReceipt(receipt.copyWith(transactionId: t.id));
        }
      }
      await _afterRemovalChange(t, data, removed: false);
    });
  }

  Future<void> _afterRemovalChange(
    FinTransaction t,
    FinanceData? data, {
    required bool removed,
  }) async {
    // Compravendita di quote: la posizione torna com'era (o la si riapplica).
    final holdingId = t.holdingId;
    if (t.isTrade && holdingId != null) {
      final holding = await _repo.getHolding(holdingId);
      if (holding != null && holding.deletedAt == null) {
        await _repo.saveHolding(
          removed
              ? PortfolioMath.revertTrade(holding, t)
              : PortfolioMath.reapplyTrade(holding, t),
        );
      }
    }
    final scheduledId = t.scheduledId;
    if (scheduledId != null) {
      final s = await _repo.getScheduled(scheduledId);
      if (s != null && s.deletedAt == null) {
        if (removed &&
            s.status == ScheduledStatus.converted &&
            s.convertedTransactionId == t.id) {
          await _repo.saveScheduled(
            s.copyWith(
              status: ScheduledStatus.planned,
              convertedTransactionId: null,
            ),
          );
        } else if (!removed && s.status == ScheduledStatus.planned) {
          await _repo.saveScheduled(
            s.copyWith(
              status: ScheduledStatus.converted,
              convertedTransactionId: t.id,
            ),
          );
        }
      }
    }
    final goalId = t.goalId;
    if (data == null || goalId == null || !t.kind.isGoal) return;
    final goal = await _repo.getGoal(goalId);
    if (goal == null || goal.deletedAt != null) return;
    // La fotografia può precedere o seguire la cancellazione: si ricava il
    // saldo dell'obiettivo senza il movimento e poi lo si riaggiunge.
    final effect = t.kind == TxKind.goalDeposit
        ? t.amountCents
        : -t.amountCents;
    final included = data.allTransactions.any((x) => x.id == t.id);
    final without = data.savedFor(goal) - (included ? effect : 0);
    await _syncGoalCompletion(goal, removed ? without : without + effect);
  }

  Future<void> _syncGoalCompletion(Goal goal, int saved) async {
    if (!goal.isCompleted && saved >= goal.targetCents) {
      await _repo.saveGoal(goal.copyWith(completedAt: DateTime.now()));
    } else if (goal.isCompleted && saved < goal.targetCents) {
      await _repo.saveGoal(goal.copyWith(completedAt: null));
    }
  }

  /// "Salda il conto": registra il bonifico di pareggio tra i partner.
  Future<FinTransaction> settle({
    required FinanceData data,
    required String debtorId,
    required int amountCents,
    required String fromAccountId,
    String? toAccountId,
    DateTime? date,
  }) async {
    if (amountCents <= 0) throw ArgumentError(L10n.current.txErrorAmount);
    if (toAccountId != null && toAccountId == fromAccountId) {
      throw ArgumentError(L10n.current.recurringDifferentTarget);
    }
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
      merchant: L10n.current.txSettlementMerchant,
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
    if (amountCents <= 0) throw ArgumentError(L10n.current.txErrorAmount);
    final currentSaved = data.savedFor(goal);
    if (withdraw && amountCents > currentSaved) {
      throw ArgumentError(L10n.current.txErrorAmount);
    }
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
      merchant: withdraw
          ? L10n.current.txGoalWithdrawalMerchant(goal.name)
          : L10n.current.txGoalDepositMerchant(goal.name),
      isShared: false,
      shareACents: 0,
      shareBCents: 0,
      isFixed: false,
      goalId: goal.id,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.inTransaction(() async {
      await _repo.saveTransaction(tx);
      // Completa (o riapre) l'obiettivo in base al nuovo saldo.
      final saved = currentSaved + (withdraw ? -amountCents : amountCents);
      await _syncGoalCompletion(goal, saved);
    });
    return tx;
  }

  /// Converte una spesa programmata (anche "Da Definire") nella spesa reale.
  Future<FinTransaction> convertScheduled(
    ScheduledExpense s,
    TransactionDraft d,
    FinanceData data,
  ) async {
    if (s.status == ScheduledStatus.converted) {
      throw StateError('Scheduled expense already converted');
    }
    d.scheduledId = s.id;
    late FinTransaction tx;
    await _repo.inTransaction(() async {
      tx = await save(d, data);
      await _repo.saveScheduled(
        s.copyWith(
          status: ScheduledStatus.converted,
          convertedTransactionId: tx.id,
        ),
      );
    });
    return tx;
  }

  /// Rettifica della liquidità del conto (es. valore di mercato di un PAC
  /// senza strumenti o liquidità non investita di un Conto Titoli): i titoli
  /// in portafoglio non vengono toccati.
  Future<FinTransaction?> adjustBalance({
    required FinanceData data,
    required Account account,
    required int newBalanceCents,
  }) async {
    final delta = newBalanceCents - data.cashBalanceOf(account.id);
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
      merchant: account.type.isInvestment && data.holdingsOf(account.id).isEmpty
          ? L10n.current.txMarketValueMerchant
          : L10n.current.txAdjustmentMerchant,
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
