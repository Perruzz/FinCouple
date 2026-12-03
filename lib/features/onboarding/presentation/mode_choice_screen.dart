import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';
import '../application/onboarding_draft.dart';
import '../application/onboarding_service.dart';

/// Scelta della modalità: demo, solo locale o sincronizzazione cloud.
class ModeChoiceScreen extends ConsumerStatefulWidget {
  const ModeChoiceScreen({super.key});

  @override
  ConsumerState<ModeChoiceScreen> createState() => _ModeChoiceScreenState();
}

class _ModeChoiceScreenState extends ConsumerState<ModeChoiceScreen> {
  bool _loading = false;

  Future<void> _startDemo() async {
    setState(() => _loading = true);
    try {
      await ref.read(onboardingServiceProvider).startDemo();
      await Haptics.success();
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showSnack(context, 'Impossibile avviare la demo: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: LoadingView(message: 'Preparo 12 mesi di dati di esempio…'),
      );
    }
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text('Come volete iniziare?', style: context.text.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Potrete cambiare modalità in qualsiasi momento dalle Impostazioni.',
              style: context.text.bodyMedium?.copyWith(
                color: context.fin.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _ModeCard(
              emoji: '🧪',
              title: 'Esplora la demo',
              body: 'Una coppia di esempio con un anno di movimenti, obiettivi, scontrini e spese da definire. Nessuna configurazione.',
              badge: 'Consigliato per provare',
              onTap: _startDemo,
            ).entrance(0),
            const SizedBox(height: 12),
            _ModeCard(
              emoji: '📱',
              title: 'Solo su questo telefono',
              body: 'Configurate stipendi, conti e privacy di entrambi su un unico dispositivo. Tutto resta offline.',
              onTap: () {
                ref.read(onboardingDraftHolderProvider.notifier).reset();
                context.push('/onboarding/setup?role=local');
              },
            ).entrance(1),
            const SizedBox(height: 12),
            _ModeCard(
              emoji: '☁️',
              title: 'Sincronizza con il partner',
              body: 'Ognuno usa il proprio telefono (Android o iPhone): Firebase sincronizza tutto in tempo reale, anche offline, e le regole di sicurezza proteggono i conti privati.',
              onTap: () {
                ref.read(onboardingDraftHolderProvider.notifier).reset();
                context.push('/onboarding/cloud');
              },
            ).entrance(2),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.emoji,
    required this.title,
    required this.body,
    required this.onTap,
    this.badge,
  });

  final String emoji;
  final String title;
  final String body;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () {
        Haptics.light();
        onTap();
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badge != null) ...[
                  StatusPill(badge!, color: context.colors.primary),
                  const SizedBox(height: 6),
                ],
                Text(title, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: context.text.bodySmall?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: context.fin.textSecondary),
        ],
      ),
    );
  }
}
