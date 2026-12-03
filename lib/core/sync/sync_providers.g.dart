// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Utente Firebase corrente (null se non autenticato o Firebase non
/// configurato in questa build).

@ProviderFor(cloudUser)
final cloudUserProvider = CloudUserProvider._();

/// Utente Firebase corrente (null se non autenticato o Firebase non
/// configurato in questa build).

final class CloudUserProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  /// Utente Firebase corrente (null se non autenticato o Firebase non
  /// configurato in questa build).
  CloudUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cloudUserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cloudUserHash();

  @$internal
  @override
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return cloudUser(ref);
  }
}

String _$cloudUserHash() => r'4b38f0411df53d91d5d25bc2898a736cc3f21859';

/// Avvia e gestisce il SyncEngine quando la sessione è in modalità cloud.

@ProviderFor(SyncController)
final syncControllerProvider = SyncControllerProvider._();

/// Avvia e gestisce il SyncEngine quando la sessione è in modalità cloud.
final class SyncControllerProvider
    extends $NotifierProvider<SyncController, SyncStatus> {
  /// Avvia e gestisce il SyncEngine quando la sessione è in modalità cloud.
  SyncControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncControllerHash();

  @$internal
  @override
  SyncController create() => SyncController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncStatus>(value),
    );
  }
}

String _$syncControllerHash() => r'ac2961234267730dc08479d956e955cc020026de';

/// Avvia e gestisce il SyncEngine quando la sessione è in modalità cloud.

abstract class _$SyncController extends $Notifier<SyncStatus> {
  SyncStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SyncStatus, SyncStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SyncStatus, SyncStatus>,
              SyncStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
