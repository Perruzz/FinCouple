import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/bouncy_tap.dart';
import '../../../core/widgets/icon_badge.dart';
import '../application/update_providers.dart';
import 'update_sheet.dart';

/// Banner discreto in Home quando su GitHub c'è una nuova versione.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(updateControllerProvider);
    final release = state.available;
    return AnimatedSize(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !state.showBanner || release == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: BouncyTap(
                pressedScale: 0.98,
                child: Material(
                  color: context.colors.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Haptics.light();
                      showUpdateSheet(
                        context,
                        release: release,
                        installedLabel: state.installedLabel,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                      child: Row(
                        children: [
                          IconBadge(
                            icon: AppIcons.duoRocket,
                            tint: context.colors.primary,
                            size: 36,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.updateBannerTitle(release.label),
                                  style: context.text.titleSmall?.copyWith(
                                    color: context.colors.onPrimaryContainer,
                                  ),
                                ),
                                Text(
                                  context.l10n.updateBannerHint,
                                  style: context.text.bodySmall?.copyWith(
                                    color: context.colors.onPrimaryContainer
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: context.l10n.commonHide,
                            visualDensity: VisualDensity.compact,
                            color: context.colors.onPrimaryContainer,
                            onPressed: () {
                              Haptics.selection();
                              ref
                                  .read(updateControllerProvider.notifier)
                                  .dismissBanner();
                            },
                            icon: const Icon(AppIcons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
