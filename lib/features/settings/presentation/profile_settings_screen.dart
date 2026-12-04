import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/icon_keys.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/sheets.dart';

/// Profili dei partner e nome dello spazio di coppia.
class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileTitle)),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final editable = data.partners
              .where((p) => data.mode != DataMode.cloud || p.id == data.me.id)
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _CoupleNameCard(data: data),
              const SizedBox(height: 14),
              for (final p in editable) ...[
                _PartnerCard(partner: p),
                const SizedBox(height: 14),
              ],
              if (data.mode == DataMode.cloud && data.other != null)
                MutedBox(
                  child: Text(
                    context.l10n.profileOtherReadOnly(data.other!.displayName),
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

class _CoupleNameCard extends ConsumerStatefulWidget {
  const _CoupleNameCard({required this.data});

  final FinanceData data;

  @override
  ConsumerState<_CoupleNameCard> createState() => _CoupleNameCardState();
}

class _CoupleNameCardState extends ConsumerState<_CoupleNameCard> {
  late final TextEditingController _name = TextEditingController(
    text: widget.data.couple.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.profileCoupleSpace, style: context.text.titleSmall),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: context.l10n.commonName,
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: AppIcon(AppIcons.duoHouse, size: 20),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonal(
              onPressed: () async {
                if (_name.text.trim().isEmpty) return;
                await ref
                    .read(financeRepositoryProvider)
                    .saveCouple(
                      widget.data.couple.copyWith(name: _name.text.trim()),
                    );
                await Haptics.success();
                if (context.mounted) {
                  showSnack(context, context.l10n.profileNameUpdated);
                }
              },
              child: Text(context.l10n.commonSave),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartnerCard extends ConsumerStatefulWidget {
  const _PartnerCard({required this.partner});

  final Partner partner;

  @override
  ConsumerState<_PartnerCard> createState() => _PartnerCardState();
}

class _PartnerCardState extends ConsumerState<_PartnerCard> {
  late final TextEditingController _name = TextEditingController(
    text: widget.partner.displayName,
  );
  late String _iconKey = IconKeys.normalizeAvatar(widget.partner.iconKey);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PartnerAvatar(
                partner: widget.partner.copyWith(iconKey: _iconKey),
                size: 44,
              ),
              const SizedBox(width: 12),
              Text(
                widget.partner.role == PartnerRole.a
                    ? context.l10n.profilePartnerA
                    : context.l10n.profilePartnerB,
                style: context.text.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: context.l10n.commonName),
          ),
          const SizedBox(height: 12),
          IconChoicePicker.avatar(
            selected: _iconKey,
            tint: PartnerAvatar.colorFor(context, widget.partner),
            onSelected: (key) => setState(() => _iconKey = key),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonal(
              onPressed: () async {
                if (_name.text.trim().isEmpty) return;
                await ref
                    .read(financeRepositoryProvider)
                    .savePartner(
                      widget.partner.copyWith(
                        displayName: _name.text.trim(),
                        iconKey: _iconKey,
                      ),
                    );
                if (context.mounted) {
                  showSnack(context, context.l10n.profileUpdated);
                }
              },
              child: Text(context.l10n.commonSave),
            ),
          ),
        ],
      ),
    );
  }
}
