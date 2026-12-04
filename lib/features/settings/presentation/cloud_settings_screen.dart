import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../../../core/services/local_reset.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';

/// Stato della sincronizzazione Firebase e passaggio alla modalità cloud.
class CloudSettingsScreen extends ConsumerWidget {
  const CloudSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final status = ref.watch(syncControllerProvider);
    final user = ref.watch(cloudUserProvider).value;
    final cloud = CloudService.instance;
    final pending = ref.watch(pendingChangesProvider).value ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsCloudSync)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          if (session.mode == DataMode.cloud) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        switch (status.phase) {
                          SyncPhase.idle => AppIcons.cloudCheck,
                          SyncPhase.syncing => AppIcons.sync,
                          SyncPhase.offline => AppIcons.wifiOff,
                          SyncPhase.error => AppIcons.cloudOff,
                        },
                        color: status.phase == SyncPhase.error
                            ? context.fin.negative
                            : context.colors.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(switch (status.phase) {
                              SyncPhase.idle => l10n.cloudSynced,
                              SyncPhase.syncing => l10n.cloudSyncing,
                              SyncPhase.offline => l10n.cloudOffline,
                              SyncPhase.error => l10n.cloudSyncError,
                            }, style: context.text.titleMedium),
                            Text(
                              user?.email ?? l10n.cloudNotSignedIn,
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InfoRow(
                    label: l10n.cloudRealtime,
                    value: Text(
                      status.realtimeConnected
                          ? l10n.cloudConnected
                          : l10n.cloudDisconnected,
                    ),
                  ),
                  InfoRow(label: l10n.cloudQueued, value: Text('$pending')),
                  InfoRow(
                    label: l10n.cloudLastSync,
                    value: Text(
                      status.lastSyncAt == null
                          ? '—'
                          : Dates.relativeWithTime(status.lastSyncAt!),
                    ),
                  ),
                  if (status.message != null && status.phase != SyncPhase.idle)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        status.message!,
                        style: context.text.bodySmall,
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: status.phase == SyncPhase.syncing
                              ? null
                              : () => ref
                                    .read(syncControllerProvider.notifier)
                                    .syncNow(full: true),
                          icon: status.phase == SyncPhase.syncing
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(AppIcons.sync),
                          label: Text(
                            status.phase == SyncPhase.syncing
                                ? l10n.cloudSyncing
                                : l10n.cloudSyncNow,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(AppIcons.server),
                    title: Text(l10n.cloudFirebaseProject),
                    subtitle: Text(cloud.projectId ?? '—'),
                  ),
                  ListTile(
                    leading: const Icon(AppIcons.qrCode),
                    title: Text(l10n.cloudInvitePartner),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () => context.push('/couple/invite'),
                  ),
                  ListTile(
                    leading: Icon(AppIcons.logout, color: context.colors.error),
                    title: Text(
                      l10n.cloudSignOut,
                      style: TextStyle(color: context.colors.error),
                    ),
                    subtitle: Text(l10n.cloudSignOutHint),
                    onTap: () async {
                      final ok = await confirmAction(
                        context,
                        title: l10n.cloudSignOutConfirm,
                        message: pending > 0
                            ? l10n.dataWipeCloudPendingMessage(pending)
                            : l10n.cloudSignOutMessage,
                        confirmLabel: l10n.cloudSignOutAction,
                        destructive: true,
                      );
                      if (!ok) return;
                      await resetThisDevice(ref, signOut: true);
                    },
                  ),
                ],
              ),
            ),
          ] else ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cloudCurrentMode(session.mode.label),
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    session.mode == DataMode.demo
                        ? l10n.cloudSetupExplainDemo
                        : l10n.cloudSetupExplainLocal,
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final ok = await confirmAction(
                          context,
                          title: l10n.cloudSwitchConfirm,
                          message: session.mode == DataMode.local
                              ? l10n.cloudSwitchMessageLocal
                              : l10n.cloudSwitchMessage,
                          confirmLabel: l10n.commonContinue,
                          destructive: session.mode == DataMode.local,
                        );
                        if (!ok) return;
                        await resetThisDevice(ref);
                      },
                      icon: const Icon(AppIcons.cloudUpload),
                      label: Text(l10n.cloudSetup),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            MutedBox(
              child: Text(
                cloud.isAvailable
                    ? l10n.cloudConfigured(cloud.projectId ?? '—')
                    : l10n.cloudNotConfigured,
                style: context.text.bodySmall,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

