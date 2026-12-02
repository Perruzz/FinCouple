// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(monthlyReport)
final monthlyReportProvider = MonthlyReportFamily._();

final class MonthlyReportProvider
    extends $FunctionalProvider<MonthlyReport?, MonthlyReport?, MonthlyReport?>
    with $Provider<MonthlyReport?> {
  MonthlyReportProvider._({
    required MonthlyReportFamily super.from,
    required (DateTime, BudgetScope) super.argument,
  }) : super(
         retry: null,
         name: r'monthlyReportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyReportHash();

  @override
  String toString() {
    return r'monthlyReportProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<MonthlyReport?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MonthlyReport? create(Ref ref) {
    final argument = this.argument as (DateTime, BudgetScope);
    return monthlyReport(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MonthlyReport? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MonthlyReport?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyReportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyReportHash() => r'809e04e9d39fce021d2529bfd695ba4aebcc02bf';

final class MonthlyReportFamily extends $Family
    with $FunctionalFamilyOverride<MonthlyReport?, (DateTime, BudgetScope)> {
  MonthlyReportFamily._()
    : super(
        retry: null,
        name: r'monthlyReportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyReportProvider call(DateTime month, BudgetScope scope) =>
      MonthlyReportProvider._(argument: (month, scope), from: this);

  @override
  String toString() => r'monthlyReportProvider';
}

@ProviderFor(monthTrend)
final monthTrendProvider = MonthTrendFamily._();

final class MonthTrendProvider
    extends
        $FunctionalProvider<
          List<MonthTrend>,
          List<MonthTrend>,
          List<MonthTrend>
        >
    with $Provider<List<MonthTrend>> {
  MonthTrendProvider._({
    required MonthTrendFamily super.from,
    required (DateTime, BudgetScope) super.argument,
  }) : super(
         retry: null,
         name: r'monthTrendProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthTrendHash();

  @override
  String toString() {
    return r'monthTrendProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<MonthTrend>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<MonthTrend> create(Ref ref) {
    final argument = this.argument as (DateTime, BudgetScope);
    return monthTrend(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<MonthTrend> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<MonthTrend>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MonthTrendProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthTrendHash() => r'b70052cbe0c5ac663ab1b0f0281655d18359b2c2';

final class MonthTrendFamily extends $Family
    with $FunctionalFamilyOverride<List<MonthTrend>, (DateTime, BudgetScope)> {
  MonthTrendFamily._()
    : super(
        retry: null,
        name: r'monthTrendProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthTrendProvider call(DateTime month, BudgetScope scope) =>
      MonthTrendProvider._(argument: (month, scope), from: this);

  @override
  String toString() => r'monthTrendProvider';
}

@ProviderFor(macroareaDeltas)
final macroareaDeltasProvider = MacroareaDeltasFamily._();

final class MacroareaDeltasProvider
    extends
        $FunctionalProvider<
          List<MacroareaDelta>,
          List<MacroareaDelta>,
          List<MacroareaDelta>
        >
    with $Provider<List<MacroareaDelta>> {
  MacroareaDeltasProvider._({
    required MacroareaDeltasFamily super.from,
    required (DateTime, BudgetScope) super.argument,
  }) : super(
         retry: null,
         name: r'macroareaDeltasProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$macroareaDeltasHash();

  @override
  String toString() {
    return r'macroareaDeltasProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<MacroareaDelta>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<MacroareaDelta> create(Ref ref) {
    final argument = this.argument as (DateTime, BudgetScope);
    return macroareaDeltas(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<MacroareaDelta> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<MacroareaDelta>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MacroareaDeltasProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$macroareaDeltasHash() => r'0305e102e7ff36f07c0adcaa541601ef22700f42';

final class MacroareaDeltasFamily extends $Family
    with
        $FunctionalFamilyOverride<
          List<MacroareaDelta>,
          (DateTime, BudgetScope)
        > {
  MacroareaDeltasFamily._()
    : super(
        retry: null,
        name: r'macroareaDeltasProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MacroareaDeltasProvider call(DateTime month, BudgetScope scope) =>
      MacroareaDeltasProvider._(argument: (month, scope), from: this);

  @override
  String toString() => r'macroareaDeltasProvider';
}

@ProviderFor(netWorthHistory)
final netWorthHistoryProvider = NetWorthHistoryFamily._();

final class NetWorthHistoryProvider
    extends
        $FunctionalProvider<
          List<NetWorthPoint>,
          List<NetWorthPoint>,
          List<NetWorthPoint>
        >
    with $Provider<List<NetWorthPoint>> {
  NetWorthHistoryProvider._({
    required NetWorthHistoryFamily super.from,
    required BudgetScope super.argument,
  }) : super(
         retry: null,
         name: r'netWorthHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$netWorthHistoryHash();

  @override
  String toString() {
    return r'netWorthHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<NetWorthPoint>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<NetWorthPoint> create(Ref ref) {
    final argument = this.argument as BudgetScope;
    return netWorthHistory(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<NetWorthPoint> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<NetWorthPoint>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NetWorthHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$netWorthHistoryHash() => r'685d0adbe4b18cf84be2712d4460b91a36ea0bc7';

final class NetWorthHistoryFamily extends $Family
    with $FunctionalFamilyOverride<List<NetWorthPoint>, BudgetScope> {
  NetWorthHistoryFamily._()
    : super(
        retry: null,
        name: r'netWorthHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NetWorthHistoryProvider call(BudgetScope scope) =>
      NetWorthHistoryProvider._(argument: scope, from: this);

  @override
  String toString() => r'netWorthHistoryProvider';
}

/// Mese selezionato nella schermata Analisi.

@ProviderFor(AnalyticsMonth)
final analyticsMonthProvider = AnalyticsMonthProvider._();

/// Mese selezionato nella schermata Analisi.
final class AnalyticsMonthProvider
    extends $NotifierProvider<AnalyticsMonth, DateTime> {
  /// Mese selezionato nella schermata Analisi.
  AnalyticsMonthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyticsMonthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyticsMonthHash();

  @$internal
  @override
  AnalyticsMonth create() => AnalyticsMonth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$analyticsMonthHash() => r'acdb600d794b973782d3859b3c62c96788053cb1';

/// Mese selezionato nella schermata Analisi.

abstract class _$AnalyticsMonth extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
