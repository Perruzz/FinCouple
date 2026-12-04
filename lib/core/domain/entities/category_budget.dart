import '../../utils/dates.dart';
import '../macroarea.dart';
import 'sync_entity.dart';

/// Soglia mensile di spesa per una macroarea (di coppia o personale).
///
/// Consente di monitorare le uscite per categoria con barre di avanzamento
/// e avvisi intelligenti, rispettando la matrice privacy "Mio, Tuo, Nostro":
/// i budget personali privati restano visibili solo al proprietario.
class CategoryBudget implements SyncEntity {
  const CategoryBudget({
    required this.id,
    required this.coupleId,
    this.ownerId,
    required this.category,
    required this.monthlyLimitCents,
    required this.isPrivate,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;

  /// `null` = soglia condivisa di coppia; valorizzato = soglia personale.
  final String? ownerId;

  /// Chiave canonica della macroarea (`Macroarea.name`).
  final String category;

  /// Limite mensile in centesimi (> 0).
  final int monthlyLimitCents;

  /// Se vero (solo per budget personali), il partner non vede questa soglia.
  final bool isPrivate;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'category_budgets';

  bool get isCouple => ownerId == null;
  Macroarea? get macroarea => Macroarea.tryParse(category);

  CategoryBudget copyWith({
    int? monthlyLimitCents,
    bool? isPrivate,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return CategoryBudget(
      id: id,
      coupleId: coupleId,
      ownerId: ownerId,
      category: category,
      monthlyLimitCents: monthlyLimitCents ?? this.monthlyLimitCents,
      isPrivate: ownerId == null ? false : (isPrivate ?? this.isPrivate),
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
    'category': category,
    'monthly_limit_cents': monthlyLimitCents,
    'is_private': isPrivate,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory CategoryBudget.fromJson(Map<String, dynamic> json) => CategoryBudget(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    ownerId: json['owner_id'] as String?,
    category: json['category'] as String? ?? Macroarea.shopping.name,
    monthlyLimitCents: Json.toInt(json['monthly_limit_cents']),
    isPrivate: json['owner_id'] == null
        ? false
        : Json.toBool(json['is_private']),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}
