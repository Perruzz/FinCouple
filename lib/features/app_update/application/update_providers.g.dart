// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Servizio di controllo degli aggiornamenti (versione da package_info_plus).

@ProviderFor(updateCheckerService)
final updateCheckerServiceProvider = UpdateCheckerServiceProvider._();

/// Servizio di controllo degli aggiornamenti (versione da package_info_plus).

final class UpdateCheckerServiceProvider
    extends
        $FunctionalProvider<
          AsyncValue<UpdateCheckerService>,
          UpdateCheckerService,
          FutureOr<UpdateCheckerService>
        >
    with
        $FutureModifier<UpdateCheckerService>,
        $FutureProvider<UpdateCheckerService> {
  /// Servizio di controllo degli aggiornamenti (versione da package_info_plus).
  UpdateCheckerServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateCheckerServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateCheckerServiceHash();

  @$internal
  @override
  $FutureProviderElement<UpdateCheckerService> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<UpdateCheckerService> create(Ref ref) {
    return updateCheckerService(ref);
  }
}

String _$updateCheckerServiceHash() =>
    r'966b3f0ee5d91bf8adaf68c4b2a4bddb44a3ac18';

@ProviderFor(updateAlert)
final updateAlertProvider = UpdateAlertProvider._();

final class UpdateAlertProvider
    extends $FunctionalProvider<UpdateAlert, UpdateAlert, UpdateAlert>
    with $Provider<UpdateAlert> {
  UpdateAlertProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateAlertProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateAlertHash();

  @$internal
  @override
  $ProviderElement<UpdateAlert> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UpdateAlert create(Ref ref) {
    return updateAlert(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateAlert value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateAlert>(value),
    );
  }
}

String _$updateAlertHash() => r'b13e2bc2ab6e694d5521edff74f8271bb31390f3';

/// Orchestra i controlli: manuale (Impostazioni), all'avvio e al ritorno in
/// primo piano se sono passate 24 ore, con notifica una sola volta per tag.

@ProviderFor(UpdateController)
final updateControllerProvider = UpdateControllerProvider._();

/// Orchestra i controlli: manuale (Impostazioni), all'avvio e al ritorno in
/// primo piano se sono passate 24 ore, con notifica una sola volta per tag.
final class UpdateControllerProvider
    extends $NotifierProvider<UpdateController, UpdateState> {
  /// Orchestra i controlli: manuale (Impostazioni), all'avvio e al ritorno in
  /// primo piano se sono passate 24 ore, con notifica una sola volta per tag.
  UpdateControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateControllerHash();

  @$internal
  @override
  UpdateController create() => UpdateController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateState>(value),
    );
  }
}

String _$updateControllerHash() => r'04fe5f017ccc17a85d74295de623e82a76cb46da';

/// Orchestra i controlli: manuale (Impostazioni), all'avvio e al ritorno in
/// primo piano se sono passate 24 ore, con notifica una sola volta per tag.

abstract class _$UpdateController extends $Notifier<UpdateState> {
  UpdateState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<UpdateState, UpdateState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UpdateState, UpdateState>,
              UpdateState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
