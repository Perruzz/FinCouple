import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/sheets.dart';
import '../application/onboarding_draft.dart';
import '../application/onboarding_service.dart';

/// Scelta della modalità: demo, solo locale o sincronizzazione cloud.
class ModeChoiceScreen extends ConsumerStatefulWidget {
  const ModeChoiceScreen({super.key});

  @override
  ConsumerState<ModeChoiceScreen> createState() => _ModeChoiceScreenState();
}

class _ModeChoiceScreenState extends ConsumerState<ModeChoiceScreen> {
  bool _loading = false;

  Future<void> _startDemo() async {
    setState(() => _loading = true);
    try {
      await ref.read(onboardingServiceProvider).startDemo();
      await Haptics.success();
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showSnack(context, context.l10n.modeDemoFailed('$e'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: LoadingView(message: context.l10n.modeDemoLoading),
      );
    }
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              context.l10n.modeTitle,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.modeSubtitle,
              style: context.text.bodyMedium?.copyWith(
                color: context.fin.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _ModeCard(
              icon: AppIcons.duoFlask,
              title: context.l10n.modeDemoTitle,
              body: context.l10n.modeDemoBody,
              badge: context.l10n.modeDemoBadge,
              onTap: _startDemo,
            ).entrance(0),
            const SizedBox(height: 12),
            _ModeCard(
              icon: AppIcons.duoPhone,
              title: context.l10n.modeLocalTitle,
              body: context.l10n.modeLocalBody,
              onTap: () {
                ref.read(onboardingDraftHolderProvider.notifier).reset();
                context.push('/onboarding/setup?role=local');
              },
            ).entrance(1),
            const SizedBox(height: 12),
            _ModeCard(
              icon: AppIcons.duoCloud,
              title: context.l10n.modeCloudTitle,
              body: context.l10n.modeCloudBody,
              onTap: () {
                ref.read(onboardingDraftHolderProvider.notifier).reset();
                context.push('/onboarding/cloud');
              },
            ).entrance(2),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, size: 54),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badge != null) ...[
                  StatusPill(badge!, color: context.colors.primary),
                  const SizedBox(height: 6),
                ],
                Text(title, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: context.text.bodySmall?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(AppIcons.chevronRight, color: context.fin.textSecondary),
        ],
      ),
    );
  }
}
