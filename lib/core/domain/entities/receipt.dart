import '../../l10n/l10n.dart';
import '../../utils/dates.dart';
import '../macroarea.dart';
import 'sync_entity.dart';

enum WarrantyStatus { none, active, expiring, expired }

/// Scontrino o fattura archiviata (con eventuale garanzia).
class Receipt implements SyncEntity {
  const Receipt({
    required this.id,
    required this.coupleId,
    required this.ownerId,
    this.transactionId,
    this.merchant,
    this.totalCents,
    this.purchaseDate,
    this.category,
    this.rawText,
    this.localPath,
    this.storagePath,
    this.warrantyMonths,
    this.warrantyExpiresOn,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;
  final String ownerId;
  final String? transactionId;
  final String? merchant;
  final int? totalCents;
  final DateTime? purchaseDate;
  final String? category;

  /// Testo grezzo estratto dall'OCR (utile per la ricerca full-text).
  final String? rawText;

  /// Percorso del file sul dispositivo che ha scattato la foto.
  final String? localPath;

  /// Percorso della foto su Firebase Storage
  /// (`couples/{coupleId}/receipts/{id}/photo.jpg`).
  final String? storagePath;
  final int? warrantyMonths;
  final DateTime? warrantyExpiresOn;
  final String? note;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'receipts';

  Macroarea? get macroarea => Macroarea.tryParse(category);

  String get displayTitle => (merchant != null && merchant!.trim().isNotEmpty)
      ? merchant!.trim()
      : L10n.current.receiptDefaultTitle;

  WarrantyStatus warrantyStatus({DateTime? now}) {
    if (warrantyExpiresOn == null) return WarrantyStatus.none;
    final today = Dates.dateOnly(now ?? DateTime.now());
    final days = Dates.daysBetween(today, warrantyExpiresOn!);
    if (days < 0) return WarrantyStatus.expired;
    if (days <= 60) return WarrantyStatus.expiring;
    return WarrantyStatus.active;
  }

  /// Avanzamento della garanzia (0 = appena acquistato, 1 = scaduta).
  double warrantyElapsed({DateTime? now}) {
    if (warrantyExpiresOn == null || purchaseDate == null) return 0;
    final total = Dates.daysBetween(purchaseDate!, warrantyExpiresOn!);
    if (total <= 0) return 1;
    final elapsed = Dates.daysBetween(purchaseDate!, now ?? DateTime.now());
    return (elapsed / total).clamp(0.0, 1.0);
  }

  Receipt copyWith({
    Object? transactionId = unset,
    Object? merchant = unset,
    Object? totalCents = unset,
    Object? purchaseDate = unset,
    Object? category = unset,
    Object? rawText = unset,
    Object? localPath = unset,
    Object? storagePath = unset,
    Object? warrantyMonths = unset,
    Object? warrantyExpiresOn = unset,
    Object? note = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return Receipt(
      id: id,
      coupleId: coupleId,
      ownerId: ownerId,
      transactionId: identical(transactionId, unset)
          ? this.transactionId
          : transactionId as String?,
      merchant: identical(merchant, unset)
          ? this.merchant
          : merchant as String?,
      totalCents: identical(totalCents, unset)
          ? this.totalCents
          : totalCents as int?,
      purchaseDate: identical(purchaseDate, unset)
          ? this.purchaseDate
          : purchaseDate as DateTime?,
      category: identical(category, unset)
          ? this.category
          : category as String?,
      rawText: identical(rawText, unset) ? this.rawText : rawText as String?,
      localPath: identical(localPath, unset)
          ? this.localPath
          : localPath as String?,
      storagePath: identical(storagePath, unset)
          ? this.storagePath
          : storagePath as String?,
      warrantyMonths: identical(warrantyMonths, unset)
          ? this.warrantyMonths
          : warrantyMonths as int?,
      warrantyExpiresOn: identical(warrantyExpiresOn, unset)
          ? this.warrantyExpiresOn
          : warrantyExpiresOn as DateTime?,
      note: identical(note, unset) ? this.note : note as String?,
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
    'transaction_id': transactionId,
    'merchant': merchant,
    'total_cents': totalCents,
    'purchase_date': Dates.toIsoDate(purchaseDate),
    'category': category,
    'raw_text': rawText,
    'local_path': localPath,
    'storage_path': storagePath,
    'warranty_months': warrantyMonths,
    'warranty_expires_on': Dates.toIsoDate(warrantyExpiresOn),
    'note': note,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory Receipt.fromJson(Map<String, dynamic> json) => Receipt(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    ownerId: json['owner_id'] as String,
    transactionId: json['transaction_id'] as String?,
    merchant: json['merchant'] as String?,
    totalCents: Json.toIntOrNull(json['total_cents']),
    purchaseDate: Dates.parseIsoDate(json['purchase_date']),
    category: json['category'] as String?,
    rawText: json['raw_text'] as String?,
    localPath: json['local_path'] as String?,
    storagePath: json['storage_path'] as String?,
    warrantyMonths: Json.toIntOrNull(json['warranty_months']),
    warrantyExpiresOn: Dates.parseIsoDate(json['warranty_expires_on']),
    note: json['note'] as String?,
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}
