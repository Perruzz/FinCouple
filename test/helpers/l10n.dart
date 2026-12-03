import 'package:fincouple/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Preferenze iniziali che fissano la lingua dell'app (i test girano con la
/// lingua di sistema `en_US`).
Map<String, Object> languagePrefs([AppLanguage language = AppLanguage.italian]) =>
    {L10n.preferenceKey: language.storageKey};

/// Applica la lingua a [L10n] (testi senza `BuildContext`, date, importi).
void useLanguage(Locale locale) => L10n.apply(locale);

/// `MaterialApp` di test con i delegate di localizzazione dell'app.
Widget localizedApp({
  required Widget home,
  Locale locale = L10n.italian,
  ThemeData? theme,
}) {
  L10n.apply(locale);
  return MaterialApp(
    theme: theme,
    locale: locale,
    supportedLocales: L10n.supportedLocales,
    localizationsDelegates: L10n.localizationsDelegates,
    home: home,
  );
}
