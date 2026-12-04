import 'dart:math' as math;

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
        if (account != null && account.isJoint) {
          if (isThisMonth) sharedMonth += t.amountCents;
          continue;
        }
        final payer = account?.ownerId ?? t.partnerId;
        int delta;
        if (payer == a.id) {
          delta = t.shareBCents; // B deve ad A la sua quota
          if (isThisMonth) {
            sharedMonth += t.amountCents;
            paidAMonth += t.amountCents;
          }
        } else if (payer == b.id) {
          delta = -t.shareACents; // A deve a B la sua quota
          if (isThisMonth) {
            sharedMonth += t.amountCents;
            paidBMonth += t.amountCents;
          }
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
        if (payer != a.id && payer != b.id) continue;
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

  /// Calcola quanto ciascun partner dovrebbe versare ogni mese sul conto
  /// cointestato in base a spese ricorrenti, programmate e spesa variabile
  /// media sostenuta sul cointestato, confrontandolo coi versamenti del mese.
  static JointFundingPlan? jointFunding(FinanceData data) {
    final a = data.partnerA;
    final b = data.partnerB;
    final joints = data.jointAccounts;
    if (a == null || b == null || joints.isEmpty) return null;
    final jointIds = {for (final acc in joints) acc.id};
    final month = Dates.startOfMonth(data.now);

    var recurringTotal = 0;
    for (final rule in data.recurring) {
      if (rule.isPaused || rule.kind != RecurringKind.expense) continue;
      if (!rule.isActiveOn(data.now) &&
          !Dates.isSameMonth(rule.startDate, month)) {
        continue;
      }
      if (jointIds.contains(rule.accountId)) {
        recurringTotal += rule.monthlyEquivalentCents;
      }
    }

    var scheduledTotal = 0;
    final horizon = Dates.addMonths(month, 24);
    for (final s in data.scheduled) {
      if (!s.isPlanned || s.dueDate.isAfter(horizon)) continue;
      final isJointTarget =
          (s.accountId != null && jointIds.contains(s.accountId)) ||
          (s.accountId == null && (s.isShared || s.ownerId == null));
      if (!isJointTarget) continue;
      final monthsUntil = math.max(1, Dates.monthDiff(month, s.dueDate) + 1);
      scheduledTotal += (s.prudentialCents / monthsUntil).ceil();
    }

    // Media delle spese variabili pagate dal cointestato negli ultimi 3 mesi
    // completi, includendo i mesi a zero spese da quando il conto è attivo ed
    // escludendo le ricorrenze (già conteggiate in recurringTotal anche se
    // non marcate come fisse).
    DateTime? earliestActiveMonth;
    for (final acc in joints) {
      final m = Dates.startOfMonth(acc.openingDate);
      if (earliestActiveMonth == null || m.isBefore(earliestActiveMonth)) {
        earliestActiveMonth = m;
      }
    }
    for (final t in data.transactions) {
      if (!jointIds.contains(t.accountId) &&
          !jointIds.contains(t.toAccountId)) {
        continue;
      }
      final m = Dates.startOfMonth(t.occurredOn);
      if (earliestActiveMonth == null || m.isBefore(earliestActiveMonth)) {
        earliestActiveMonth = m;
      }
    }

    final variableHistory = <int>[];
    for (var i = 1; i <= 3; i++) {
      final m = Dates.addMonths(month, -i);
      if (earliestActiveMonth != null && m.isBefore(earliestActiveMonth)) {
        continue;
      }
      var sum = 0;
      for (final t in data.transactions) {
        if (!jointIds.contains(t.accountId) ||
            t.kind != TxKind.expense ||
            t.isFixed ||
            t.recurringId != null ||
            t.scheduledId != null) {
          continue;
        }
        if (Dates.isSameMonth(t.occurredOn, m)) {
          sum += t.amountCents;
        }
      }
      variableHistory.add(sum);
    }
    final avgVariable = variableHistory.isEmpty
        ? 0
        : (variableHistory.reduce((x, y) => x + y) / variableHistory.length)
              .round();

    final monthlyNeeded = recurringTotal + scheduledTotal + avgVariable;
    if (monthlyNeeded <= 0) return null;

    final split = data.splitFor(monthlyNeeded, data.couple.splitMode);

    var transferredA = 0;
    var transferredB = 0;
    for (final t in data.transactions) {
      if (t.kind != TxKind.transfer) continue;
      if (!Dates.isSameMonth(t.occurredOn, month)) continue;
      if (!jointIds.contains(t.toAccountId) || jointIds.contains(t.accountId)) {
        continue;
      }
      final sender = data.ownerOf(t);
      if (sender == a.id) {
        transferredA += t.amountCents;
      } else if (sender == b.id) {
        transferredB += t.amountCents;
      }
    }

    return JointFundingPlan(
      primaryJointAccount: joints.first,
      partnerA: a,
      partnerB: b,
      monthlyNeeded: monthlyNeeded,
      recurringPart: recurringTotal,
      scheduledPart: scheduledTotal,
      variablePart: avgVariable,
      targetA: split.a,
      targetB: split.b,
      transferredA: transferredA,
      transferredB: transferredB,
    );
  }
}

/// Piano mensile di alimentazione del conto cointestato.
class JointFundingPlan {
  const JointFundingPlan({
    required this.primaryJointAccount,
    required this.partnerA,
    required this.partnerB,
    required this.monthlyNeeded,
    required this.recurringPart,
    required this.scheduledPart,
    required this.variablePart,
    required this.targetA,
    required this.targetB,
    required this.transferredA,
    required this.transferredB,
  });

  final Account primaryJointAccount;
  final Partner partnerA;
  final Partner partnerB;
  final int monthlyNeeded;
  final int recurringPart;
  final int scheduledPart;
  final int variablePart;
  final int targetA;
  final int targetB;
  final int transferredA;
  final int transferredB;

  int get totalTransferred => transferredA + transferredB;

  int targetFor(String partnerId) {
    if (partnerId == partnerA.id) return targetA;
    if (partnerId == partnerB.id) return targetB;
    return 0;
  }

  int transferredFor(String partnerId) {
    if (partnerId == partnerA.id) return transferredA;
    if (partnerId == partnerB.id) return transferredB;
    return 0;
  }

  int remainingFor(String partnerId) =>
      math.max(0, targetFor(partnerId) - transferredFor(partnerId));

  int get totalRemaining =>
      remainingFor(partnerA.id) + remainingFor(partnerB.id);

  bool get allCovered => totalRemaining == 0;

  double progressFor(String partnerId) {
    final target = targetFor(partnerId);
    if (target <= 0) return 1;
    return (transferredFor(partnerId) / target).clamp(0.0, 1.0);
  }
}
