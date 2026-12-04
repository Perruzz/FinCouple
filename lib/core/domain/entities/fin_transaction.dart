import '../../utils/dates.dart';
import '../enums.dart';
import '../macroarea.dart';
import 'sync_entity.dart';

/// Movimento: spesa, entrata, trasferimento, pareggio, rettifica o versamento
/// su un obiettivo. Gli importi sono sempre positivi, tranne le rettifiche che
/// possono essere negative (es. rivalutazione negativa del PAC).
///
/// Acquisti e vendite di quote in un Conto Titoli sono rettifiche della
/// liquidità del conto collegate a una posizione ([holdingId]): l'importo è
/// negativo per un acquisto (la liquidità diminuisce) e positivo per una
/// vendita, [quantity] è la variazione di quote. Non sono né entrate né
/// uscite, quindi non alterano le statistiche mensili.
class FinTransaction implements SyncEntity {
  const FinTransaction({
    required this.id,
    required this.coupleId,
    required this.kind,
    required this.amountCents,
    required this.accountId,
    this.toAccountId,
    required this.partnerId,
    required this.occurredOn,
    this.category,
    this.subcategory,
    this.merchant,
    this.note,
    required this.isShared,
    this.splitMode,
    required this.shareACents,
    required this.shareBCents,
    required this.isFixed,
    this.receiptId,
    this.recurringId,
    this.scheduledId,
    this.goalId,
    this.holdingId,
    this.quantity,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;
  final TxKind kind;
  final int amountCents;

  /// Conto di origine (spese, trasferimenti) o di destinazione (entrate).
  final String accountId;

  /// Conto di destinazione per trasferimenti e pareggi.
  final String? toAccountId;

  /// Partner che ha pagato / ricevuto il movimento.
  final String partnerId;
  final DateTime occurredOn;

  /// Chiave della [Macroarea] (`null` per trasferimenti).
  final String? category;
  final String? subcategory;
  final String? merchant;
  final String? note;

  /// Spesa di coppia (entra nel ledger "chi deve cosa").
  final bool isShared;
  final SplitMode? splitMode;

  /// Quote congelate al momento della spesa: lo storico non cambia se in
  /// futuro cambiano gli stipendi o le percentuali di divisione.
  final int shareACents;
  final int shareBCents;

  /// Spesa fissa (affitto, bollette...) rispetto a una variabile.
  final bool isFixed;
  final String? receiptId;
  final String? recurringId;
  final String? scheduledId;
  final String? goalId;

  /// Posizione del Conto Titoli movimentata da un acquisto o una vendita.
  final String? holdingId;

  /// Quote acquistate (positive) o vendute (negative).
  final double? quantity;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'transactions';

  Macroarea? get macroarea => Macroarea.tryParse(category);

  bool get isExpense => kind == TxKind.expense;
  bool get isIncome => kind == TxKind.income;

  /// Acquisto o vendita di quote in un Conto Titoli.
  bool get isTrade =>
      kind == TxKind.adjustment && holdingId != null && quantity != null;
  bool get isBuy => isTrade && quantity! > 0;
  bool get isSell => isTrade && quantity! < 0;

  /// Giroconto tra due conti (non conta come entrata o uscita).
  bool get isTransfer => kind == TxKind.transfer;

  /// Titolo leggibile per liste ed export.
  String get title {
    if (merchant != null && merchant!.trim().isNotEmpty) {
      return merchant!.trim();
    }
    if (note != null && note!.trim().isNotEmpty) return note!.trim();
    if (subcategory != null && subcategory!.isNotEmpty) {
      return Macroarea.subcategoryLabel(subcategory!);
    }
    return macroarea?.label ?? kind.label;
  }

  /// Effetto del movimento sul saldo di [account] in centesimi.
  int effectOn(String account) {
    var delta = 0;
    if (accountId == account) {
      switch (kind) {
        case TxKind.income:
        case TxKind.adjustment:
        case TxKind.goalWithdrawal:
          delta += amountCents;
        case TxKind.expense:
        case TxKind.goalDeposit:
        case TxKind.transfer:
        case TxKind.settlement:
          delta -= amountCents;
      }
    }
    if (toAccountId == account && kind.hasTarget) {
      delta += amountCents;
    }
    return delta;
  }

  FinTransaction copyWith({
    TxKind? kind,
    int? amountCents,
    String? accountId,
    Object? toAccountId = unset,
    String? partnerId,
    DateTime? occurredOn,
    Object? category = unset,
    Object? subcategory = unset,
    Object? merchant = unset,
    Object? note = unset,
    bool? isShared,
    Object? splitMode = unset,
    int? shareACents,
    int? shareBCents,
    bool? isFixed,
    Object? receiptId = unset,
    Object? recurringId = unset,
    Object? scheduledId = unset,
    Object? goalId = unset,
    Object? holdingId = unset,
    Object? quantity = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return FinTransaction(
      id: id,
      coupleId: coupleId,
      kind: kind ?? this.kind,
      amountCents: amountCents ?? this.amountCents,
      accountId: accountId ?? this.accountId,
      toAccountId: identical(toAccountId, unset)
          ? this.toAccountId
          : toAccountId as String?,
      partnerId: partnerId ?? this.partnerId,
      occurredOn: occurredOn ?? this.occurredOn,
      category: identical(category, unset)
          ? this.category
          : category as String?,
      subcategory: identical(subcategory, unset)
          ? this.subcategory
          : subcategory as String?,
      merchant: identical(merchant, unset)
          ? this.merchant
          : merchant as String?,
      note: identical(note, unset) ? this.note : note as String?,
      isShared: isShared ?? this.isShared,
      splitMode: identical(splitMode, unset)
          ? this.splitMode
          : splitMode as SplitMode?,
      shareACents: shareACents ?? this.shareACents,
      shareBCents: shareBCents ?? this.shareBCents,
      isFixed: isFixed ?? this.isFixed,
      receiptId: identical(receiptId, unset)
          ? this.receiptId
          : receiptId as String?,
      recurringId: identical(recurringId, unset)
          ? this.recurringId
          : recurringId as String?,
      scheduledId: identical(scheduledId, unset)
          ? this.scheduledId
          : scheduledId as String?,
      goalId: identical(goalId, unset) ? this.goalId : goalId as String?,
      holdingId: identical(holdingId, unset)
          ? this.holdingId
          : holdingId as String?,
      quantity: identical(quantity, unset)
          ? this.quantity
          : (quantity as num?)?.toDouble(),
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
    'kind': enumToDb(kind),
    'amount_cents': amountCents,
    'account_id': accountId,
    'to_account_id': toAccountId,
    'partner_id': partnerId,
    'occurred_on': Dates.toIsoDate(occurredOn),
    'category': category,
    'subcategory': subcategory,
    'merchant': merchant,
    'note': note,
    'is_shared': isShared,
    'split_mode': splitMode == null ? null : enumToDb(splitMode!),
    'share_a_cents': shareACents,
    'share_b_cents': shareBCents,
    'is_fixed': isFixed,
    'receipt_id': receiptId,
    'recurring_id': recurringId,
    'scheduled_id': scheduledId,
    'goal_id': goalId,
    'holding_id': holdingId,
    'quantity': quantity,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory FinTransaction.fromJson(Map<String, dynamic> json) => FinTransaction(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    kind: enumFromDb(
      TxKind.values,
      json['kind'] as String? ?? 'expense',
      fallback: TxKind.expense,
    ),
    amountCents: Json.toInt(json['amount_cents']),
    accountId: json['account_id'] as String,
    toAccountId: json['to_account_id'] as String?,
    partnerId: json['partner_id'] as String,
    occurredOn: Dates.parseIsoDate(json['occurred_on']) ?? Dates.today(),
    category: json['category'] as String?,
    subcategory: json['subcategory'] as String?,
    merchant: json['merchant'] as String?,
    note: json['note'] as String?,
    isShared: Json.toBool(json['is_shared']),
    splitMode: enumFromDbOrNull(SplitMode.values, json['split_mode']),
    shareACents: Json.toInt(json['share_a_cents']),
    shareBCents: Json.toInt(json['share_b_cents']),
    isFixed: Json.toBool(json['is_fixed']),
    receiptId: json['receipt_id'] as String?,
    recurringId: json['recurring_id'] as String?,
    scheduledId: json['scheduled_id'] as String?,
    goalId: json['goal_id'] as String?,
    holdingId: json['holding_id'] as String?,
    quantity: Json.toDoubleOrNull(json['quantity']),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}
