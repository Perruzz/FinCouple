import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/sheets.dart';
import '../../onboarding/application/onboarding_service.dart';

/// Nome nativo di una lingua supportata ("Italiano", "English").
String nativeLanguageName(Locale locale) =>
    locale.languageCode == L10n.english.languageCode ? 'English' : 'Italiano';

/// Etichetta della preferenza di lingua nella lingua attiva.
String appLanguageLabel(AppLocalizations l10n, AppLanguage language) =>
    switch (language) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.italian => 'Italiano',
      AppLanguage.english => 'English',
    };

/// Lingua dell'app: Sistema (lingua del telefono, con fallback italiano),
/// Italiano o Inglese. Il cambio è immediato e non perde la navigazione.
class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    AppLanguage language,
  ) async {
    unawaited(Haptics.selection());
    final before = L10n.locale;
    await ref.read(settingsControllerProvider.notifier).setLanguage(language);
    // I dati demo sono generati nella lingua del momento: in demo si
    // propone di ricrearli nella nuova lingua (dati reali mai toccati).
    final changed = ref.read(appLocaleProvider) != before;
    if (!changed || !context.mounted) return;
    if (!ref.read(sessionControllerProvider).isDemo) return;
    // Un frame per ridisegnare l'app nella nuova lingua prima del dialogo.
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;
    final l10n = L10n.current;
    final ok = await confirmAction(
      context,
      title: l10n.languageDemoTitle,
      message: l10n.languageDemoMessage,
      confirmLabel: l10n.dataRegenerateDemo,
    );
    if (ok) await ref.read(onboardingServiceProvider).startDemo();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(
      settingsControllerProvider.select((s) => s.language),
    );
    final device = ref.watch(deviceLocaleProvider);
    final systemLocale = L10n.resolve(AppLanguage.system, device);
    final sample = DateTime(DateTime.now().year, 12, 3);

    Widget option(
      AppLanguage language, {
      required IconData icon,
      required String title,
      required String subtitle,
    }) {
      final isSelected = language == selected;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(
          onTap: () => _select(context, ref, language),
          border: Border.all(
            color: isSelected ? context.colors.primary : Colors.transparent,
            width: 2,
          ),
          child: Row(
            children: [
              IconBadge(icon: icon, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleSmall),
                    Text(subtitle, style: context.text.bodySmall),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isSelected
                    ? Icon(
                        AppIcons.checkCircle,
                        key: const ValueKey('on'),
                        color: context.colors.primary,
                      )
                    : const SizedBox(key: ValueKey('off'), width: 24),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.languageTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          option(
            AppLanguage.system,
            icon: AppIcons.phone,
            title: l10n.languageSystem,
            subtitle: l10n.languageSystemHint(
              nativeLanguageName(systemLocale),
            ),
          ),
          option(
            AppLanguage.italian,
            icon: AppIcons.translate,
            title: 'Italiano',
            subtitle: l10n.languageItalianHint,
          ),
          option(
            AppLanguage.english,
            icon: AppIcons.translate,
            title: 'English',
            subtitle: l10n.languageEnglishHint,
          ),
          const SizedBox(height: 6),
          SectionHeader(l10n.languageFormats),
          AppCard(
            child: Column(
              children: [
                InfoRow(
                  icon: AppIcons.coins,
                  label: l10n.languageFormatAmount,
                  value: Text(Money.format(125050)),
                ),
                InfoRow(
                  icon: AppIcons.calendar,
                  label: l10n.languageFormatDate,
                  value: Text(Dates.dayYear(sample)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(l10n.languageNote, style: context.text.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// Selettore rapido della lingua (es. dalla schermata di benvenuto, prima
/// che esistano le Impostazioni).
Future<void> showLanguagePicker(BuildContext context) {
  return showAppSheet<void>(
    context,
    builder: (_) => const _LanguagePickerSheet(),
  );
}

class _LanguagePickerSheet extends ConsumerWidget {
  const _LanguagePickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(
      settingsControllerProvider.select((s) => s.language),
    );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(title: l10n.languageTitle),
          for (final language in AppLanguage.values)
            ListTile(
              leading: Icon(
                language == AppLanguage.system
                    ? AppIcons.phone
                    : AppIcons.translate,
              ),
              title: Text(appLanguageLabel(l10n, language)),
              trailing: language == selected
                  ? Icon(AppIcons.checkCircle, color: context.colors.primary)
                  : null,
              onTap: () async {
                unawaited(Haptics.selection());
                await ref
                    .read(settingsControllerProvider.notifier)
                    .setLanguage(language);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
