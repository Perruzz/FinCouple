import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bouncy_tap.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/sheets.dart';
import '../application/update_providers.dart';
import '../data/update_background.dart';
import '../data/update_checker_service.dart';
import 'update_sheet.dart';

/// Card "Aggiornamenti App" nelle Impostazioni: versione installata, ultimo
/// controllo, controllo manuale e automatico giornaliero.
class UpdateSettingsCard extends ConsumerWidget {
  const UpdateSettingsCard({super.key});

  Future<void> _check(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(updateControllerProvider.notifier);
    final result = await controller.checkNow();
    if (!context.mounted || result == null) return;
    final installed = ref.read(updateControllerProvider).installedLabel;
    switch (result.status) {
      case UpdateCheckStatus.updateAvailable:
        await showUpdateSheet(
          context,
          release: result.release!,
          installedLabel: installed,
        );
      case UpdateCheckStatus.upToDate:
        showSnack(
          context,
          'Hai già l\'ultima versione ($installed)',
          icon: AppIcons.checkCircle,
        );
      case UpdateCheckStatus.noReleases:
        showSnack(
          context,
          'Nessuna release pubblicata su GitHub',
          icon: AppIcons.info,
        );
      case UpdateCheckStatus.failed:
        showSnack(
          context,
          result.message ?? 'Controllo non riuscito',
          icon: AppIcons.wifiOff,
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(updateControllerProvider);
    final available = state.available;
    final lastCheck = state.lastCheck;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconBadge(icon: AppIcons.duoUpdate, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aggiornamenti App', style: context.text.titleMedium),
                    Text(
                      'Versione installata ${state.installedLabel}',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(AppIcons.clock, size: 16, color: context.fin.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lastCheck == null
                      ? 'Ultimo controllo: mai'
                      : 'Ultimo controllo: ${Dates.relativeWithTime(lastCheck)}',
                  style: context.text.bodySmall,
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: available == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Material(
                      color: context.colors.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => showUpdateSheet(
                          context,
                          release: available,
                          installedLabel: state.installedLabel,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                          child: Row(
                            children: [
                              AppIcon(
                                AppIcons.duoRocket,
                                size: 22,
                                color: context.colors.onPrimaryContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Disponibile FinCouple ${available.label}',
                                  style: context.text.titleSmall?.copyWith(
                                    color: context.colors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              Text(
                                'Novità',
                                style: context.text.labelLarge?.copyWith(
                                  color: context.colors.onPrimaryContainer,
                                ),
                              ),
                              Icon(
                                AppIcons.chevronRight,
                                size: 18,
                                color: context.colors.onPrimaryContainer,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          AppSwitchTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Controllo automatico giornaliero'),
            subtitle: Text(
              UpdateBackgroundScheduler.isSupported
                  ? 'Ogni 24 ore, anche ad app chiusa: notifica le nuove versioni'
                  : 'All\'apertura dell\'app, ogni 24 ore: notifica le nuove versioni',
            ),
            value: state.autoCheck,
            onChanged: (v) =>
                ref.read(updateControllerProvider.notifier).setAutoCheck(v),
          ),
          const SizedBox(height: 6),
          BouncyTap(
            pressedScale: 0.97,
            enabled: !state.checking,
            child: FilledButton.tonalIcon(
              onPressed: state.checking ? null : () => _check(context, ref),
              icon: state.checking
                  ? SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: context.colors.onSecondaryContainer,
                      ),
                    )
                  : const Icon(AppIcons.refresh),
              label: Text(
                state.checking
                    ? 'Controllo in corso…'
                    : 'Controlla aggiornamenti',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
