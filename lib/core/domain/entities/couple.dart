import '../../utils/dates.dart';
import '../enums.dart';
import '../icon_keys.dart';
import 'sync_entity.dart';

/// Spazio di coppia con le regole di ripartizione predefinite.
class Couple implements SyncEntity {
  const Couple({
    required this.id,
    required this.name,
    this.inviteCode,
    required this.splitMode,
    required this.splitRatioABp,
    required this.safetyBufferBp,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String name;
  final String? inviteCode;

  /// Regola predefinita per le spese di coppia (equal / proportional / custom).
  final SplitMode splitMode;

  /// Quota del partner A in basis point, usata con [SplitMode.custom].
  final int splitRatioABp;

  /// Cuscinetto di sicurezza (basis point) applicato alla capacità PAC.
  final int safetyBufferBp;

  /// UID dell'utente Firebase che ha creato lo spazio (null in locale).
  final String? createdBy;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'couples';

  double get safetyBuffer => safetyBufferBp / 10000;

  Couple copyWith({
    String? name,
    Object? inviteCode = unset,
    SplitMode? splitMode,
    int? splitRatioABp,
    int? safetyBufferBp,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return Couple(
      id: id,
      name: name ?? this.name,
      inviteCode: identical(inviteCode, unset)
          ? this.inviteCode
          : inviteCode as String?,
      splitMode: splitMode ?? this.splitMode,
      splitRatioABp: splitRatioABp ?? this.splitRatioABp,
      safetyBufferBp: safetyBufferBp ?? this.safetyBufferBp,
      createdBy: createdBy,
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
    'name': name,
    'invite_code': inviteCode,
    'split_mode': enumToDb(splitMode),
    'split_ratio_a_bp': splitRatioABp,
    'safety_buffer_bp': safetyBufferBp,
    'created_by': createdBy,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory Couple.fromJson(Map<String, dynamic> json) => Couple(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'La nostra coppia',
    inviteCode: json['invite_code'] as String?,
    splitMode: enumFromDb(
      SplitMode.values,
      json['split_mode'] as String? ?? 'proportional',
      fallback: SplitMode.proportional,
    ),
    splitRatioABp: Json.toInt(json['split_ratio_a_bp'], 5000),
    safetyBufferBp: Json.toInt(json['safety_buffer_bp'], 1000),
    createdBy: json['created_by'] as String?,
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}

/// Uno dei due membri della coppia.
class Partner implements SyncEntity {
  const Partner({
    required this.id,
    required this.coupleId,
    this.userId,
    required this.displayName,
    required this.iconKey,
    required this.colorIndex,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;

  /// UID dell'utente Firebase collegato (null in modalità locale/demo).
  final String? userId;
  final String displayName;

  /// Avatar vettoriale scelto dal partner (chiave di `IconKeys`). Su database
  /// e Firestore resta nel campo storico `emoji`.
  final String iconKey;
  final int colorIndex;
  final PartnerRole role;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'partners';

  bool get isA => role == PartnerRole.a;

  String get initial =>
      displayName.isEmpty ? '?' : displayName.characters.first.toUpperCase();

  Partner copyWith({
    String? displayName,
    String? iconKey,
    int? colorIndex,
    Object? userId = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return Partner(
      id: id,
      coupleId: coupleId,
      userId: identical(userId, unset) ? this.userId : userId as String?,
      displayName: displayName ?? this.displayName,
      iconKey: iconKey ?? this.iconKey,
      colorIndex: colorIndex ?? this.colorIndex,
      role: role,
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
    'user_id': userId,
    'display_name': displayName,
    'emoji': iconKey,
    'color_index': colorIndex,
    'role': enumToDb(role),
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory Partner.fromJson(Map<String, dynamic> json) => Partner(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    userId: json['user_id'] as String?,
    displayName: json['display_name'] as String? ?? 'Partner',
    iconKey: json['emoji'] as String? ?? IconKeys.smiley,
    colorIndex: Json.toInt(json['color_index']),
    role: enumFromDb(PartnerRole.values, json['role'] as String? ?? 'a'),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}

extension on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}
