import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../app_update/presentation/update_settings_card.dart';
import 'language_settings_screen.dart';

/// Impostazioni: tutto ciò che è stato configurato nell'onboarding resta
/// modificabile senza alterare lo storico.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final sync = ref.watch(syncControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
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
                            l10n.settingsProfileSubtitle(
                              data.couple.name,
                              data.mode.label,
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
              SectionHeader(l10n.settingsFinances),
              _Group(
                children: [
                  _Tile(
                    icon: AppIcons.duoBank,
                    title: l10n.settingsAccounts,
                    subtitle: l10n.settingsAccountsHint,
                    route: '/settings/accounts',
                  ),
                  _Tile(
                    icon: AppIcons.duoCash,
                    title: l10n.settingsIncomes,
                    subtitle: l10n.settingsIncomesHint,
                    route: '/settings/incomes',
                  ),
                  _Tile(
                    icon: AppIcons.duoRecurring,
                    title: l10n.settingsRecurring,
                    subtitle: l10n.settingsRecurringHint,
                    route: '/settings/recurring',
                  ),
                  _Tile(
                    icon: AppIcons.pie,
                    title: l10n.settingsSplit,
                    subtitle: data.splitModeLabel(data.couple.splitMode),
                    route: '/settings/split',
                  ),
                ],
              ),
              SectionHeader(l10n.settingsAppearance),
              _Group(
                children: [
                  _Tile(
                    icon: AppIcons.palette,
                    title: l10n.themeTitle,
                    subtitle:
                        '${settings.palette.label} · ${switch (settings.themeMode) {
                          ThemeMode.system => l10n.themeModeSystem,
                          ThemeMode.light => l10n.themeModeLight,
                          ThemeMode.dark => l10n.themeModeDark,
                        }}',
                    route: '/settings/theme',
                  ),
                  _Tile(
                    icon: AppIcons.language,
                    title: l10n.languageTitle,
                    subtitle: appLanguageLabel(l10n, settings.language),
                    route: '/settings/language',
                  ),
                  _Tile(
                    icon: AppIcons.fingerprint,
                    title: l10n.securityTitle,
                    subtitle: settings.biometricLock
                        ? l10n.settingsBiometricOn
                        : l10n.settingsBiometricOff,
                    route: '/settings/security',
                  ),
                ],
              ),
              SectionHeader(l10n.settingsData),
              _Group(
                children: [
                  _Tile(
                    icon: data.mode == DataMode.cloud
                        ? AppIcons.cloudCheck
                        : AppIcons.cloud,
                    title: l10n.settingsCloudSync,
                    subtitle: switch ((data.mode, sync.phase)) {
                      (DataMode.cloud, SyncPhase.error) =>
                        l10n.settingsSyncError(sync.message ?? ''),
                      (DataMode.cloud, SyncPhase.offline) =>
                        l10n.settingsSyncOffline(sync.pending),
                      (DataMode.cloud, _) =>
                        sync.realtimeConnected
                            ? l10n.settingsSyncRealtime
                            : l10n.settingsSyncConnected,
                      _ => l10n.settingsSyncInactive(
                        data.mode.label.toLowerCase(),
                      ),
                    },
                    route: '/settings/cloud',
                  ),
                  _Tile(
                    icon: AppIcons.share,
                    title: l10n.settingsExport,
                    subtitle: l10n.settingsExportHint,
                    route: '/settings/data',
                  ),
                  _Tile(
                    icon: AppIcons.qrCode,
                    title: l10n.settingsCoupleCode,
                    subtitle: data.couple.inviteCode ?? '—',
                    route: '/couple/invite',
                  ),
                ],
              ),
              SectionHeader(l10n.settingsApp),
              const UpdateSettingsCard(),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    Text('FinCouple', style: context.text.titleSmall),
                    Text(
                      l10n.settingsFooter,
                      style: context.text.bodySmall,
                      textAlign: TextAlign.center,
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
      leading: IconBadge(icon: icon, size: 38),
      title: Text(title),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(AppIcons.chevronRight),
      onTap: () => context.push(route),
    );
  }
}
