import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';

/// Regola predefinita di ripartizione e cuscinetto di sicurezza del PAC.
class SplitSettingsScreen extends ConsumerWidget {
  const SplitSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.splitTitle)),
      body: FinanceDataBuilder(builder: (context, data) => _Body(data: data)),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.data});

  final FinanceData data;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  late SplitMode _mode = widget.data.couple.splitMode;
  late int _ratio = widget.data.couple.splitRatioABp;
  late int _buffer = widget.data.couple.safetyBufferBp;

  Future<void> _save() async {
    await ref
        .read(financeRepositoryProvider)
        .saveCouple(
          widget.data.couple.copyWith(
            splitMode: _mode,
            splitRatioABp: _ratio,
            safetyBufferBp: _buffer,
          ),
        );
    await Haptics.success();
    if (mounted) {
      showSnack(context, context.l10n.splitSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = widget.data;
    final a = data.partnerA?.displayName ?? 'A';
    final b = data.partnerB?.displayName ?? 'B';
    // Ripartizione proporzionale con uno stipendio a zero: niente divisioni
    // per zero (con entrambi a zero si torna al 50/50), ma conviene dirlo.
    final incomeA = data.partnerA == null
        ? 0
        : data.monthlyIncomeOf(data.partnerA!.id, data.now);
    final incomeB = data.partnerB == null
        ? 0
        : data.monthlyIncomeOf(data.partnerB!.id, data.now);
    final zeroIncomeWarning =
        _mode == SplitMode.proportional && (incomeA <= 0 || incomeB <= 0);
    final sample = data.splitFor(
      10000,
      _mode,
      overrideBp: _mode == SplitMode.custom ? _ratio : null,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        MutedBox(
          child: Text(
            l10n.splitFrozenNote,
            style: context.text.bodySmall,
          ),
        ),
        const SizedBox(height: 14),
        for (final mode in SplitMode.coupleDefaults)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              border: Border.all(
                color: _mode == mode
                    ? context.colors.primary
                    : Colors.transparent,
                width: 2,
              ),
              onTap: () {
                Haptics.selection();
                setState(() => _mode = mode);
              },
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.splitModeLabel(mode),
                          style: context.text.titleSmall,
                        ),
                        Text(mode.description, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  if (_mode == mode)
                    Icon(AppIcons.checkCircle, color: context.colors.primary),
                ],
              ),
            ),
          ),
        if (zeroIncomeWarning) ...[
          MutedBox(
            child: Row(
              children: [
                Icon(AppIcons.warning, color: context.fin.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    incomeA <= 0 && incomeB <= 0
                        ? l10n.splitZeroIncomesBoth
                        : l10n.splitZeroIncomeOne(incomeA <= 0 ? a : b),
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_mode == SplitMode.custom) ...[
          Text(
            '$a ${(_ratio / 100).round()}% · $b ${100 - (_ratio / 100).round()}%',
            style: context.text.titleSmall,
          ),
          Slider(
            value: _ratio / 100,
            max: 100,
            divisions: 20,
            label: SplitCalculator.ratioLabel(_ratio),
            onChanged: (v) {
              final next = (v * 100).round();
              if (next != _ratio) {
                Haptics.selection();
                setState(() => _ratio = next);
              }
            },
          ),
        ],
        AppCard(
          child: Row(
            children: [
              AppIcon(
                AppIcons.duoCalculator,
                size: 22,
                color: context.colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.splitSampleTitle(Money.formatRounded(10000)),
                      style: context.text.bodyMedium,
                    ),
                    Text(
                      '$a ${context.moneyRounded(sample.a)} · $b ${context.moneyRounded(sample.b)}',
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionHeader(l10n.splitBufferTitle),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.splitBufferHint((_buffer / 100).round()),
                style: context.text.bodyMedium,
              ),
              Slider(
                value: _buffer / 100,
                max: 50,
                divisions: 10,
                label: '${(_buffer / 100).round()}%',
                onChanged: (v) {
                  final next = (v * 100).round();
                  if (next != _buffer) {
                    Haptics.selection();
                    setState(() => _buffer = next);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
      ],
    );
  }
}
