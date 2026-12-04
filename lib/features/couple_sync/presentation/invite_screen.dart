import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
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
      appBar: AppBar(title: Text(context.l10n.cloudInvitePartner)),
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
                          ? context.l10n.inviteLinked(
                              data.partnerA?.displayName ?? 'A',
                              data.partnerB?.displayName ?? 'B',
                            )
                          : context.l10n.inviteWaiting,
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
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Haptics.selection();
                            Clipboard.setData(ClipboardData(text: code));
                            showSnack(context, context.l10n.inviteCopied);
                          },
                          icon: const Icon(AppIcons.copy),
                          label: Text(context.l10n.inviteCopy),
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
                                  showSnack(context, context.l10n.inviteRegenerated);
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
                            icon: const Icon(AppIcons.refresh),
                            label: Text(context.l10n.inviteRegenerate),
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
                      isCloud ? AppIcons.cloudCheck : AppIcons.info,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isCloud
                            ? context.l10n.inviteCloudHint
                            : context.l10n.inviteLocalHint(
                                data.mode.label.toLowerCase(),
                              ),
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
