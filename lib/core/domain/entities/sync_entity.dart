/// Contratto comune a tutte le entità sincronizzate con Supabase.
///
/// Ogni riga ha un UUID generato dal client (offline-first), un `updated_at`
/// impostato dal server per il last-write-wins e un `deleted_at` per le
/// cancellazioni soft che si propagano all'altro dispositivo.
abstract interface class SyncEntity {
  String get id;
  DateTime get updatedAt;
  DateTime? get deletedAt;

  /// Nome della tabella PostgreSQL.
  String get tableName;

  /// Serializzazione snake_case compatibile con PostgREST.
  Map<String, dynamic> toJson();
}

/// Sentinella per i `copyWith` che devono poter impostare un campo a `null`.
const Object unset = _Unset();

class _Unset {
  const _Unset();
}

/// Helper di parsing tolleranti (PostgREST restituisce `bigint` come numero,
/// ma alcuni client/proxy li serializzano come stringa).
abstract final class Json {
  static int toInt(Object? raw, [int fallback = 0]) {
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    if (raw is String) {
      return int.tryParse(raw) ?? double.tryParse(raw)?.round() ?? fallback;
    }
    return fallback;
  }

  static int? toIntOrNull(Object? raw) {
    if (raw == null) return null;
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    if (raw is String) {
      return int.tryParse(raw) ?? double.tryParse(raw)?.round();
    }
    return null;
  }

  static bool toBool(Object? raw, [bool fallback = false]) {
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    if (raw is String) return raw == 'true' || raw == 't' || raw == '1';
    return fallback;
  }

  static String? toStr(Object? raw) => raw?.toString();
}
