// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'portfolio_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(portfolioService)
final portfolioServiceProvider = PortfolioServiceProvider._();

final class PortfolioServiceProvider
    extends
        $FunctionalProvider<
          PortfolioService,
          PortfolioService,
          PortfolioService
        >
    with $Provider<PortfolioService> {
  PortfolioServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'portfolioServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$portfolioServiceHash();

  @$internal
  @override
  $ProviderElement<PortfolioService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PortfolioService create(Ref ref) {
    return portfolioService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PortfolioService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PortfolioService>(value),
    );
  }
}

String _$portfolioServiceHash() => r'b0c19389dee23a0c65a278faf4b20581dc0731c5';
