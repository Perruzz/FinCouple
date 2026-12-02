// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reverse budgeting per un ambito (io / partner / coppia).

@ProviderFor(budget)
final budgetProvider = BudgetFamily._();

/// Reverse budgeting per un ambito (io / partner / coppia).

final class BudgetProvider
    extends
        $FunctionalProvider<
          BudgetBreakdown?,
          BudgetBreakdown?,
          BudgetBreakdown?
        >
    with $Provider<BudgetBreakdown?> {
  /// Reverse budgeting per un ambito (io / partner / coppia).
  BudgetProvider._({
    required BudgetFamily super.from,
    required BudgetScope super.argument,
  }) : super(
         retry: null,
         name: r'budgetProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$budgetHash();

  @override
  String toString() {
    return r'budgetProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<BudgetBreakdown?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BudgetBreakdown? create(Ref ref) {
    final argument = this.argument as BudgetScope;
    return budget(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetBreakdown? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetBreakdown?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$budgetHash() => r'ef3ae1a60ba3376650be227da53db062e8b5bfcf';

/// Reverse budgeting per un ambito (io / partner / coppia).

final class BudgetFamily extends $Family
    with $FunctionalFamilyOverride<BudgetBreakdown?, BudgetScope> {
  BudgetFamily._()
    : super(
        retry: null,
        name: r'budgetProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reverse budgeting per un ambito (io / partner / coppia).

  BudgetProvider call(BudgetScope scope) =>
      BudgetProvider._(argument: scope, from: this);

  @override
  String toString() => r'budgetProvider';
}

/// Ambito selezionato nelle card di budget (condiviso tra Home e Obiettivi).

@ProviderFor(SelectedBudgetScope)
final selectedBudgetScopeProvider = SelectedBudgetScopeProvider._();

/// Ambito selezionato nelle card di budget (condiviso tra Home e Obiettivi).
final class SelectedBudgetScopeProvider
    extends $NotifierProvider<SelectedBudgetScope, BudgetScope> {
  /// Ambito selezionato nelle card di budget (condiviso tra Home e Obiettivi).
  SelectedBudgetScopeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedBudgetScopeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedBudgetScopeHash();

  @$internal
  @override
  SelectedBudgetScope create() => SelectedBudgetScope();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetScope value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetScope>(value),
    );
  }
}

String _$selectedBudgetScopeHash() =>
    r'dbf40d1a092019e5a12f1374ec1ba12a09f941cc';

/// Ambito selezionato nelle card di budget (condiviso tra Home e Obiettivi).

abstract class _$SelectedBudgetScope extends $Notifier<BudgetScope> {
  BudgetScope build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BudgetScope, BudgetScope>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BudgetScope, BudgetScope>,
              BudgetScope,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
