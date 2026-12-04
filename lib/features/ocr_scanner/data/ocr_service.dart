import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/ids.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../domain/receipt_parser.dart';

part 'ocr_service.g.dart';

/// Risultato di una scansione: foto salvata + dati estratti.
class ScanResult {
  const ScanResult({
    required this.receiptId,
    required this.imagePath,
    required this.parsed,
  });

  final String receiptId;
  final String imagePath;
  final ParsedReceipt parsed;
}

/// Pipeline di scansione 100% on-device:
/// foto/galleria → ritaglio → compressione → OCR ML Kit → parser italiano.
class OcrService {
  OcrService._();

  static final OcrService instance = OcrService._();

  final ImagePicker _picker = ImagePicker();

  Future<String?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 2600,
      maxHeight: 2600,
      imageQuality: 95,
    );
    return file?.path;
  }

  /// Ritaglio interattivo (UCrop su Android, TOCropViewController su iOS).
  Future<String> crop(
    String path, {
    required Color toolbarColor,
    required Color onToolbar,
    required Color accent,
  }) async {
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: path,
        compressQuality: 95,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: L10n.current.scanCropTitle,
            toolbarColor: toolbarColor,
            toolbarWidgetColor: onToolbar,
            activeControlsWidgetColor: accent,
            freeStyleCropEnabled: true,
            lockAspectRatio: false,
            initAspectRatio: CropAspectRatioPreset.original,
          ),
          IOSUiSettings(
            title: L10n.current.scanCropTitle,
            doneButtonTitle: L10n.current.scanCropDone,
            cancelButtonTitle: L10n.current.commonCancel,
            aspectRatioLockEnabled: false,
          ),
        ],
      );
      return cropped?.path ?? path;
    } catch (e) {
      debugPrint('Ritaglio non disponibile: $e');
      return path;
    }
  }

  /// Comprime la foto (JPEG ~1600px) e la salva nell'archivio dell'app.
  Future<String> compressAndStore(String path, String receiptId) async {
    final dir = await receiptsDirectory();
    final target = p.join(dir.path, '$receiptId.jpg');
    try {
      final result = await FlutterImageCompress.compressAndGetFile(
        path,
        target,
        minWidth: 1600,
        minHeight: 1600,
        quality: 78,
      );
      if (result != null) return result.path;
    } catch (e) {
      debugPrint('Compressione non riuscita, salvo l\'originale: $e');
    }
    return File(path).copy(target).then((f) => f.path);
  }

  /// Riconoscimento del testo sul dispositivo (nessun dato lascia il telefono).
  Future<ParsedReceipt> recognize(String path) async {
    final recognizer = TextRecognizer();
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(path),
      );
      // Ordina le righe dall'alto verso il basso per un parsing coerente.
      final lines =
          [
            for (final block in result.blocks)
              for (final line in block.lines) line,
          ]..sort((a, b) {
            final dy = a.boundingBox.top.compareTo(b.boundingBox.top);
            return dy != 0
                ? dy
                : a.boundingBox.left.compareTo(b.boundingBox.left);
          });
      final text = _mergeRows(lines);
      return ReceiptParser.parse(text);
    } finally {
      await recognizer.close();
    }
  }

  /// Unisce le righe allineate orizzontalmente (es. "TOTALE ........ 23,40").
  String _mergeRows(List<TextLine> lines) {
    final rows = <List<TextLine>>[];
    for (final line in lines) {
      final row = rows.where((r) {
        final ref = r.first.boundingBox;
        final tolerance = ref.height * 0.6;
        return (line.boundingBox.center.dy - ref.center.dy).abs() < tolerance;
      }).firstOrNull;
      if (row == null) {
        rows.add([line]);
      } else {
        row.add(line);
      }
    }
    return rows
        .map(
          (r) =>
              (r..sort(
                    (a, b) => a.boundingBox.left.compareTo(b.boundingBox.left),
                  ))
                  .map((l) => l.text)
                  .join(' '),
        )
        .join('\n');
  }

  /// Pipeline completa.
  Future<ScanResult?> scan(
    ImageSource source, {
    required Color toolbarColor,
    required Color onToolbar,
    required Color accent,
  }) async {
    final picked = await pick(source);
    if (picked == null) return null;
    final cropped = await crop(
      picked,
      toolbarColor: toolbarColor,
      onToolbar: onToolbar,
      accent: accent,
    );
    final receiptId = Ids.newId();
    final stored = await compressAndStore(cropped, receiptId);
    final parsed = await recognize(stored);
    return ScanResult(receiptId: receiptId, imagePath: stored, parsed: parsed);
  }
}

Future<Directory> receiptsDirectory() async {
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(docs.path, 'receipts'));
  if (!dir.existsSync()) await dir.create(recursive: true);
  return dir;
}

/// File locale della foto di uno scontrino visibile (scaricata da Storage se serve).
@riverpod
Future<File?> receiptImage(Ref ref, String receiptId) async {
  final data = ref.watch(financeDataOrNullProvider);
  final receipt = data?.receipts.where((r) => r.id == receiptId).firstOrNull;
  if (receipt == null) return null;
  return resolveReceiptImage(receipt);
}

/// Rimuove un'immagine temporanea se la scansione viene annullata prima del salvataggio.
Future<void> deleteReceiptFile(String path) async {
  try {
    final file = File(path);
    if (file.existsSync()) await file.delete();
  } catch (_) {}
}

Future<File?> resolveReceiptImage(Receipt receipt) async {
  final local = receipt.localPath;
  if (local != null && File(local).existsSync()) return File(local);
  final dir = await receiptsDirectory();
  final cached = File(p.join(dir.path, '${receipt.id}.jpg'));
  if (cached.existsSync()) return cached;
  final storagePath = receipt.storagePath;
  if (storagePath == null || !CloudService.instance.isAvailable) return null;
  try {
    final bytes = await CloudService.instance.downloadReceipt(storagePath);
    await cached.writeAsBytes(bytes, flush: true);
    return cached;
  } catch (e) {
    debugPrint('Download scontrino non riuscito: $e');
    return null;
  }
}
