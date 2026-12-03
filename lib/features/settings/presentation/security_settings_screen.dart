import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/sheets.dart';

/// Biometria, Privacy Occhio, notifiche e feedback aptico.
class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() =>
      _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState
    extends ConsumerState<SecuritySettingsScreen> {
  String _method = 'Biometria';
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
    final controller = ref.read(settingsControllerProvider.notifier);
    if (!enable) {
      await controller.setBiometricLock(false);
      return;
    }
    // Verifica che l'utente riesca davvero a sbloccare prima di attivare.
    final ok = await BiometricService.instance.authenticate(
      reason: 'Conferma per attivare lo sblocco con $_method',
    );
    if (ok) {
      await controller.setBiometricLock(true);
      if (mounted) showSnack(context, 'Sblocco con $_method attivo');
    } else if (mounted) {
      showSnack(context, 'Autenticazione non riuscita');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Sicurezza e privacy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                AppSwitchTile(
                  secondary: const Icon(AppIcons.fingerprint),
                  title: Text('Sblocca con $_method'),
                  subtitle: Text(
                    _available
                        ? 'Richiesto all\'avvio e dopo 30 secondi in background'
                        : 'Non disponibile su questo dispositivo',
                  ),
                  value: settings.biometricLock,
                  onChanged: _available ? _toggleBiometric : null,
                ),
                const Divider(indent: 64),
                AppSwitchTile(
                  secondary: const Icon(AppIcons.eyeSlash),
                  title: const Text('Privacy Occhio'),
                  subtitle: const Text(
                    'Offusca tutti i saldi (attivabile anche dall\'occhio in Home)',
                  ),
                  value: settings.privacyMode,
                  onChanged: (_) => controller.togglePrivacy(),
                ),
              ],
            ),
          ),
          const SectionHeader('Notifiche e feedback'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                AppSwitchTile(
                  secondary: const Icon(AppIcons.bell),
                  title: const Text('Promemoria intelligenti'),
                  subtitle: const Text(
                    'Spese da definire, garanzie, addebiti, obiettivi',
                  ),
                  value: settings.notificationsEnabled,
                  onChanged: (v) async {
                    if (v) {
                      await NotificationService.instance.requestPermission();
                    }
                    await controller.setNotifications(v);
                    if (!v) await NotificationService.instance.cancelAll();
                  },
                ),
                const Divider(indent: 64),
                AppSwitchTile(
                  secondary: const Icon(AppIcons.vibrate),
                  title: const Text('Feedback aptico'),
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
                    'I dati sono salvati nel database locale del telefono. In modalità cloud le regole di sicurezza di Firestore impediscono al partner di leggere i conti privati e i movimenti dei conti "Solo saldo" anche lato server.',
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
