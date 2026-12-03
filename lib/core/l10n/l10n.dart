import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

/// Lingua scelta nelle Impostazioni.
///
/// [system] segue la lingua del dispositivo: inglese se il telefono è in
/// inglese, altrimenti italiano (anche per lingue non supportate).
enum AppLanguage {
  system('system'),
  italian('it'),
  english('en');

  const AppLanguage(this.storageKey);

  /// Valore salvato nelle preferenze locali.
  final String storageKey;

  static AppLanguage fromStorage(String? raw) => AppLanguage.values.firstWhere(
    (l) => l.storageKey == raw,
    orElse: () => AppLanguage.system,
  );
}

/// Lingua attiva dell'app.
///
/// I widget leggono i testi con `context.l10n` (e si ricostruiscono quando
/// la lingua cambia); il codice senza `BuildContext` — motori di calcolo,
/// etichette degli enum, export, notifiche, isolate in background — usa
/// [L10n.current], aggiornato da [L10n.apply] insieme ai formati di date e
/// importi (`Intl.defaultLocale`).
abstract final class L10n {
  /// Preferenza salvata (SharedPreferences), letta anche dall'isolate dei
  /// controlli in background.
  static const preferenceKey = 'settings.language';

  static const italian = Locale('it');
  static const english = Locale('en');

  /// Lingue supportate: l'italiano è la prima, quindi anche il fallback.
  static const supportedLocales = [italian, english];

  /// Delegate dei testi dell'app e dei widget Material/Cupertino.
  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  static Locale _locale = italian;
  static AppLocalizations _current = lookupAppLocalizations(italian);

  /// Lingua attiva (`it` o `en`).
  static Locale get locale => _locale;

  /// Testi nella lingua attiva, per il codice senza `BuildContext`.
  static AppLocalizations get current => _current;

  static bool get isEnglish => _locale.languageCode == english.languageCode;

  /// Locale `intl` per date e numeri (`it_IT` / `en_US`).
  static String get intlLocale => isEnglish ? 'en_US' : 'it_IT';

  /// Lingua effettiva per una preferenza: in modalità [AppLanguage.system]
  /// usa la lingua principale del dispositivo, con fallback sull'italiano
  /// se non è né inglese né italiano.
  static Locale resolve(AppLanguage language, [Locale? deviceLocale]) =>
      switch (language) {
        AppLanguage.italian => italian,
        AppLanguage.english => english,
        AppLanguage.system => _supported(
          deviceLocale ?? PlatformDispatcher.instance.locale,
        ),
      };

  static Locale _supported(Locale device) =>
      device.languageCode == english.languageCode ? english : italian;

  /// Applica [locale] a testi, `Intl` e formati. Restituisce `true` se la
  /// lingua è cambiata.
  static bool apply(Locale locale) {
    final next = _supported(locale);
    final changed = next != _locale;
    _locale = next;
    _current = lookupAppLocalizations(next);
    Intl.defaultLocale = intlLocale;
    return changed;
  }
}

extension L10nContext on BuildContext {
  /// Testi localizzati; il widget si ricostruisce al cambio di lingua.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
