// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Blocco biometrico: scatta all'apertura a freddo e ogni volta che l'app
/// torna in primo piano dopo essere andata in background per almeno il
/// ritardo scelto nelle Impostazioni (di default subito).
///
/// Il prompt biometrico/PIN e i flussi esterni avviati dall'app (fotocamera,
/// ritaglio, condivisione, download) mettono a loro volta l'app in pausa:
/// durante [authenticate] e [suspendWhile] il ciclo di vita viene ignorato,
/// così non si innescano blocchi a catena.

@ProviderFor(AppLock)
final appLockProvider = AppLockProvider._();

/// Blocco biometrico: scatta all'apertura a freddo e ogni volta che l'app
/// torna in primo piano dopo essere andata in background per almeno il
/// ritardo scelto nelle Impostazioni (di default subito).
///
/// Il prompt biometrico/PIN e i flussi esterni avviati dall'app (fotocamera,
/// ritaglio, condivisione, download) mettono a loro volta l'app in pausa:
/// durante [authenticate] e [suspendWhile] il ciclo di vita viene ignorato,
/// così non si innescano blocchi a catena.
final class AppLockProvider extends $NotifierProvider<AppLock, LockState> {
  /// Blocco biometrico: scatta all'apertura a freddo e ogni volta che l'app
  /// torna in primo piano dopo essere andata in background per almeno il
  /// ritardo scelto nelle Impostazioni (di default subito).
  ///
  /// Il prompt biometrico/PIN e i flussi esterni avviati dall'app (fotocamera,
  /// ritaglio, condivisione, download) mettono a loro volta l'app in pausa:
  /// durante [authenticate] e [suspendWhile] il ciclo di vita viene ignorato,
  /// così non si innescano blocchi a catena.
  AppLockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockHash();

  @$internal
  @override
  AppLock create() => AppLock();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LockState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LockState>(value),
    );
  }
}

String _$appLockHash() => r'75b4223e7633742239ea622a795e0811ae066a92';

/// Blocco biometrico: scatta all'apertura a freddo e ogni volta che l'app
/// torna in primo piano dopo essere andata in background per almeno il
/// ritardo scelto nelle Impostazioni (di default subito).
///
/// Il prompt biometrico/PIN e i flussi esterni avviati dall'app (fotocamera,
/// ritaglio, condivisione, download) mettono a loro volta l'app in pausa:
/// durante [authenticate] e [suspendWhile] il ciclo di vita viene ignorato,
/// così non si innescano blocchi a catena.

abstract class _$AppLock extends $Notifier<LockState> {
  LockState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LockState, LockState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LockState, LockState>,
              LockState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
