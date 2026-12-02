import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/notification_service.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Dati')),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final isDemo = data.mode == DataMode.demo;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              AppCard(
                onTap: () => showExportSheet(context, data, BudgetScope.couple),
                child: Row(
                  children: [
                    Icon(
                      Icons.ios_share_rounded,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Esporta CSV, Excel o PDF',
                            style: context.text.titleSmall,
                          ),
                          Text(
                            '${data.transactions.length} movimenti visibili',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SectionHeader('Gestione'),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    if (isDemo)
                      ListTile(
                        leading: const Icon(Icons.refresh_rounded),
                        title: const Text('Rigenera i dati demo'),
                        subtitle: const Text(
                          'Ricrea 12 mesi di dati di esempio aggiornati a oggi',
                        ),
                        onTap: () async {
                          final ok = await confirmAction(
                            context,
                            title: 'Rigenerare la demo?',
                            message: 'I dati demo attuali verranno sostituiti.',
                          );
                          if (!ok) return;
                          await ref.read(onboardingServiceProvider).startDemo();
                          if (context.mounted) {
                            showSnack(context, 'Demo rigenerata');
                          }
                        },
                      ),
                    ListTile(
                      leading: Icon(
                        Icons.restart_alt_rounded,
                        color: context.colors.error,
                      ),
                      title: Text(
                        isDemo
                            ? 'Esci dalla demo'
                            : 'Cancella tutti i dati locali',
                        style: TextStyle(color: context.colors.error),
                      ),
                      subtitle: Text(
                        data.mode == DataMode.cloud
                            ? 'Svuota questo telefono (i dati su Supabase restano)'
                            : 'Torna alla configurazione iniziale',
                      ),
                      onTap: () async {
                        final ok = await confirmAction(
                          context,
                          title: isDemo
                              ? 'Uscire dalla demo?'
                              : 'Cancellare i dati?',
                          message: data.mode == DataMode.local
                              ? 'Tutti i dati di questo telefono verranno eliminati definitivamente. Esporta prima un backup se ti serve.'
                              : 'Tornerai alla schermata iniziale.',
                          confirmLabel: 'Conferma',
                          destructive: true,
                        );
                        if (!ok) return;
                        await NotificationService.instance.cancelAll();
                        await ref.read(financeRepositoryProvider).wipeAll();
                        await ref
                            .read(sessionControllerProvider.notifier)
                            .reset();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              MutedBox(
                child: Text(
                  'Modalità ${data.mode.label}: ${data.mode.description}.',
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
