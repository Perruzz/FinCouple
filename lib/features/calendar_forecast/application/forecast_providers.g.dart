// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forecast_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(forecastEngine)
final forecastEngineProvider = ForecastEngineProvider._();

final class ForecastEngineProvider
    extends
        $FunctionalProvider<ForecastEngine?, ForecastEngine?, ForecastEngine?>
    with $Provider<ForecastEngine?> {
  ForecastEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'forecastEngineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$forecastEngineHash();

  @$internal
  @override
  $ProviderElement<ForecastEngine?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ForecastEngine? create(Ref ref) {
    return forecastEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ForecastEngine? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ForecastEngine?>(value),
    );
  }
}

String _$forecastEngineHash() => r'd375a6b63e51b8bca71fbb3fa40ac7dff1472570';

/// Indicatori "Liquidità reale disponibile" (io, partner, cointestato).

@ProviderFor(liquidityIndicators)
final liquidityIndicatorsProvider = LiquidityIndicatorsProvider._();

/// Indicatori "Liquidità reale disponibile" (io, partner, cointestato).

final class LiquidityIndicatorsProvider
    extends
        $FunctionalProvider<
          List<LiquidityIndicator>,
          List<LiquidityIndicator>,
          List<LiquidityIndicator>
        >
    with $Provider<List<LiquidityIndicator>> {
  /// Indicatori "Liquidità reale disponibile" (io, partner, cointestato).
  LiquidityIndicatorsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liquidityIndicatorsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liquidityIndicatorsHash();

  @$internal
  @override
  $ProviderElement<List<LiquidityIndicator>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<LiquidityIndicator> create(Ref ref) {
    return liquidityIndicators(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LiquidityIndicator> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LiquidityIndicator>>(value),
    );
  }
}

String _$liquidityIndicatorsHash() =>
    r'93dd316cc996c94d745f6d757a018377d1e71d15';

/// Eventi del calendario raggruppati per giorno per il mese visibile
/// (con una settimana di margine per le celle dei mesi adiacenti).

@ProviderFor(calendarEvents)
final calendarEventsProvider = CalendarEventsFamily._();

/// Eventi del calendario raggruppati per giorno per il mese visibile
/// (con una settimana di margine per le celle dei mesi adiacenti).

final class CalendarEventsProvider
    extends
        $FunctionalProvider<
          Map<DateTime, List<CalendarEvent>>,
          Map<DateTime, List<CalendarEvent>>,
          Map<DateTime, List<CalendarEvent>>
        >
    with $Provider<Map<DateTime, List<CalendarEvent>>> {
  /// Eventi del calendario raggruppati per giorno per il mese visibile
  /// (con una settimana di margine per le celle dei mesi adiacenti).
  CalendarEventsProvider._({
    required CalendarEventsFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'calendarEventsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calendarEventsHash();

  @override
  String toString() {
    return r'calendarEventsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Map<DateTime, List<CalendarEvent>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<DateTime, List<CalendarEvent>> create(Ref ref) {
    final argument = this.argument as DateTime;
    return calendarEvents(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<DateTime, List<CalendarEvent>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<DateTime, List<CalendarEvent>>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarEventsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calendarEventsHash() => r'518d4e38e40b7fc7a67d9f3d1d35ec4ce6dc8564';

/// Eventi del calendario raggruppati per giorno per il mese visibile
/// (con una settimana di margine per le celle dei mesi adiacenti).

final class CalendarEventsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Map<DateTime, List<CalendarEvent>>,
          DateTime
        > {
  CalendarEventsFamily._()
    : super(
        retry: null,
        name: r'calendarEventsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Eventi del calendario raggruppati per giorno per il mese visibile
  /// (con una settimana di margine per le celle dei mesi adiacenti).

  CalendarEventsProvider call(DateTime month) =>
      CalendarEventsProvider._(argument: month, from: this);

  @override
  String toString() => r'calendarEventsProvider';
}

/// Prossimi eventi per la timeline (90 giorni).

@ProviderFor(upcomingEvents)
final upcomingEventsProvider = UpcomingEventsFamily._();

/// Prossimi eventi per la timeline (90 giorni).

final class UpcomingEventsProvider
    extends
        $FunctionalProvider<
          List<CalendarEvent>,
          List<CalendarEvent>,
          List<CalendarEvent>
        >
    with $Provider<List<CalendarEvent>> {
  /// Prossimi eventi per la timeline (90 giorni).
  UpcomingEventsProvider._({
    required UpcomingEventsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'upcomingEventsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$upcomingEventsHash();

  @override
  String toString() {
    return r'upcomingEventsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<CalendarEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<CalendarEvent> create(Ref ref) {
    final argument = this.argument as int;
    return upcomingEvents(ref, days: argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<CalendarEvent> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<CalendarEvent>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UpcomingEventsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$upcomingEventsHash() => r'9234ea49ec97cfb001aea05dddf5927b9df12194';

/// Prossimi eventi per la timeline (90 giorni).

final class UpcomingEventsFamily extends $Family
    with $FunctionalFamilyOverride<List<CalendarEvent>, int> {
  UpcomingEventsFamily._()
    : super(
        retry: null,
        name: r'upcomingEventsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Prossimi eventi per la timeline (90 giorni).

  UpcomingEventsProvider call({int days = 90}) =>
      UpcomingEventsProvider._(argument: days, from: this);

  @override
  String toString() => r'upcomingEventsProvider';
}

@ProviderFor(liquidityProjection)
final liquidityProjectionProvider = LiquidityProjectionFamily._();

final class LiquidityProjectionProvider
    extends
        $FunctionalProvider<
          List<ProjectionPoint>,
          List<ProjectionPoint>,
          List<ProjectionPoint>
        >
    with $Provider<List<ProjectionPoint>> {
  LiquidityProjectionProvider._({
    required LiquidityProjectionFamily super.from,
    required (LiquidityScopeKind, {int days}) super.argument,
  }) : super(
         retry: null,
         name: r'liquidityProjectionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liquidityProjectionHash();

  @override
  String toString() {
    return r'liquidityProjectionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<ProjectionPoint>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ProjectionPoint> create(Ref ref) {
    final argument = this.argument as (LiquidityScopeKind, {int days});
    return liquidityProjection(ref, argument.$1, days: argument.days);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ProjectionPoint> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ProjectionPoint>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiquidityProjectionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liquidityProjectionHash() =>
    r'8cb85252d113585390dec9526feab7d7b7b31381';

final class LiquidityProjectionFamily extends $Family
    with
        $FunctionalFamilyOverride<
          List<ProjectionPoint>,
          (LiquidityScopeKind, {int days})
        > {
  LiquidityProjectionFamily._()
    : super(
        retry: null,
        name: r'liquidityProjectionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LiquidityProjectionProvider call(LiquidityScopeKind kind, {int days = 60}) =>
      LiquidityProjectionProvider._(argument: (kind, days: days), from: this);

  @override
  String toString() => r'liquidityProjectionProvider';
}
