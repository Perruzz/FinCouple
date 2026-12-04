import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/pastel_palette.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../onboarding/presentation/setup_wizard_screen.dart';

/// Aspetto: luminosità (Sistema / Chiaro / Scuro) e le 5 palette pastello,
/// applicate dal vivo con transizione animata.
class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.themeTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          const _Preview(),
          SectionHeader(l10n.themeBrightness),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(
                    l10n.themeModeSystem,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  icon: const Icon(AppIcons.autoMode),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(
                    l10n.themeModeLight,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  icon: const Icon(AppIcons.lightMode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(
                    l10n.themeModeDark,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  icon: const Icon(AppIcons.darkMode),
                ),
              ],
              selected: {settings.themeMode},
              showSelectedIcon: false,
              onSelectionChanged: (s) {
                Haptics.selection();
                controller.setThemeMode(s.first);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              switch (settings.themeMode) {
                ThemeMode.system => l10n.themeModeSystemHint,
                ThemeMode.light => l10n.themeModeLightHint,
                ThemeMode.dark => l10n.themeModeDarkHint,
              },
              style: context.text.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          SectionHeader(l10n.themePalette),
          for (final p in PastelPalette.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PaletteTile(
                palette: p,
                selected: settings.palette == p,
                onTap: () => controller.setPalette(p),
              ),
            ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.themeLivePreview, style: context.text.titleSmall),
          const SizedBox(height: 6),
          MoneyText(124050, style: context.text.headlineMedium, animate: false),
          const SizedBox(height: 10),
          AnimatedProgressBar(value: 0.62, color: context.colors.primary),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(l10n.commonMine, color: context.fin.partnerA),
              StatusPill(l10n.commonYours, color: context.fin.partnerB),
              StatusPill(l10n.commonOurs, color: context.fin.joint),
              FilledButton.tonal(
                onPressed: () {},
                child: Text(l10n.themePreviewAction),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                AppIcon(
                  AppIcons.duoCart,
                  size: 22,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.themePreviewMerchant)),
                MoneyText(
                  -4520,
                  showSign: true,
                  animate: false,
                  style: context.text.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
