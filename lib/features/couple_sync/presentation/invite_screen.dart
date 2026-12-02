import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';
import '../../onboarding/presentation/pairing_screen.dart';

/// Codice invito e QR dello spazio di coppia.
class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invita il partner')),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final code = data.couple.inviteCode ?? '------';
          final isCloud = data.mode == DataMode.cloud;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                child: Column(
                  children: [
                    Text(data.couple.name, style: context.text.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      data.isPaired
                          ? '${data.partnerA?.displayName} e ${data.partnerB?.displayName} sono collegati'
                          : 'In attesa che il partner si unisca',
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: 18),
                    InviteQr(code: code, size: 220),
                    const SizedBox(height: 16),
                    SelectableText(
                      code,
                      style: context.text.headlineMedium?.copyWith(
                        letterSpacing: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: code));
                            showSnack(context, 'Codice copiato');
                          },
                          icon: const Icon(Icons.copy_rounded),
                          label: const Text('Copia'),
                        ),
                        if (isCloud)
                          OutlinedButton.icon(
                            onPressed: () async {
                              try {
                                final newCode = await CloudService.instance
                                    .regenerateInviteCode(data.couple.id);
                                await ref
                                    .read(financeRepositoryProvider)
                                    .saveCouple(
                                      data.couple.copyWith(inviteCode: newCode),
                                    );
                                if (context.mounted) {
                                  showSnack(context, 'Nuovo codice generato');
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  showSnack(
                                    context,
                                    CloudService.describeError(e),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Rigenera'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              MutedBox(
                child: Row(
                  children: [
                    Icon(
                      isCloud
                          ? Icons.cloud_done_rounded
                          : Icons.info_outline_rounded,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isCloud
                            ? 'Il partner deve installare FinCouple, scegliere "Sincronizza con il partner" e unirsi con questo codice.'
                            : 'Sei in modalità ${data.mode.label.toLowerCase()}: il pairing tra telefoni richiede la modalità Cloud (Impostazioni → Sincronizzazione).',
                        style: context.text.bodySmall,
                      ),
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
