import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stato locale che accompagna il database e va eliminato con esso.
abstract final class LocalDataCleaner {
  /// Prefisso delle preferenze del SyncEngine (cursori dei listener, foto
  /// in attesa di upload).
  static const syncPrefix = 'sync.';

  /// Cancella i cursori di sincronizzazione: senza questa pulizia, ricollegandosi
  /// alla stessa coppia dopo un reset il SyncEngine ripartirebbe dall'ultimo
  /// cursore e scaricherebbe solo le modifiche successive, lasciando incompleto
  /// il database appena svuotato.
  static Future<void> clearSyncState(SharedPreferences prefs) async {
    final keys = prefs
        .getKeys()
        .where((k) => k.startsWith(syncPrefix))
        .toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  /// Elimina le foto degli scontrini salvate sul telefono.
  static Future<void> deleteReceiptPhotos() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'receipts'));
      if (dir.existsSync()) await dir.delete(recursive: true);
    } catch (e) {
      debugPrint('Foto degli scontrini non eliminate: $e');
    }
  }

  /// Elimina eventuali PDF/CSV/Excel esportati rimasti nella cartella temp.
  static Future<void> deleteTempExports() async {
    try {
      final tmp = await getTemporaryDirectory();
      if (!tmp.existsSync()) return;
      for (final entity in tmp.listSync()) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (name.startsWith('FinCouple_') &&
            (name.endsWith('.pdf') ||
                name.endsWith('.csv') ||
                name.endsWith('.xlsx'))) {
          await entity.delete();
        }
      }
    } catch (e) {
      debugPrint('Export temporanei non eliminati: $e');
    }
  }
}
