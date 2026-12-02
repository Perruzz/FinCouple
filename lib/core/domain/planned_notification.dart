/// Notifica locale da programmare per una data futura.
class PlannedNotification {
  const PlannedNotification({
    required this.key,
    required this.date,
    required this.title,
    required this.body,
  });

  /// Chiave stabile (diventa l'id numerico della notifica).
  final String key;
  final DateTime date;
  final String title;
  final String body;
}
