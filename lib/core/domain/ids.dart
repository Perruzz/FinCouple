import 'package:uuid/uuid.dart';

import '../utils/dates.dart';

/// Generazione degli identificativi.
///
/// I movimenti generati automaticamente (ricorrenze, stipendi) usano UUID v5
/// deterministici: se entrambi i telefoni registrano lo stesso addebito mentre
/// sono offline, la scrittura su Firestore converge su un unico documento.
abstract final class Ids {
  static const Uuid _uuid = Uuid();

  /// Namespace UUID dell'app (costante, non cambiarla: romperebbe l'idempotenza).
  static const String _namespace = '7b0f4c61-2f6e-4d39-9a51-3c8e5f0d2a74';

  static String newId() => _uuid.v4();

  static String recurringOccurrence(String ruleId, DateTime date) =>
      _uuid.v5(_namespace, 'recurring:$ruleId:${Dates.iso(date)}');

  static String incomeOccurrence(
    String seriesId,
    DateTime date, {
    String? extra,
  }) => _uuid.v5(
    _namespace,
    'income:$seriesId:${Dates.iso(date)}${extra == null ? '' : ':$extra'}',
  );

  /// Conferma dello stipendio di una serie in un mese: un solo documento
  /// anche se entrambi i telefoni confermano (o riconfermano) lo stesso mese.
  static String incomeConfirmation(String seriesId, DateTime month) => _uuid.v5(
    _namespace,
    'income-confirmation:$seriesId:${Dates.iso(Dates.startOfMonth(month))}',
  );

  /// Soglia mensile per macroarea: deterministica per coppia + ambito +
  /// categoria, così non nascono duplicati se entrambi i telefoni la modificano.
  static String categoryBudget(
    String coupleId,
    String category, {
    String? ownerId,
  }) => _uuid.v5(
    _namespace,
    'category-budget:$coupleId:${ownerId ?? 'couple'}:$category',
  );

  /// Codice invito locale (in cloud lo genera il server).
  static String inviteCode() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final bytes = _uuid.v4().replaceAll('-', '');
    final buffer = StringBuffer();
    for (var i = 0; i < 6; i++) {
      final value = int.parse(bytes.substring(i * 2, i * 2 + 2), radix: 16);
      buffer.write(alphabet[value % alphabet.length]);
    }
    return buffer.toString();
  }
}
