import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';

/// Impostazioni: tutto ciò che è stato configurato nell'onboarding resta
/// modificabile senza alterare lo storico.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final sync = ref.watch(syncControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Impostazioni')),
      body: FinanceDataBuilder(
        builder: (context, data) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              AppCard(
                onTap: () => context.push('/settings/profile'),
                child: Row(
                  children: [
                    PartnerAvatar(partner: data.me, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.me.displayName,
                            style: context.text.titleMedium,
                          ),
                          Text(
                            '${data.couple.name} · modalità ${data.mode.label}',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SectionHeader('Finanze'),
              _Group(
                children: [
                  const _Tile(
                    icon: Icons.account_balance_rounded,
                    title: 'Conti e privacy',
                    subtitle: 'Mio, Tuo, Nostro · visibilità per il partner',
                    route: '/settings/accounts',
                  ),
                  const _Tile(
                    icon: Icons.payments_rounded,
                    title: 'Stipendi ed entrate',
                    subtitle: 'Netto, giorno di accredito, 13ª/14ª, aumenti',
                    route: '/settings/incomes',
                  ),
                  const _Tile(
                    icon: Icons.autorenew_rounded,
                    title: 'Spese fisse e ricorrenti',
                    subtitle: 'Affitto, bollette, abbonamenti, PAC automatici',
                    route: '/settings/recurring',
                  ),
                  _Tile(
                    icon: Icons.pie_chart_rounded,
                    title: 'Ripartizione spese di coppia',
                    subtitle: data.splitModeLabel(data.couple.splitMode),
                    route: '/settings/split',
                  ),
                ],
              ),
              const SectionHeader('Aspetto e sicurezza'),
              _Group(
                children: [
                  _Tile(
                    icon: Icons.palette_rounded,
                    title: 'Tema pastello',
                    subtitle:
                        '${settings.palette.emoji} ${settings.palette.label}',
                    route: '/settings/theme',
                  ),
                  _Tile(
                    icon: Icons.fingerprint_rounded,
                    title: 'Sicurezza e privacy',
                    subtitle: settings.biometricLock
                        ? 'Sblocco biometrico attivo'
                        : 'Sblocco biometrico disattivato',
                    route: '/settings/security',
                  ),
                ],
              ),
              const SectionHeader('Dati'),
              _Group(
                children: [
                  _Tile(
                    icon: data.mode == DataMode.cloud
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_outlined,
                    title: 'Sincronizzazione cloud',
                    subtitle: switch ((data.mode, sync.phase)) {
                      (DataMode.cloud, SyncPhase.error) =>
                        'Errore: ${sync.message ?? ''}',
                      (DataMode.cloud, SyncPhase.offline) =>
                        'Offline · ${sync.pending} modifiche in coda',
                      (DataMode.cloud, _) =>
                        sync.realtimeConnected
                            ? 'Supabase · tempo reale attivo'
                            : 'Supabase collegato',
                      _ => 'Non attiva (${data.mode.label.toLowerCase()})',
                    },
                    route: '/settings/cloud',
                  ),
                  const _Tile(
                    icon: Icons.ios_share_rounded,
                    title: 'Esporta e gestisci i dati',
                    subtitle: 'CSV, Excel, PDF · reset della demo',
                    route: '/settings/data',
                  ),
                  _Tile(
                    icon: Icons.qr_code_2_rounded,
                    title: 'Codice di coppia',
                    subtitle: data.couple.inviteCode ?? '—',
                    route: '/couple/invite',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    Text('FinCouple', style: context.text.titleSmall),
                    Text(
                      'Finanze personali e di coppia · progetto open source',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const Divider(indent: 64, height: 1),
            c,
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.colors.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: context.colors.onPrimaryContainer, size: 20),
      ),
      title: Text(title),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(route),
    );
  }
}
