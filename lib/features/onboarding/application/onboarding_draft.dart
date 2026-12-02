import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'onboarding_service.dart';

part 'onboarding_draft.g.dart';

/// Bozza dell'onboarding condivisa tra pairing e wizard.
@Riverpod(keepAlive: true)
class OnboardingDraftHolder extends _$OnboardingDraftHolder {
  @override
  OnboardingDraft build() => OnboardingDraft();

  /// Ricomincia da zero (es. dopo un reset).
  void reset() => state = OnboardingDraft();

  /// Notifica le modifiche fatte sull'oggetto mutabile.
  void touch() => ref.notifyListeners();
}
