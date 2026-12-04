// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Client HTTP delle quotazioni (nei test viene sostituito da un finto).

@ProviderFor(marketHttpClient)
final marketHttpClientProvider = MarketHttpClientProvider._();

/// Client HTTP delle quotazioni (nei test viene sostituito da un finto).

final class MarketHttpClientProvider
    extends $FunctionalProvider<http.Client, http.Client, http.Client>
    with $Provider<http.Client> {
  /// Client HTTP delle quotazioni (nei test viene sostituito da un finto).
  MarketHttpClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketHttpClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketHttpClientHash();

  @$internal
  @override
  $ProviderElement<http.Client> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  http.Client create(Ref ref) {
    return marketHttpClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(http.Client value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<http.Client>(value),
    );
  }
}

String _$marketHttpClientHash() => r'f3faad8754ec84efecc0c859a2fd5c26116d7d55';

@ProviderFor(marketPriceService)
final marketPriceServiceProvider = MarketPriceServiceProvider._();

final class MarketPriceServiceProvider
    extends
        $FunctionalProvider<
          MarketPriceService,
          MarketPriceService,
          MarketPriceService
        >
    with $Provider<MarketPriceService> {
  MarketPriceServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketPriceServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketPriceServiceHash();

  @$internal
  @override
  $ProviderElement<MarketPriceService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MarketPriceService create(Ref ref) {
    return marketPriceService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarketPriceService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarketPriceService>(value),
    );
  }
}

String _$marketPriceServiceHash() =>
    r'1ac3153f7c693a6efa3bc790ca5388bb96c98859';

/// Aggiorna la cache delle quotazioni: all'apertura dell'app e del Conto
/// Titoli, con il pull-to-refresh e con un polling leggero mentre il
/// portafoglio è aperto. I prezzi restano in cache quando si è offline.

@ProviderFor(MarketQuotesController)
final marketQuotesControllerProvider = MarketQuotesControllerProvider._();

/// Aggiorna la cache delle quotazioni: all'apertura dell'app e del Conto
/// Titoli, con il pull-to-refresh e con un polling leggero mentre il
/// portafoglio è aperto. I prezzi restano in cache quando si è offline.
final class MarketQuotesControllerProvider
    extends $NotifierProvider<MarketQuotesController, MarketRefreshState> {
  /// Aggiorna la cache delle quotazioni: all'apertura dell'app e del Conto
  /// Titoli, con il pull-to-refresh e con un polling leggero mentre il
  /// portafoglio è aperto. I prezzi restano in cache quando si è offline.
  MarketQuotesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketQuotesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketQuotesControllerHash();

  @$internal
  @override
  MarketQuotesController create() => MarketQuotesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarketRefreshState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarketRefreshState>(value),
    );
  }
}

String _$marketQuotesControllerHash() =>
    r'6a243e948eb8592f54ab72c9a846b07c4a53670f';

/// Aggiorna la cache delle quotazioni: all'apertura dell'app e del Conto
/// Titoli, con il pull-to-refresh e con un polling leggero mentre il
/// portafoglio è aperto. I prezzi restano in cache quando si è offline.

abstract class _$MarketQuotesController extends $Notifier<MarketRefreshState> {
  MarketRefreshState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MarketRefreshState, MarketRefreshState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MarketRefreshState, MarketRefreshState>,
              MarketRefreshState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Ricerca degli strumenti per l'autocomplete (vuota sotto i 2 caratteri).

@ProviderFor(instrumentSearch)
final instrumentSearchProvider = InstrumentSearchFamily._();

/// Ricerca degli strumenti per l'autocomplete (vuota sotto i 2 caratteri).

final class InstrumentSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InstrumentSuggestion>>,
          List<InstrumentSuggestion>,
          FutureOr<List<InstrumentSuggestion>>
        >
    with
        $FutureModifier<List<InstrumentSuggestion>>,
        $FutureProvider<List<InstrumentSuggestion>> {
  /// Ricerca degli strumenti per l'autocomplete (vuota sotto i 2 caratteri).
  InstrumentSearchProvider._({
    required InstrumentSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'instrumentSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$instrumentSearchHash();

  @override
  String toString() {
    return r'instrumentSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<InstrumentSuggestion>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<InstrumentSuggestion>> create(Ref ref) {
    final argument = this.argument as String;
    return instrumentSearch(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InstrumentSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$instrumentSearchHash() => r'5c91f5ba82f969af2b82d72931481b5c55f0b92a';

/// Ricerca degli strumenti per l'autocomplete (vuota sotto i 2 caratteri).

final class InstrumentSearchFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<InstrumentSuggestion>>,
          String
        > {
  InstrumentSearchFamily._()
    : super(
        retry: null,
        name: r'instrumentSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Ricerca degli strumenti per l'autocomplete (vuota sotto i 2 caratteri).

  InstrumentSearchProvider call(String query) =>
      InstrumentSearchProvider._(argument: query, from: this);

  @override
  String toString() => r'instrumentSearchProvider';
}
