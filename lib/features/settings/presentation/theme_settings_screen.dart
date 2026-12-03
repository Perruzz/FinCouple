import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/pastel_palette.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../onboarding/presentation/setup_wizard_screen.dart';

/// Selettore live delle 5 palette pastello (Light Pastel / Soft Dark Pastel).
class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Tema pastello')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          const _Preview(),
          const SizedBox(height: 18),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('Light Pastel'),
                icon: Icon(AppIcons.lightMode),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('Auto'),
                icon: Icon(AppIcons.autoMode),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('Soft Dark'),
                icon: Icon(AppIcons.darkMode),
              ),
            ],
            selected: {settings.themeMode},
            showSelectedIcon: false,
            onSelectionChanged: (s) => controller.setThemeMode(s.first),
          ),
          const SectionHeader('Palette'),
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
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Anteprima dal vivo', style: context.text.titleSmall),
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
              StatusPill('Mio', color: context.fin.partnerA),
              StatusPill('Tuo', color: context.fin.partnerB),
              StatusPill('Nostro', color: context.fin.joint),
              FilledButton.tonal(onPressed: () {}, child: const Text('Azione')),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(AppIcons.duoCart),
                const SizedBox(width: 10),
                const Expanded(child: Text('Esselunga')),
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
