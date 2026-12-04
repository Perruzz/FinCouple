import '../../utils/dates.dart';
import '../enums.dart';
import 'sync_entity.dart';

/// Conto individuale ("Mio" / "Tuo") o cointestato ("Nostro").
class Account implements SyncEntity {
  const Account({
    required this.id,
    required this.coupleId,
    this.ownerId,
    required this.isJoint,
    required this.name,
    required this.type,
    required this.visibility,
    required this.openingBalanceCents,
    required this.openingDate,
    required this.colorIndex,
    this.archivedAt,
    required this.sortOrder,
    this.balanceCacheCents,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;

  /// Partner proprietario; `null` per i conti cointestati.
  final String? ownerId;
  final bool isJoint;
  final String name;
  final AccountType type;
  final AccountVisibility visibility;
  final int openingBalanceCents;
  final DateTime openingDate;
  final int colorIndex;

  /// Conto chiuso: resta nello storico ma non è più selezionabile.
  final DateTime? archivedAt;
  final int sortOrder;

  /// Saldo attuale pubblicato dal telefono del proprietario (serve per i
  /// conti "Solo saldo" del partner, di cui non si leggono i movimenti).
  final int? balanceCacheCents;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'accounts';

  bool get isArchived => archivedAt != null;

  Account copyWith({
    String? name,
    AccountType? type,
    AccountVisibility? visibility,
    int? openingBalanceCents,
    DateTime? openingDate,
    int? colorIndex,
    Object? archivedAt = unset,
    int? sortOrder,
    Object? balanceCacheCents = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return Account(
      id: id,
      coupleId: coupleId,
      ownerId: ownerId,
      isJoint: isJoint,
      name: name ?? this.name,
      type: type ?? this.type,
      visibility: isJoint
          ? AccountVisibility.transparent
          : (visibility ?? this.visibility),
      openingBalanceCents: openingBalanceCents ?? this.openingBalanceCents,
      openingDate: openingDate ?? this.openingDate,
      colorIndex: colorIndex ?? this.colorIndex,
      archivedAt: identical(archivedAt, unset)
          ? this.archivedAt
          : archivedAt as DateTime?,
      sortOrder: sortOrder ?? this.sortOrder,
      balanceCacheCents: identical(balanceCacheCents, unset)
          ? this.balanceCacheCents
          : balanceCacheCents as int?,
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
    'is_joint': isJoint,
    'name': name,
    'type': enumToDb(type),
    'visibility': enumToDb(visibility),
    'opening_balance_cents': openingBalanceCents,
    'opening_date': Dates.toIsoDate(openingDate),
    'color_index': colorIndex,
    'archived_at': archivedAt?.toUtc().toIso8601String(),
    'sort_order': sortOrder,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    ownerId: json['owner_id'] as String?,
    isJoint: Json.toBool(json['is_joint']),
    name: json['name'] as String? ?? 'Conto',
    type: enumFromDb(
      AccountType.values,
      json['type'] as String? ?? 'checking',
      fallback: AccountType.checking,
    ),
    visibility: enumFromDb(
      AccountVisibility.values,
      json['visibility'] as String? ?? 'transparent',
      fallback: AccountVisibility.transparent,
    ),
    openingBalanceCents: Json.toInt(json['opening_balance_cents']),
    openingDate: Dates.parseIsoDate(json['opening_date']) ?? Dates.today(),
    colorIndex: Json.toInt(json['color_index']),
    archivedAt: Dates.parseTimestamp(json['archived_at']),
    sortOrder: Json.toInt(json['sort_order']),
    balanceCacheCents: Json.toIntOrNull(json['balance_cache_cents']),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}

/// Entrata ricorrente (stipendio, variabili) versionata nel tempo.
///
/// Un aumento di stipendio non modifica la versione esistente: la chiude con
/// [validTo] e ne crea una nuova con lo stesso [seriesId]. Così i report sui
/// mesi passati restano coerenti.
class Income implements SyncEntity {
  const Income({
    required this.id,
    required this.coupleId,
    required this.partnerId,
    required this.seriesId,
    required this.label,
    required this.kind,
    required this.amountCents,
    required this.payDay,
    this.accountId,
    required this.hasThirteenth,
    required this.thirteenthMonth,
    required this.hasFourteenth,
    required this.fourteenthMonth,
    required this.amortizeExtras,
    required this.autoPost,
    required this.validFrom,
    this.validTo,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;
  final String partnerId;
  final String seriesId;
  final String label;
  final IncomeKind kind;

  /// Netto mensile (per le entrate variabili: media mensile stimata).
  final int amountCents;

  /// Giorno di accredito (1–31, limitato all'ultimo giorno del mese).
  final int payDay;
  final String? accountId;
  final bool hasThirteenth;
  final int thirteenthMonth;
  final bool hasFourteenth;
  final int fourteenthMonth;

  /// Se vero, 13ª e 14ª vengono "spalmate" su 12 mesi nel budget mensile.
  final bool amortizeExtras;

  /// Registra automaticamente l'accredito nel giorno di paga.
  final bool autoPost;
  final DateTime validFrom;
  final DateTime? validTo;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'incomes';

  int get extraMonthsCount => (hasThirteenth ? 1 : 0) + (hasFourteenth ? 1 : 0);

  /// Equivalente mensile annualizzato: (12 + mensilità extra) / 12.
  int get monthlyEquivalentCents =>
      amountCents + (amountCents * extraMonthsCount / 12).round();

  bool isValidOn(DateTime day) {
    final d = Dates.dateOnly(day);
    if (d.isBefore(Dates.dateOnly(validFrom))) return false;
    if (validTo != null && d.isAfter(Dates.dateOnly(validTo!))) return false;
    return true;
  }

  /// Vero se la versione copre almeno un giorno del mese indicato.
  bool overlapsMonth(DateTime month) {
    final start = Dates.startOfMonth(month);
    final end = Dates.endOfMonth(month);
    if (Dates.dateOnly(validFrom).isAfter(end)) return false;
    if (validTo != null && Dates.dateOnly(validTo!).isBefore(start)) {
      return false;
    }
    return true;
  }

  /// Entrata attesa nel mese [month] (con eventuali mensilità aggiuntive).
  int amountForMonth(DateTime month, {bool amortized = true}) {
    if (!overlapsMonth(month)) return 0;
    if (amortized && amortizeExtras) return monthlyEquivalentCents;
    var total = amountCents;
    if (hasThirteenth && month.month == thirteenthMonth) total += amountCents;
    if (hasFourteenth && month.month == fourteenthMonth) total += amountCents;
    return total;
  }

  Income copyWith({
    String? label,
    IncomeKind? kind,
    int? amountCents,
    int? payDay,
    Object? accountId = unset,
    bool? hasThirteenth,
    int? thirteenthMonth,
    bool? hasFourteenth,
    int? fourteenthMonth,
    bool? amortizeExtras,
    bool? autoPost,
    DateTime? validFrom,
    Object? validTo = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return Income(
      id: id,
      coupleId: coupleId,
      partnerId: partnerId,
      seriesId: seriesId,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      amountCents: amountCents ?? this.amountCents,
      payDay: payDay ?? this.payDay,
      accountId: identical(accountId, unset)
          ? this.accountId
          : accountId as String?,
      hasThirteenth: hasThirteenth ?? this.hasThirteenth,
      thirteenthMonth: thirteenthMonth ?? this.thirteenthMonth,
      hasFourteenth: hasFourteenth ?? this.hasFourteenth,
      fourteenthMonth: fourteenthMonth ?? this.fourteenthMonth,
      amortizeExtras: amortizeExtras ?? this.amortizeExtras,
      autoPost: autoPost ?? this.autoPost,
      validFrom: validFrom ?? this.validFrom,
      validTo: identical(validTo, unset) ? this.validTo : validTo as DateTime?,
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
    'partner_id': partnerId,
    'series_id': seriesId,
    'label': label,
    'kind': enumToDb(kind),
    'amount_cents': amountCents,
    'pay_day': payDay,
    'account_id': accountId,
    'has_thirteenth': hasThirteenth,
    'thirteenth_month': thirteenthMonth,
    'has_fourteenth': hasFourteenth,
    'fourteenth_month': fourteenthMonth,
    'amortize_extras': amortizeExtras,
    'auto_post': autoPost,
    'valid_from': Dates.toIsoDate(validFrom),
    'valid_to': Dates.toIsoDate(validTo),
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory Income.fromJson(Map<String, dynamic> json) => Income(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    partnerId: json['partner_id'] as String,
    seriesId: json['series_id'] as String? ?? json['id'] as String,
    label: json['label'] as String? ?? 'Stipendio',
    kind: enumFromDb(
      IncomeKind.values,
      json['kind'] as String? ?? 'salary',
      fallback: IncomeKind.salary,
    ),
    amountCents: Json.toInt(json['amount_cents']),
    payDay: Json.toInt(json['pay_day'], 27),
    accountId: json['account_id'] as String?,
    hasThirteenth: Json.toBool(json['has_thirteenth']),
    thirteenthMonth: Json.toInt(json['thirteenth_month'], 12),
    hasFourteenth: Json.toBool(json['has_fourteenth']),
    fourteenthMonth: Json.toInt(json['fourteenth_month'], 7),
    amortizeExtras: Json.toBool(json['amortize_extras'], true),
    autoPost: Json.toBool(json['auto_post'], true),
    validFrom: Dates.parseIsoDate(json['valid_from']) ?? Dates.today(),
    validTo: Dates.parseIsoDate(json['valid_to']),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}
