import 'dart:math' as math;

import '../../../core/domain/entities/entities.dart';
import '../../../core/utils/dates.dart';

/// Stato di avanzamento di un obiettivo rispetto alla scadenza.
enum GoalHealth { completed, onTrack, behind, overdue }

/// Calcoli puri sugli obiettivi di risparmio.
abstract final class GoalMath {
  static int remaining(Goal goal, int saved) =>
      math.max(0, goal.targetCents - saved);

  static double progress(Goal goal, int saved) =>
      goal.targetCents <= 0 ? 0 : (saved / goal.targetCents).clamp(0.0, 1.0);

  /// Quota mensile necessaria per raggiungere il target entro la data.
  static int requiredMonthly(Goal goal, int saved, {DateTime? now}) {
    final rest = remaining(goal, saved);
    if (rest == 0) return 0;
    final months = Dates.monthsLeftUntil(goal.targetDate, from: now);
    return (rest / months).ceil();
  }

  /// Quota effettivamente pianificata: quella scelta dall'utente o quella
  /// necessaria per rispettare la scadenza.
  static int plannedMonthly(Goal goal, int saved, {DateTime? now}) {
    if (goal.isCompleted || remaining(goal, saved) == 0) return 0;
    return goal.monthlyPlanCents ?? requiredMonthly(goal, saved, now: now);
  }

  /// Mesi necessari per completare l'obiettivo con una certa quota mensile.
  static int? monthsToComplete(int remainingCents, int monthly) {
    if (remainingCents <= 0) return 0;
    if (monthly <= 0) return null;
    return (remainingCents / monthly).ceil();
  }

  /// Data stimata di completamento.
  static DateTime? projectedDate(
    Goal goal,
    int saved,
    int monthly, {
    DateTime? now,
  }) {
    final months = monthsToComplete(remaining(goal, saved), monthly);
    if (months == null) return null;
    final base = Dates.dateOnly(now ?? DateTime.now());
    // Il versamento del mese corrente conta come primo mese.
    return Dates.endOfMonth(
      Dates.addMonths(Dates.startOfMonth(base), math.max(0, months - 1)),
    );
  }

  static GoalHealth health(Goal goal, int saved, {DateTime? now}) {
    final today = Dates.dateOnly(now ?? DateTime.now());
    if (goal.isCompleted || saved >= goal.targetCents) {
      return GoalHealth.completed;
    }
    if (today.isAfter(goal.targetDate)) return GoalHealth.overdue;
    final monthly = plannedMonthly(goal, saved, now: now);
    final projected = projectedDate(goal, saved, monthly, now: now);
    if (projected == null) return GoalHealth.behind;
    final deadline = Dates.endOfMonth(goal.targetDate);
    return projected.isAfter(deadline) ? GoalHealth.behind : GoalHealth.onTrack;
  }
}

/// Risultato del simulatore "What-If".
class WhatIfResult {
  const WhatIfResult({
    required this.baseMonthly,
    required this.newMonthly,
    required this.baseMonths,
    required this.newMonths,
    required this.baseDate,
    required this.newDate,
    required this.basePac,
    required this.newPac,
    required this.targetDate,
  });

  final int baseMonthly;
  final int newMonthly;
  final int? baseMonths;
  final int? newMonths;
  final DateTime? baseDate;
  final DateTime? newDate;
  final int basePac;
  final int newPac;
  final DateTime targetDate;

  /// Mesi di anticipo (positivi) o di ritardo (negativi).
  int get monthsGained {
    if (baseMonths == null || newMonths == null) return 0;
    return baseMonths! - newMonths!;
  }

  int get deltaMonthly => newMonthly - baseMonthly;

  bool get meetsDeadline =>
      newDate != null && !newDate!.isAfter(Dates.endOfMonth(targetDate));

  bool get pacExhausted => newPac <= 0 && deltaMonthly > basePac;
}

/// Simulatore: "se aumento il risparmio di X €/mese, di quanti mesi anticipo
/// l'obiettivo e quanto mi resta per il PAC?".
abstract final class WhatIfSimulator {
  static WhatIfResult simulate({
    required Goal goal,
    required int saved,
    required int deltaMonthly,
    required int pacCapacity,
    DateTime? now,
  }) {
    final base = GoalMath.plannedMonthly(goal, saved, now: now);
    final effectiveBase = base > 0
        ? base
        : GoalMath.requiredMonthly(goal, saved, now: now);
    final newMonthly = math.max(0, effectiveBase + deltaMonthly);
    final effectiveDelta = newMonthly - effectiveBase;
    final rest = GoalMath.remaining(goal, saved);
    return WhatIfResult(
      baseMonthly: effectiveBase,
      newMonthly: newMonthly,
      baseMonths: GoalMath.monthsToComplete(rest, effectiveBase),
      newMonths: GoalMath.monthsToComplete(rest, newMonthly),
      baseDate: GoalMath.projectedDate(goal, saved, effectiveBase, now: now),
      newDate: GoalMath.projectedDate(goal, saved, newMonthly, now: now),
      basePac: pacCapacity,
      newPac: math.max(0, pacCapacity - effectiveDelta),
      targetDate: goal.targetDate,
    );
  }
}
