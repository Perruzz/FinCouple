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

/// Piano mensile di alimentazione del conto cointestato.

@ProviderFor(jointFunding)
final jointFundingProvider = JointFundingProvider._();

/// Piano mensile di alimentazione del conto cointestato.

final class JointFundingProvider
    extends
        $FunctionalProvider<
          JointFundingPlan?,
          JointFundingPlan?,
          JointFundingPlan?
        >
    with $Provider<JointFundingPlan?> {
  /// Piano mensile di alimentazione del conto cointestato.
  JointFundingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jointFundingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jointFundingHash();

  @$internal
  @override
  $ProviderElement<JointFundingPlan?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  JointFundingPlan? create(Ref ref) {
    return jointFunding(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JointFundingPlan? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JointFundingPlan?>(value),
    );
  }
}

String _$jointFundingHash() => r'770f1eadc6272141adce6ba8628ea15a776be734';
