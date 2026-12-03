import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_providers.dart';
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
    final session = ref.watch(sessionControllerProvider);
    final status = ref.watch(syncControllerProvider);
    final user = ref.watch(cloudUserProvider).value;
    final cloud = CloudService.instance;
    final pending = ref.watch(_pendingProvider).value ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Sincronizzazione cloud')),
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
                          SyncPhase.idle => Icons.cloud_done_rounded,
                          SyncPhase.syncing => Icons.cloud_sync_rounded,
                          SyncPhase.offline => Icons.wifi_off_rounded,
                          SyncPhase.error => Icons.cloud_off_rounded,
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
                              SyncPhase.idle => 'Tutto sincronizzato',
                              SyncPhase.syncing => 'Sincronizzazione in corso',
                              SyncPhase.offline => 'Offline',
                              SyncPhase.error => 'Errore di sincronizzazione',
                            }, style: context.text.titleMedium),
                            Text(
                              user?.email ?? 'Non autenticato',
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InfoRow(
                    label: 'Tempo reale',
                    value: Text(
                      status.realtimeConnected ? 'Connesso' : 'Non connesso',
                    ),
                  ),
                  InfoRow(label: 'Modifiche in coda', value: Text('$pending')),
                  InfoRow(
                    label: 'Ultima sincronizzazione',
                    value: Text(
                      status.lastSyncAt == null
                          ? '—'
                          : '${Dates.relative(status.lastSyncAt!)} ${status.lastSyncAt!.hour.toString().padLeft(2, '0')}:${status.lastSyncAt!.minute.toString().padLeft(2, '0')}',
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
                          onPressed: () => ref
                              .read(syncControllerProvider.notifier)
                              .syncNow(full: true),
                          icon: const Icon(Icons.sync_rounded),
                          label: const Text('Sincronizza ora'),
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
                    leading: const Icon(Icons.dns_rounded),
                    title: const Text('Progetto Firebase'),
                    subtitle: Text(cloud.projectId ?? '—'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.qr_code_2_rounded),
                    title: const Text('Invita il partner'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/couple/invite'),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.logout_rounded,
                      color: context.colors.error,
                    ),
                    title: Text(
                      'Esci dall\'account',
                      style: TextStyle(color: context.colors.error),
                    ),
                    subtitle: const Text(
                      'I dati restano su Firebase; questo telefono viene svuotato',
                    ),
                    onTap: () async {
                      final ok = await confirmAction(
                        context,
                        title: 'Uscire dall\'account?',
                        message: 'Le modifiche non ancora sincronizzate andranno perse. I dati sul cloud restano al sicuro.',
                        confirmLabel: 'Esci',
                        destructive: true,
                      );
                      if (!ok) return;
                      await cloud.signOut(
                        ref.read(sharedPreferencesProvider),
                      );
                      await ref.read(financeRepositoryProvider).wipeAll();
                      ref.invalidate(cloudUserProvider);
                      await ref
                          .read(sessionControllerProvider.notifier)
                          .reset();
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
                    'Modalità attuale: ${session.mode.label}',
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Per sincronizzare due telefoni (Android + iPhone) in tempo reale serve il progetto Firebase configurato nell\'app, con accesso Email/Password, Firestore e le regole di sicurezza del repository. '
                    'Il passaggio al cloud crea un nuovo spazio di coppia: i dati ${session.mode == DataMode.demo ? 'demo' : 'locali'} di questo telefono verranno sostituiti.',
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final ok = await confirmAction(
                          context,
                          title: 'Passare al cloud?',
                          message: 'Tornerai alla configurazione iniziale per accedere a Firebase e collegare il partner.',
                          confirmLabel: 'Continua',
                        );
                        if (!ok) return;
                        await ref.read(financeRepositoryProvider).wipeAll();
                        await ref
                            .read(sessionControllerProvider.notifier)
                            .reset();
                      },
                      icon: const Icon(Icons.cloud_upload_rounded),
                      label: const Text('Configura la sincronizzazione'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            MutedBox(
              child: Text(
                cloud.isAvailable
                    ? 'Firebase è configurato in questa build (progetto ${cloud.projectId}).'
                    : 'Firebase non è configurato in questa build: servono android/app/google-services.json e ios/Runner/GoogleService-Info.plist del tuo progetto (vedi README).',
                style: context.text.bodySmall,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final _pendingProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(financeRepositoryProvider).watchPendingCount(),
);
