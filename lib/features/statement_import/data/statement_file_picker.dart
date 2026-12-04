import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/statement_parser.dart';

/// Picker di sistema nativo per file CSV / Excel (`.xlsx`):
/// - Android: `ACTION_OPEN_DOCUMENT` (SAF, nessun permesso di archiviazione);
/// - iOS: `UIDocumentPickerViewController` (File / iCloud Drive / Drive).
abstract interface class StatementFilePicker {
  Future<StatementFile?> pick();
}

class NativeStatementFilePicker implements StatementFilePicker {
  const NativeStatementFilePicker();

  static const channel = MethodChannel('com.fincouple.app/file_picker');

  @override
  Future<StatementFile?> pick() async {
    if (kIsWeb) return null;
    try {
      final raw = await channel.invokeMapMethod<Object?, Object?>(
        'pickStatementFile',
      );
      if (raw == null) return null;
      final name = raw['name'] as String?;
      final bytes = raw['bytes'] as Uint8List?;
      if (name == null || bytes == null || bytes.isEmpty) return null;
      return StatementFile(name: name, bytes: bytes);
    } on MissingPluginException catch (e) {
      debugPrint('StatementFilePicker non disponibile su questa piattaforma: $e');
      return null;
    } on PlatformException catch (e) {
      debugPrint('Errore apertura file estratto conto: $e');
      rethrow;
    }
  }
}

final statementFilePickerProvider = Provider<StatementFilePicker>(
  (_) => const NativeStatementFilePicker(),
);
