import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/entities/entities.dart';

/// Percorsi dei documenti Firestore di FinCouple.
///
/// ```text
/// users/{uid}                              coppia e profilo dell'account
/// invites/{codice}                         codice invito → coppia
/// couples/{coupleId}                       spazio di coppia (+ members uid→partner)
///   partners/{partnerId}                   profili dei due partner
///   accounts/{accountId}                   metadati, privacy e saldo attuale
///     transactions/{txId}                  movimenti del conto
///     holdings/{holdingId}                 posizioni del Conto Titoli
///   shared_transactions/{txId}             movimenti visibili a entrambi
///   incomes | income_confirmations | goals | recurring_rules
///   scheduled_expenses | receipts | wishlist_items
/// ```
abstract final class FirestorePaths {
  static const users = 'users';
  static const invites = 'invites';
  static const couples = 'couples';
  static const partners = 'partners';
  static const accounts = 'accounts';
  static const transactions = 'transactions';
  static const holdings = 'holdings';
  static const sharedTransactions = 'shared_transactions';
  static const incomeConfirmations = 'income_confirmations';
  static const categoryBudgets = 'category_budgets';

  static String couple(String coupleId) => '$couples/$coupleId';

  static String user(String uid) => '$users/$uid';

  static String invite(String code) => '$invites/$code';

  /// Collezione "piatta" della coppia (incomes, goals, receipts…).
  static String collection(String coupleId, String table) =>
      '${couple(coupleId)}/$table';

  static String account(String coupleId, String accountId) =>
      '${couple(coupleId)}/$accounts/$accountId';

  static String accountTransaction(
    String coupleId,
    String accountId,
    String txId,
  ) => '${account(coupleId, accountId)}/$transactions/$txId';

  static String accountHolding(
    String coupleId,
    String accountId,
    String holdingId,
  ) => '${account(coupleId, accountId)}/$holdings/$holdingId';

  static String sharedTransaction(String coupleId, String txId) =>
      '${couple(coupleId)}/$sharedTransactions/$txId';

  /// Foto compressa di uno scontrino su Cloud Storage.
  static String receiptPhoto(String coupleId, String receiptId) =>
      '${couple(coupleId)}/receipts/$receiptId/photo.jpg';
}

/// Conversione tra entità di dominio e documenti Firestore.
///
/// I documenti usano gli stessi nomi snake_case di `toJson()`; `updated_at` è
/// sempre il timestamp del server (orologio unico per il sync), mentre le
/// altre date restano stringhe ISO-8601 come nel database locale.
abstract final class FirestoreCodec {
  static const updatedAt = 'updated_at';
  static const updatedBy = 'updated_by';
  static const tombstone = 'tombstone';
  static const revoked = 'revoked';
  static const partnerVisible = 'partner_visible';
  static const members = 'members';

  /// Campi della coppia gestiti solo dal pairing, mai dal sync ordinario
  /// (un codice invito locale non aggiornato non deve sovrascrivere quello
  /// rigenerato dal partner).
  static const coupleServerFields = {'invite_code', 'created_by'};

  /// Documento da pubblicare per [entity].
  static Map<String, Object?> encode(SyncEntity entity) {
    final data = <String, Object?>{...entity.toJson()};
    data[updatedAt] = FieldValue.serverTimestamp();
    if (entity is Couple) {
      data.removeWhere((key, _) => coupleServerFields.contains(key));
    }
    // Il percorso locale della foto non ha senso sull'altro telefono.
    if (entity is Receipt) data['local_path'] = null;
    return data;
  }

  /// Movimento completo (percorso del conto o copia condivisa).
  static Map<String, Object?> transaction(
    FinTransaction t, {
    required String updatedByPartner,
  }) => {...encode(t), updatedBy: updatedByPartner};

  /// "Lapide" lasciata nel vecchio percorso quando un movimento cambia conto:
  /// non contiene dati finanziari.
  static Map<String, Object?> transactionTombstone({
    required String txId,
    required String coupleId,
    required String accountId,
    required String updatedByPartner,
  }) => {
    'id': txId,
    'couple_id': coupleId,
    'account_id': accountId,
    'partner_id': updatedByPartner,
    updatedBy: updatedByPartner,
    updatedAt: FieldValue.serverTimestamp(),
    tombstone: true,
  };

  /// Copia condivisa revocata: il movimento non è più visibile al partner.
  /// Mantiene [accountId] (opzionale) così un altro membro su conto
  /// cointestato può ricondividerlo senza errori di permesso.
  static Map<String, Object?> sharedRevocation({
    required String txId,
    required String coupleId,
    required String updatedByPartner,
    String? accountId,
  }) => {
    'id': txId,
    'couple_id': coupleId,
    'account_id': ?accountId,
    'partner_id': updatedByPartner,
    updatedBy: updatedByPartner,
    updatedAt: FieldValue.serverTimestamp(),
    revoked: true,
  };

  /// Documento → JSON compatibile con i `fromJson` delle entità
  /// (i Timestamp diventano stringhe ISO-8601 UTC).
  static Map<String, dynamic> decode(Map<String, dynamic> data) => {
    for (final entry in data.entries)
      entry.key: switch (entry.value) {
        final Timestamp ts => ts.toDate().toUtc().toIso8601String(),
        final Object? other => other,
      },
  };

  /// Cursore di sincronizzazione serializzato senza perdita di precisione.
  static String encodeCursor(Timestamp ts) => '${ts.seconds}:${ts.nanoseconds}';

  static Timestamp? decodeCursor(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final seconds = int.tryParse(parts[0]);
    final nanos = int.tryParse(parts[1]);
    if (seconds == null || nanos == null) return null;
    return Timestamp(seconds, nanos);
  }
}
