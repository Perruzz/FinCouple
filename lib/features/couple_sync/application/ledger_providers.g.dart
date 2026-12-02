// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saldo dare/avere tra i partner ("Chi deve cosa").

@ProviderFor(ledger)
final ledgerProvider = LedgerProvider._();

/// Saldo dare/avere tra i partner ("Chi deve cosa").

final class LedgerProvider
    extends $FunctionalProvider<LedgerSummary?, LedgerSummary?, LedgerSummary?>
    with $Provider<LedgerSummary?> {
  /// Saldo dare/avere tra i partner ("Chi deve cosa").
  LedgerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ledgerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ledgerHash();

  @$internal
  @override
  $ProviderElement<LedgerSummary?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LedgerSummary? create(Ref ref) {
    return ledger(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LedgerSummary? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LedgerSummary?>(value),
    );
  }
}

String _$ledgerHash() => r'88a59392dfcb77028c3a616583f236aae84bf367';
