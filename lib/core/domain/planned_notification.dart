/// Notifica locale da programmare per una data futura.
class PlannedNotification {
  const PlannedNotification({
    required this.key,
    required this.date,
    required this.title,
    required this.body,
    this.allowLate = true,
  });

  /// Chiave stabile (diventa l'id numerico della notifica).
  final String key;
  final DateTime date;
  final String title;
  final String body;

  /// Se l'orario di oggi è già passato, avvisa comunque tra qualche minuto.
  /// Falso per gli avvisi che la Home mostra già (es. stipendio da
  /// confermare con l'app aperta).
  final bool allowLate;
}
