// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salary_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(salaryService)
final salaryServiceProvider = SalaryServiceProvider._();

final class SalaryServiceProvider
    extends $FunctionalProvider<SalaryService, SalaryService, SalaryService>
    with $Provider<SalaryService> {
  SalaryServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'salaryServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$salaryServiceHash();

  @$internal
  @override
  $ProviderElement<SalaryService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SalaryService create(Ref ref) {
    return salaryService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SalaryService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SalaryService>(value),
    );
  }
}

String _$salaryServiceHash() => r'2cdf3dee4f967e2faa1c9a78ea17584d2a2ac493';

/// Stipendi rimandati con "Più tardi": tornano il giorno dopo.

@ProviderFor(SalarySnooze)
final salarySnoozeProvider = SalarySnoozeProvider._();

/// Stipendi rimandati con "Più tardi": tornano il giorno dopo.
final class SalarySnoozeProvider
    extends $NotifierProvider<SalarySnooze, Set<String>> {
  /// Stipendi rimandati con "Più tardi": tornano il giorno dopo.
  SalarySnoozeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'salarySnoozeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$salarySnoozeHash();

  @$internal
  @override
  SalarySnooze create() => SalarySnooze();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$salarySnoozeHash() => r'88568c686eb6e07608ebe5dd4c9f7c9dab118ee2';

/// Stipendi rimandati con "Più tardi": tornano il giorno dopo.

abstract class _$SalarySnooze extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Stipendi da confermare mostrati in cima alla Home.

@ProviderFor(pendingSalaries)
final pendingSalariesProvider = PendingSalariesProvider._();

/// Stipendi da confermare mostrati in cima alla Home.

final class PendingSalariesProvider
    extends
        $FunctionalProvider<
          List<SalaryOccurrence>,
          List<SalaryOccurrence>,
          List<SalaryOccurrence>
        >
    with $Provider<List<SalaryOccurrence>> {
  /// Stipendi da confermare mostrati in cima alla Home.
  PendingSalariesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingSalariesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingSalariesHash();

  @$internal
  @override
  $ProviderElement<List<SalaryOccurrence>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SalaryOccurrence> create(Ref ref) {
    return pendingSalaries(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SalaryOccurrence> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SalaryOccurrence>>(value),
    );
  }
}

String _$pendingSalariesHash() => r'8c194b04f8bfd631bdcdaaeda1b56b4b169b50c5';
