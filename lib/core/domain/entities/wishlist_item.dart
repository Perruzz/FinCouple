import '../../utils/dates.dart';
import '../enums.dart';
import 'sync_entity.dart';

/// Elemento della wishlist, della lista spesa o idea regalo.
class WishlistItem implements SyncEntity {
  const WishlistItem({
    required this.id,
    required this.coupleId,
    required this.addedBy,
    required this.listType,
    required this.title,
    this.note,
    this.url,
    this.estimatedCents,
    required this.priority,
    this.forPartnerId,
    required this.isDone,
    this.convertedGoalId,
    this.convertedTransactionId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;
  final String addedBy;
  final WishlistType listType;
  final String title;
  final String? note;
  final String? url;
  final int? estimatedCents;
  final int priority;

  /// Destinatario di un'idea regalo: l'elemento gli resta nascosto.
  final String? forPartnerId;
  final bool isDone;
  final String? convertedGoalId;
  final String? convertedTransactionId;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'wishlist_items';

  bool get isConverted =>
      convertedGoalId != null || convertedTransactionId != null;

  WishlistItem copyWith({
    WishlistType? listType,
    String? title,
    Object? note = unset,
    Object? url = unset,
    Object? estimatedCents = unset,
    int? priority,
    Object? forPartnerId = unset,
    bool? isDone,
    Object? convertedGoalId = unset,
    Object? convertedTransactionId = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return WishlistItem(
      id: id,
      coupleId: coupleId,
      addedBy: addedBy,
      listType: listType ?? this.listType,
      title: title ?? this.title,
      note: identical(note, unset) ? this.note : note as String?,
      url: identical(url, unset) ? this.url : url as String?,
      estimatedCents: identical(estimatedCents, unset)
          ? this.estimatedCents
          : estimatedCents as int?,
      priority: priority ?? this.priority,
      forPartnerId: identical(forPartnerId, unset)
          ? this.forPartnerId
          : forPartnerId as String?,
      isDone: isDone ?? this.isDone,
      convertedGoalId: identical(convertedGoalId, unset)
          ? this.convertedGoalId
          : convertedGoalId as String?,
      convertedTransactionId: identical(convertedTransactionId, unset)
          ? this.convertedTransactionId
          : convertedTransactionId as String?,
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
    'added_by': addedBy,
    'list_type': enumToDb(listType),
    'title': title,
    'note': note,
    'url': url,
    'estimated_cents': estimatedCents,
    'priority': priority,
    'for_partner_id': forPartnerId,
    'is_done': isDone,
    'converted_goal_id': convertedGoalId,
    'converted_transaction_id': convertedTransactionId,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory WishlistItem.fromJson(Map<String, dynamic> json) => WishlistItem(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    addedBy: json['added_by'] as String,
    listType: enumFromDb(
      WishlistType.values,
      json['list_type'] as String? ?? 'wishlist',
      fallback: WishlistType.wishlist,
    ),
    title: json['title'] as String? ?? '',
    note: json['note'] as String?,
    url: json['url'] as String?,
    estimatedCents: Json.toIntOrNull(json['estimated_cents']),
    priority: Json.toInt(json['priority'], 2),
    forPartnerId: json['for_partner_id'] as String?,
    isDone: Json.toBool(json['is_done']),
    convertedGoalId: json['converted_goal_id'] as String?,
    convertedTransactionId: json['converted_transaction_id'] as String?,
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}
