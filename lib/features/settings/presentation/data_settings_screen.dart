import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/services/local_reset.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../../onboarding/application/onboarding_service.dart';

/// Export e gestione dei dati locali.
class DataSettingsScreen extends ConsumerWidget {
  const DataSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pending = ref.watch(pendingChangesProvider).value ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsData)),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final isDemo = data.mode == DataMode.demo;
          final isCloud = data.mode == DataMode.cloud;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              AppCard(
                onTap: () => context.push('/import'),
                child: Row(
                  children: [
                    Icon(AppIcons.unarchive, color: context.colors.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.importDataCardTitle,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            l10n.importDataCardHint,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(AppIcons.chevronRight),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              AppCard(
                onTap: () => showExportSheet(context, data, BudgetScope.couple),
                child: Row(
                  children: [
                    Icon(AppIcons.share, color: context.colors.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dataExportTitle,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            l10n.dataVisibleTransactions(
                              data.transactions.length,
                            ),
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(AppIcons.chevronRight),
                  ],
                ),
              ),
              SectionHeader(l10n.dataManage),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    if (isDemo)
                      ListTile(
                        leading: const Icon(AppIcons.refresh),
                        title: Text(l10n.dataRegenerateDemo),
                        subtitle: Text(l10n.dataRegenerateDemoHint),
                        onTap: () async {
                          final ok = await confirmAction(
                            context,
                            title: l10n.dataRegenerateDemoConfirm,
                            message: l10n.dataRegenerateDemoMessage,
                          );
                          if (!ok) return;
                          await ref.read(onboardingServiceProvider).startDemo();
                          if (context.mounted) {
                            showSnack(context, l10n.dataDemoRegenerated);
                          }
                        },
                      ),
                    ListTile(
                      leading: Icon(
                        AppIcons.restart,
                        color: context.colors.error,
                      ),
                      title: Text(
                        isDemo ? l10n.dataExitDemo : l10n.dataWipeLocal,
                        style: TextStyle(color: context.colors.error),
                      ),
                      subtitle: Text(
                        isCloud
                            ? l10n.dataWipeCloudHint
                            : l10n.dataWipeLocalHint,
                      ),
                      onTap: () async {
                        final message = switch (data.mode) {
                          DataMode.local => l10n.dataWipeLocalMessage,
                          DataMode.cloud =>
                            pending > 0
                                ? l10n.dataWipeCloudPendingMessage(pending)
                                : l10n.dataWipeCloudMessage,
                          DataMode.demo => l10n.dataExitDemoMessage,
                        };
                        final ok = await confirmAction(
                          context,
                          title: isDemo
                              ? l10n.dataExitDemoConfirm
                              : l10n.dataWipeConfirm,
                          message: message,
                          destructive: true,
                        );
                        if (!ok) return;
                        await resetThisDevice(ref);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              MutedBox(
                child: Text(
                  l10n.dataModeFooter(data.mode.label, data.mode.description),
                  style: context.text.bodySmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
