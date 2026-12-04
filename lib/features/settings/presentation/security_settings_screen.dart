import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/app_lock.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/sheets.dart';

/// Biometria, blocco automatico, Privacy Occhio, notifiche e feedback aptico.
class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() =>
      _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState
    extends ConsumerState<SecuritySettingsScreen> {
  String? _method;
  bool _available = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final available = await BiometricService.instance.isAvailable();
    final method = await BiometricService.instance.methodLabel();
    if (mounted) {
      setState(() {
        _available = available;
        _method = method;
      });
    }
  }

  Future<void> _toggleBiometric(bool enable) async {
    final l10n = context.l10n;
    final method = _method ?? l10n.biometricGeneric;
    final controller = ref.read(settingsControllerProvider.notifier);
    if (!enable) {
      // Anche disattivare il blocco richiede la conferma biometrica.
      final result = await ref
          .read(appLockProvider.notifier)
          .authenticate(reason: l10n.securityUnlockWith(method));
      if (result == AuthResult.success) {
        await controller.setBiometricLock(false);
      } else if (mounted) {
        showSnack(context, l10n.lockFailed);
      }
      return;
    }
    // Verifica che l'utente riesca davvero a sbloccare prima di attivare.
    final result = await ref
        .read(appLockProvider.notifier)
        .authenticate(reason: l10n.securityConfirmEnable(method));
    if (result == AuthResult.success) {
      await controller.setBiometricLock(true);
      if (mounted) showSnack(context, l10n.securityEnabledSnack(method));
    } else if (mounted) {
      showSnack(context, l10n.lockFailed);
    }
  }

  String _delayLabel(AppLocalizations l10n, int seconds) => switch (seconds) {
    0 => l10n.securityLockImmediately,
    < 60 => l10n.securityLockAfterSeconds(seconds),
    _ => l10n.securityLockAfterMinutes(seconds ~/ 60),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final method = _method ?? l10n.biometricGeneric;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                AppSwitchTile(
                  secondary: const Icon(AppIcons.fingerprint),
                  title: Text(l10n.securityUnlockWith(method)),
                  subtitle: Text(
                    _available
                        ? l10n.securityUnlockHint
                        : l10n.securityUnavailable,
                  ),
                  value: settings.biometricLock,
                  onChanged: _available ? _toggleBiometric : null,
                ),
                if (settings.biometricLock) ...[
                  const Divider(indent: 64),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              AppIcons.clock,
                              size: 20,
                              color: context.fin.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.securityAutoLock,
                                style: context.text.titleSmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final seconds in AppSettings.lockDelayOptions)
                              ChoiceChip(
                                label: Text(_delayLabel(l10n, seconds)),
                                selected: settings.lockDelaySeconds == seconds,
                                onSelected: (_) {
                                  Haptics.selection();
                                  controller.setLockDelay(seconds);
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const Divider(indent: 64),
                AppSwitchTile(
                  secondary: const Icon(AppIcons.eyeSlash),
                  title: Text(l10n.securityPrivacyEye),
                  subtitle: Text(l10n.securityPrivacyEyeHint),
                  value: settings.privacyMode,
                  onChanged: (_) => controller.togglePrivacy(),
                ),
                const Divider(indent: 64),
                AppSwitchTile(
                  secondary: const Icon(AppIcons.phone),
                  title: Text(l10n.widgetHideAmountsTitle),
                  subtitle: Text(l10n.widgetHideAmountsHint),
                  value: settings.hideWidgetAmounts,
                  onChanged: controller.setHideWidgetAmounts,
                ),
              ],
            ),
          ),
          SectionHeader(l10n.securityNotificationsSection),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                AppSwitchTile(
                  secondary: const Icon(AppIcons.bell),
                  title: Text(l10n.securityReminders),
                  subtitle: Text(l10n.securityRemindersHint),
                  value: settings.notificationsEnabled,
                  onChanged: (v) async {
                    if (v) {
                      final granted = await NotificationService.instance
                          .requestPermission();
                      if (!granted) {
                        if (context.mounted) {
                          showSnack(context, l10n.securityNotifDenied);
                        }
                        return;
                      }
                    }
                    await controller.setNotifications(v);
                    if (!v) await NotificationService.instance.cancelAll();
                  },
                ),
                const Divider(indent: 64),
                AppSwitchTile(
                  secondary: const Icon(AppIcons.vibrate),
                  title: Text(l10n.securityHaptics),
                  value: settings.hapticsEnabled,
                  onChanged: controller.setHaptics,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MutedBox(
            child: Row(
              children: [
                Icon(AppIcons.shield, color: context.colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.securityStorageNote,
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
