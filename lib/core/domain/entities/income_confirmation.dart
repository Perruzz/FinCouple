import '../../utils/dates.dart';
import 'sync_entity.dart';

/// Conferma dello stipendio di un mese: l'importo netto davvero accreditato.
///
/// Nasce dalla card "Giorno di stipendio" in Home. Da quel momento il mese
/// usa l'importo reale al posto di quello atteso: Budget libero, Capacità PAC
/// e calendario si ricalcolano e l'accredito registrato riporta la cifra
/// confermata. L'id è deterministico (serie + mese), così due telefoni che
/// confermano lo stesso stipendio convergono su un unico documento.
class IncomeConfirmation implements SyncEntity {
  const IncomeConfirmation({
    required this.id,
    required this.coupleId,
    required this.partnerId,
    required this.seriesId,
    required this.incomeId,
    required this.month,
    required this.payDate,
    required this.expectedCents,
    required this.amountCents,
    this.accountId,
    this.transactionId,
    required this.confirmedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;
  final String partnerId;

  /// Serie dell'entrata (stabile tra le versioni dello stipendio).
  final String seriesId;

  /// Versione dell'entrata valida nel giorno di paga.
  final String incomeId;

  /// Mese di competenza (primo giorno del mese).
  final DateTime month;

  /// Giorno in cui l'accredito è arrivato (anticipato se il giorno di paga
  /// cade nel weekend o in un festivo).
  final DateTime payDate;

  /// Netto atteso nel mese (con eventuali 13ª/14ª), al momento della conferma.
  final int expectedCents;

  /// Netto realmente accreditato (0 = stipendio non arrivato).
  final int amountCents;
  final String? accountId;

  /// Accredito registrato tra i movimenti (null se non arrivato).
  final String? transactionId;
  final DateTime confirmedAt;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'income_confirmations';

  bool get isReceived => amountCents > 0;

  /// Differenza rispetto all'atteso (straordinari, bonus, trattenute…).
  int get deltaCents => amountCents - expectedCents;

  IncomeConfirmation copyWith({
    String? incomeId,
    DateTime? payDate,
    int? expectedCents,
    int? amountCents,
    Object? accountId = unset,
    Object? transactionId = unset,
    DateTime? confirmedAt,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return IncomeConfirmation(
      id: id,
      coupleId: coupleId,
      partnerId: partnerId,
      seriesId: seriesId,
      incomeId: incomeId ?? this.incomeId,
      month: month,
      payDate: payDate ?? this.payDate,
      expectedCents: expectedCents ?? this.expectedCents,
      amountCents: amountCents ?? this.amountCents,
      accountId: identical(accountId, unset)
          ? this.accountId
          : accountId as String?,
      transactionId: identical(transactionId, unset)
          ? this.transactionId
          : transactionId as String?,
      confirmedAt: confirmedAt ?? this.confirmedAt,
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
    'income_id': incomeId,
    'month': Dates.toIsoDate(month),
    'pay_date': Dates.toIsoDate(payDate),
    'expected_cents': expectedCents,
    'amount_cents': amountCents,
    'account_id': accountId,
    'transaction_id': transactionId,
    'confirmed_at': confirmedAt.toUtc().toIso8601String(),
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory IncomeConfirmation.fromJson(Map<String, dynamic> json) {
    final month =
        Dates.parseIsoDate(json['month']) ?? Dates.startOfMonth(DateTime.now());
    return IncomeConfirmation(
      id: json['id'] as String,
      coupleId: json['couple_id'] as String,
      partnerId: json['partner_id'] as String,
      seriesId: json['series_id'] as String,
      incomeId: json['income_id'] as String? ?? json['series_id'] as String,
      month: Dates.startOfMonth(month),
      payDate: Dates.parseIsoDate(json['pay_date']) ?? month,
      expectedCents: Json.toInt(json['expected_cents']),
      amountCents: Json.toInt(json['amount_cents']),
      accountId: json['account_id'] as String?,
      transactionId: json['transaction_id'] as String?,
      confirmedAt: Dates.parseTimestamp(json['confirmed_at']) ?? DateTime.now(),
      createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
      updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
      deletedAt: Dates.parseTimestamp(json['deleted_at']),
    );
  }
}
