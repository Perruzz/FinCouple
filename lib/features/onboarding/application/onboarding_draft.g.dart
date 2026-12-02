// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_draft.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bozza dell'onboarding condivisa tra pairing e wizard.

@ProviderFor(OnboardingDraftHolder)
final onboardingDraftHolderProvider = OnboardingDraftHolderProvider._();

/// Bozza dell'onboarding condivisa tra pairing e wizard.
final class OnboardingDraftHolderProvider
    extends $NotifierProvider<OnboardingDraftHolder, OnboardingDraft> {
  /// Bozza dell'onboarding condivisa tra pairing e wizard.
  OnboardingDraftHolderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingDraftHolderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingDraftHolderHash();

  @$internal
  @override
  OnboardingDraftHolder create() => OnboardingDraftHolder();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingDraft value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingDraft>(value),
    );
  }
}

String _$onboardingDraftHolderHash() =>
    r'6b8054447320a0d869e0f776b5620efa73e6bc76';

/// Bozza dell'onboarding condivisa tra pairing e wizard.

abstract class _$OnboardingDraftHolder extends $Notifier<OnboardingDraft> {
  OnboardingDraft build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<OnboardingDraft, OnboardingDraft>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OnboardingDraft, OnboardingDraft>,
              OnboardingDraft,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
