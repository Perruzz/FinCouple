import '../../utils/dates.dart';
import '../enums.dart';
import '../icon_keys.dart';
import 'sync_entity.dart';

/// Obiettivo di risparmio (salvadanaio) individuale o di coppia.
///
/// Il saldo accantonato è `initialSavedCents` + versamenti − prelievi
/// (movimenti `goal_deposit` / `goal_withdrawal`).
class Goal implements SyncEntity {
  const Goal({
    required this.id,
    required this.coupleId,
    this.ownerId,
    required this.name,
    required this.iconKey,
    required this.colorIndex,
    required this.kind,
    required this.targetCents,
    required this.targetDate,
    required this.initialSavedCents,
    this.monthlyPlanCents,
    required this.priority,
    required this.isPrivate,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;

  /// `null` = obiettivo di coppia.
  final String? ownerId;
  final String name;

  /// Icona vettoriale dell'obiettivo (chiave di `IconKeys`). Su database e
  /// Firestore resta nel campo storico `emoji`.
  final String iconKey;
  final int colorIndex;
  final GoalKind kind;
  final int targetCents;
  final DateTime targetDate;
  final int initialSavedCents;

  /// Quota mensile scelta dall'utente (se null viene calcolata dalla scadenza).
  final int? monthlyPlanCents;

  /// 1 = alta, 2 = media, 3 = bassa.
  final int priority;

  /// Obiettivo individuale nascosto al partner (es. un regalo a sorpresa).
  final bool isPrivate;
  final DateTime? completedAt;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'goals';

  bool get isCouple => ownerId == null;
  bool get isCompleted => completedAt != null;

  Goal copyWith({
    String? name,
    String? iconKey,
    int? colorIndex,
    GoalKind? kind,
    int? targetCents,
    DateTime? targetDate,
    int? initialSavedCents,
    Object? monthlyPlanCents = unset,
    int? priority,
    bool? isPrivate,
    Object? completedAt = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return Goal(
      id: id,
      coupleId: coupleId,
      ownerId: ownerId,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorIndex: colorIndex ?? this.colorIndex,
      kind: kind ?? this.kind,
      targetCents: targetCents ?? this.targetCents,
      targetDate: targetDate ?? this.targetDate,
      initialSavedCents: initialSavedCents ?? this.initialSavedCents,
      monthlyPlanCents: identical(monthlyPlanCents, unset)
          ? this.monthlyPlanCents
          : monthlyPlanCents as int?,
      priority: priority ?? this.priority,
      isPrivate: isPrivate ?? this.isPrivate,
      completedAt: identical(completedAt, unset)
          ? this.completedAt
          : completedAt as DateTime?,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: identical(deletedAt, unset)
          ? this.deletedAt
          : deletedAt as DateTime?,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'couple_id': coupleId,
    'owner_id': ownerId,
    'name': name,
    'emoji': iconKey,
    'color_index': colorIndex,
    'kind': enumToDb(kind),
    'target_cents': targetCents,
    'target_date': Dates.toIsoDate(targetDate),
    'initial_saved_cents': initialSavedCents,
    'monthly_plan_cents': monthlyPlanCents,
    'priority': priority,
    'is_private': isPrivate,
    'completed_at': completedAt?.toUtc().toIso8601String(),
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    ownerId: json['owner_id'] as String?,
    name: json['name'] as String? ?? 'Obiettivo',
    iconKey: json['emoji'] as String? ?? IconKeys.target,
    colorIndex: Json.toInt(json['color_index']),
    kind: enumFromDb(
      GoalKind.values,
      json['kind'] as String? ?? 'other',
      fallback: GoalKind.other,
    ),
    targetCents: Json.toInt(json['target_cents']),
    targetDate: Dates.parseIsoDate(json['target_date']) ?? Dates.today(),
    initialSavedCents: Json.toInt(json['initial_saved_cents']),
    monthlyPlanCents: Json.toIntOrNull(json['monthly_plan_cents']),
    priority: Json.toInt(json['priority'], 2),
    isPrivate: Json.toBool(json['is_private']),
    completedAt: Dates.parseTimestamp(json['completed_at']),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}
