// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// File locale della foto di uno scontrino (le foto restano sul dispositivo
/// che le ha scattate; i metadati si sincronizzano su Firestore Spark).

@ProviderFor(receiptImage)
final receiptImageProvider = ReceiptImageFamily._();

/// File locale della foto di uno scontrino (le foto restano sul dispositivo
/// che le ha scattate; i metadati si sincronizzano su Firestore Spark).

final class ReceiptImageProvider
    extends $FunctionalProvider<AsyncValue<File?>, File?, FutureOr<File?>>
    with $FutureModifier<File?>, $FutureProvider<File?> {
  /// File locale della foto di uno scontrino (le foto restano sul dispositivo
  /// che le ha scattate; i metadati si sincronizzano su Firestore Spark).
  ReceiptImageProvider._({
    required ReceiptImageFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'receiptImageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$receiptImageHash();

  @override
  String toString() {
    return r'receiptImageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<File?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<File?> create(Ref ref) {
    final argument = this.argument as String;
    return receiptImage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReceiptImageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$receiptImageHash() => r'a0b5068a286dbf0b6fcbb8b8da70ddec78a51ed8';

/// File locale della foto di uno scontrino (le foto restano sul dispositivo
/// che le ha scattate; i metadati si sincronizzano su Firestore Spark).

final class ReceiptImageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<File?>, String> {
  ReceiptImageFamily._()
    : super(
        retry: null,
        name: r'receiptImageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// File locale della foto di uno scontrino (le foto restano sul dispositivo
  /// che le ha scattate; i metadati si sincronizzano su Firestore Spark).

  ReceiptImageProvider call(String receiptId) =>
      ReceiptImageProvider._(argument: receiptId, from: this);

  @override
  String toString() => r'receiptImageProvider';
}
