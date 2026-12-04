import '../../utils/dates.dart';
import '../enums.dart';
import 'sync_entity.dart';

/// Posizione su uno strumento finanziario (ETF, azione, obbligazione,
/// crypto…) dentro un Conto Titoli.
///
/// La posizione vive sotto il proprio conto e ne eredita la privacy "Mio,
/// Tuo, Nostro": il partner la vede solo se vede per intero il conto.
/// Quantità e prezzo medio di carico sono lo stato attuale; acquisti e
/// vendite li aggiornano e lasciano un movimento di liquidità sul conto
/// (vedi `FinTransaction.isTrade`).
class Holding implements SyncEntity {
  const Holding({
    required this.id,
    required this.coupleId,
    required this.accountId,
    required this.symbol,
    required this.name,
    required this.type,
    required this.currency,
    this.exchange,
    required this.quantity,
    this.avgCost,
    this.manualPrice,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;
  final String accountId;

  /// Ticker Yahoo Finance (es. `VWCE.DE`, `AAPL`, `BTC-EUR`); vuoto per gli
  /// strumenti inseriti a mano senza quotazione online.
  final String symbol;
  final String name;
  final InstrumentType type;

  /// Valuta di quotazione (ISO 4217, es. `EUR`, `USD`).
  final String currency;

  /// Borsa di quotazione mostrata in UI (es. `XETRA`, `Milan`).
  final String? exchange;

  /// Quote possedute (frazionarie, es. 12,4508). Per le obbligazioni è il
  /// valore nominale.
  final double quantity;

  /// Prezzo medio di carico in euro per quota, commissioni incluse (per le
  /// obbligazioni in percentuale del nominale). Facoltativo.
  final double? avgCost;

  /// Prezzo inserito a mano (euro per quota o % del nominale), usato quando
  /// non c'è una quotazione online.
  final double? manualPrice;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'holdings';

  bool get hasTicker => symbol.trim().isNotEmpty;

  /// Etichetta breve: il ticker o, in mancanza, il nome.
  String get shortLabel => hasTicker ? symbol.trim() : name;

  /// Costo di carico complessivo in centesimi (null se il PMC non è noto).
  int? get costBasisCents => avgCost == null
      ? null
      : (quantity * avgCost! * type.priceFactor * 100).round();

  Holding copyWith({
    String? symbol,
    String? name,
    InstrumentType? type,
    String? currency,
    Object? exchange = unset,
    double? quantity,
    Object? avgCost = unset,
    Object? manualPrice = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return Holding(
      id: id,
      coupleId: coupleId,
      accountId: accountId,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      exchange: identical(exchange, unset)
          ? this.exchange
          : exchange as String?,
      quantity: quantity ?? this.quantity,
      avgCost: identical(avgCost, unset)
          ? this.avgCost
          : (avgCost as num?)?.toDouble(),
      manualPrice: identical(manualPrice, unset)
          ? this.manualPrice
          : (manualPrice as num?)?.toDouble(),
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
    'account_id': accountId,
    'symbol': symbol,
    'name': name,
    'asset_type': enumToDb(type),
    'currency': currency,
    'exchange': exchange,
    'quantity': quantity,
    'avg_cost': avgCost,
    'manual_price': manualPrice,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    accountId: json['account_id'] as String,
    symbol: json['symbol'] as String? ?? '',
    name: json['name'] as String? ?? (json['symbol'] as String? ?? '—'),
    type: enumFromDb(
      InstrumentType.values,
      json['asset_type'] as String? ?? 'other',
      fallback: InstrumentType.other,
    ),
    currency: json['currency'] as String? ?? 'EUR',
    exchange: json['exchange'] as String?,
    quantity: Json.toDouble(json['quantity']),
    avgCost: Json.toDoubleOrNull(json['avg_cost']),
    manualPrice: Json.toDoubleOrNull(json['manual_price']),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}
