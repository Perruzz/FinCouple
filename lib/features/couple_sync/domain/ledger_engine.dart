import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/utils/dates.dart';

enum LedgerItemType { sharedExpense, settlement }

/// Voce del ledger di coppia.
class LedgerItem {
  const LedgerItem({
    required this.tx,
    required this.type,
    required this.payerId,
    required this.deltaA,
  });

  final FinTransaction tx;
  final LedgerItemType type;
  final String payerId;

  /// Effetto sul saldo: positivo = B deve di più ad A.
  final int deltaA;
}

/// Saldo dare/avere tra i due partner ("Chi deve cosa").
class LedgerSummary {
  const LedgerSummary({
    required this.balanceA,
    required this.items,
    required this.partnerA,
    required this.partnerB,
    required this.sharedThisMonth,
    required this.paidByAThisMonth,
    required this.paidByBThisMonth,
    required this.lastSettlement,
  });

  /// > 0: B deve ad A · < 0: A deve a B.
  final int balanceA;
  final List<LedgerItem> items;
  final Partner? partnerA;
  final Partner? partnerB;
  final int sharedThisMonth;
  final int paidByAThisMonth;
  final int paidByBThisMonth;
  final FinTransaction? lastSettlement;

  int get amount => balanceA.abs();

  bool get isSettled => amount < 1;

  Partner? get debtor =>
      balanceA > 0 ? partnerB : (balanceA < 0 ? partnerA : null);

  Partner? get creditor =>
      balanceA > 0 ? partnerA : (balanceA < 0 ? partnerB : null);

  /// Saldo dal punto di vista di un partner: positivo = deve ricevere.
  int balanceFor(String partnerId) {
    if (partnerA?.id == partnerId) return balanceA;
    if (partnerB?.id == partnerId) return -balanceA;
    return 0;
  }
}

/// Calcola il ledger: ogni spesa condivisa pagata da un conto personale crea
/// un credito verso il partner pari alla sua quota; i pareggi lo azzerano.
/// Le spese pagate dal conto cointestato non generano debiti.
abstract final class LedgerEngine {
  static LedgerSummary compute(FinanceData data) {
    final a = data.partnerA;
    final b = data.partnerB;
    final items = <LedgerItem>[];
    var balance = 0;
    var sharedMonth = 0;
    var paidAMonth = 0;
    var paidBMonth = 0;
    FinTransaction? lastSettlement;
    final month = Dates.startOfMonth(data.now);

    if (a == null || b == null) {
      return LedgerSummary(
        balanceA: 0,
        items: const [],
        partnerA: a,
        partnerB: b,
        sharedThisMonth: 0,
        paidByAThisMonth: 0,
        paidByBThisMonth: 0,
        lastSettlement: null,
      );
    }

    // Ordine cronologico per avere un saldo progressivo coerente.
    final ordered = [...data.transactions]
      ..sort((x, y) {
        final byDate = x.occurredOn.compareTo(y.occurredOn);
        return byDate != 0 ? byDate : x.createdAt.compareTo(y.createdAt);
      });

    for (final t in ordered) {
      if (t.kind == TxKind.expense && t.isShared) {
        final account = data.accountById[t.accountId];
        final isThisMonth = Dates.isSameMonth(t.occurredOn, month);
        if (isThisMonth) sharedMonth += t.amountCents;
        if (account != null && account.isJoint) continue;
        final payer = account?.ownerId ?? t.partnerId;
        int delta;
        if (payer == a.id) {
          delta = t.shareBCents; // B deve ad A la sua quota
          if (isThisMonth) paidAMonth += t.amountCents;
        } else if (payer == b.id) {
          delta = -t.shareACents; // A deve a B la sua quota
          if (isThisMonth) paidBMonth += t.amountCents;
        } else {
          continue;
        }
        if (delta == 0) continue;
        balance += delta;
        items.add(
          LedgerItem(
            tx: t,
            type: LedgerItemType.sharedExpense,
            payerId: payer,
            deltaA: delta,
          ),
        );
      } else if (t.kind == TxKind.settlement) {
        final account = data.accountById[t.accountId];
        final payer = account?.ownerId ?? t.partnerId;
        final delta = payer == a.id ? t.amountCents : -t.amountCents;
        balance += delta;
        lastSettlement = t;
        items.add(
          LedgerItem(
            tx: t,
            type: LedgerItemType.settlement,
            payerId: payer,
            deltaA: delta,
          ),
        );
      }
    }

    return LedgerSummary(
      balanceA: balance,
      items: items.reversed.toList(),
      partnerA: a,
      partnerB: b,
      sharedThisMonth: sharedMonth,
      paidByAThisMonth: paidAMonth,
      paidByBThisMonth: paidBMonth,
      lastSettlement: lastSettlement,
    );
  }
}
