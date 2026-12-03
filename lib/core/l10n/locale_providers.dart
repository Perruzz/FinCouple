import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/core_providers.dart';
import 'l10n.dart';

part 'locale_providers.g.dart';

/// Lingua principale del dispositivo, aggiornata quando l'utente la cambia
/// nelle impostazioni di sistema (`didChangeLocales`).
@Riverpod(keepAlive: true)
class DeviceLocale extends _$DeviceLocale {
  @override
  Locale build() => PlatformDispatcher.instance.locale;

  void update(Locale locale) {
    if (locale != state) state = locale;
  }
}

/// Lingua effettiva dell'app (preferenza + lingua del dispositivo).
///
/// Applica la lingua a [L10n] prima di restituirla, così i provider che
/// generano testi (promemoria, previsioni, export) e che dipendono da
/// questo provider si ricalcolano già nella nuova lingua.
@Riverpod(keepAlive: true)
Locale appLocale(Ref ref) {
  final language = ref.watch(
    settingsControllerProvider.select((s) => s.language),
  );
  final locale = L10n.resolve(language, ref.watch(deviceLocaleProvider));
  L10n.apply(locale);
  return locale;
}
