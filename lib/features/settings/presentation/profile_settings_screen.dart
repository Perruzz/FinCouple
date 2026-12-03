import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/icon_keys.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/sheets.dart';

/// Profili dei partner e nome dello spazio di coppia.
class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profilo e coppia')),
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
                    'Il profilo di ${data.other!.displayName} può essere modificato solo dal suo telefono.',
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
          Text('Spazio di coppia', style: context.text.titleSmall),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Nome',
              prefixIcon: Icon(AppIcons.duoHouse),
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
                if (context.mounted) showSnack(context, 'Nome aggiornato');
              },
              child: const Text('Salva'),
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
                    ? 'Partner A'
                    : 'Partner B',
                style: context.text.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nome'),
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
                if (context.mounted) showSnack(context, 'Profilo aggiornato');
              },
              child: const Text('Salva'),
            ),
          ),
        ],
      ),
    );
  }
}
