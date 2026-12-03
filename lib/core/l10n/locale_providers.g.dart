// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lingua principale del dispositivo, aggiornata quando l'utente la cambia
/// nelle impostazioni di sistema (`didChangeLocales`).

@ProviderFor(DeviceLocale)
final deviceLocaleProvider = DeviceLocaleProvider._();

/// Lingua principale del dispositivo, aggiornata quando l'utente la cambia
/// nelle impostazioni di sistema (`didChangeLocales`).
final class DeviceLocaleProvider
    extends $NotifierProvider<DeviceLocale, Locale> {
  /// Lingua principale del dispositivo, aggiornata quando l'utente la cambia
  /// nelle impostazioni di sistema (`didChangeLocales`).
  DeviceLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLocaleHash();

  @$internal
  @override
  DeviceLocale create() => DeviceLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$deviceLocaleHash() => r'6ba5bbe9ad9580793b90989d95f3e3001bcd53cf';

/// Lingua principale del dispositivo, aggiornata quando l'utente la cambia
/// nelle impostazioni di sistema (`didChangeLocales`).

abstract class _$DeviceLocale extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Lingua effettiva dell'app (preferenza + lingua del dispositivo).
///
/// Applica la lingua a [L10n] prima di restituirla, così i provider che
/// generano testi (promemoria, previsioni, export) e che dipendono da
/// questo provider si ricalcolano già nella nuova lingua.

@ProviderFor(appLocale)
final appLocaleProvider = AppLocaleProvider._();

/// Lingua effettiva dell'app (preferenza + lingua del dispositivo).
///
/// Applica la lingua a [L10n] prima di restituirla, così i provider che
/// generano testi (promemoria, previsioni, export) e che dipendono da
/// questo provider si ricalcolano già nella nuova lingua.

final class AppLocaleProvider
    extends $FunctionalProvider<Locale, Locale, Locale>
    with $Provider<Locale> {
  /// Lingua effettiva dell'app (preferenza + lingua del dispositivo).
  ///
  /// Applica la lingua a [L10n] prima di restituirla, così i provider che
  /// generano testi (promemoria, previsioni, export) e che dipendono da
  /// questo provider si ricalcolano già nella nuova lingua.
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  $ProviderElement<Locale> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Locale create(Ref ref) {
    return appLocale(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$appLocaleHash() => r'8870626f6abcb7b77c990aed0ee60bbc889f4f1f';
