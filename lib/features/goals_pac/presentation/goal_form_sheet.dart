import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/icon_keys.dart';
import '../../../core/domain/ids.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/pastel_palette.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bouncy_tap.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../domain/goal_math.dart';

/// Apre il form per creare o modificare un obiettivo.
Future<Goal?> showGoalForm(
  BuildContext context, {
  Goal? goal,
  String? name,
  int? targetCents,
  bool couple = true,
}) {
  return showAppSheet<Goal>(
    context,
    expand: true,
    builder: (_) => _GoalForm(
      goal: goal,
      name: name,
      targetCents: targetCents,
      couple: couple,
    ),
  );
}

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm({
    this.goal,
    this.name,
    this.targetCents,
    required this.couple,
  });

  final Goal? goal;
  final String? name;
  final int? targetCents;
  final bool couple;

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.goal?.name ?? widget.name ?? '',
  );
  late GoalKind _kind = widget.goal?.kind ?? GoalKind.other;
  late String _iconKey = IconKeys.normalizeGoal(
    widget.goal?.iconKey,
    fallback: (widget.goal?.kind ?? GoalKind.other).iconKey,
  );
  late int _target = widget.goal?.targetCents ?? widget.targetCents ?? 0;
  late int _initial = widget.goal?.initialSavedCents ?? 0;
  late DateTime _date =
      widget.goal?.targetDate ??
      Dates.endOfMonth(DateTime(DateTime.now().year + 1, DateTime.now().month));
  late bool _isCouple = widget.goal == null
      ? widget.couple
      : widget.goal!.isCouple;
  late bool _isPrivate = widget.goal?.isPrivate ?? false;
  late int _priority = widget.goal?.priority ?? 2;
  late int _colorIndex =
      widget.goal?.colorIndex ??
      DateTime.now().millisecond % kAccentSwatches.length;
  late bool _customPlan = widget.goal?.monthlyPlanCents != null;
  late int _plan = widget.goal?.monthlyPlanCents ?? 0;

  bool get _isEdit => widget.goal != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(FinanceData data) async {
    if (_name.text.trim().isEmpty || _target <= 0) {
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.goalFormRequired);
      return;
    }
    final now = DateTime.now();
    final goal = _isEdit
        ? widget.goal!.copyWith(
            name: _name.text.trim(),
            iconKey: _iconKey,
            kind: _kind,
            targetCents: _target,
            targetDate: _date,
            initialSavedCents: _initial,
            monthlyPlanCents: _customPlan ? _plan : null,
            priority: _priority,
            isPrivate: !_isCouple && _isPrivate,
            colorIndex: _colorIndex,
          )
        : Goal(
            id: Ids.newId(),
            coupleId: data.couple.id,
            ownerId: _isCouple ? null : data.me.id,
            name: _name.text.trim(),
            iconKey: _iconKey,
            colorIndex: _colorIndex,
            kind: _kind,
            targetCents: _target,
            targetDate: _date,
            initialSavedCents: _initial,
            monthlyPlanCents: _customPlan ? _plan : null,
            priority: _priority,
            isPrivate: !_isCouple && _isPrivate,
            createdAt: now,
            updatedAt: now,
          );
    await ref.read(financeRepositoryProvider).saveGoal(goal);
    await Haptics.success();
    if (mounted) Navigator.of(context).pop(goal);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final previewGoal = Goal(
      id: 'preview',
      coupleId: data.couple.id,
      name: _name.text,
      iconKey: _iconKey,
      colorIndex: _colorIndex,
      kind: _kind,
      targetCents: _target <= 0 ? 1 : _target,
      targetDate: _date,
      initialSavedCents: _initial,
      priority: _priority,
      isPrivate: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final saved = _isEdit ? data.savedFor(widget.goal!) : _initial;
    final requiredMonthly = GoalMath.requiredMonthly(previewGoal, saved);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: _isEdit ? context.l10n.goalFormEdit : context.l10n.goalFormNew,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final k in GoalKind.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              avatar: AppIcon(AppIcons.goal(k.iconKey), size: 18),
                              label: Text(k.label),
                              selected: _kind == k,
                              onSelected: (_) {
                                Haptics.selection();
                                setState(() {
                                  _kind = k;
                                  _iconKey = k.iconKey;
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: context.l10n.goalFormName,
                      hintText: context.l10n.goalFormNameHint,
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(8),
                        child: IconBadge(
                          icon: AppIcons.goal(_iconKey),
                          tint: accentSwatch(_colorIndex),
                          size: 34,
                        ),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: EuroField(
                          label: context.l10n.goalFormTarget,
                          initialCents: _target,
                          onChanged: (c) => setState(() => _target = c ?? 0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: EuroField(
                          label: _isEdit
                              ? context.l10n.goalFormInitialEdit
                              : context.l10n.goalFormInitial,
                          initialCents: _initial,
                          onChanged: (c) => setState(() => _initial = c ?? 0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const AppIcon(AppIcons.duoCalendar),
                    title: Text(context.l10n.goalFormDate),
                    subtitle: Text(
                      '${Dates.month(_date)} · ${Dates.countdown(_date)}',
                    ),
                    trailing: const Icon(AppIcons.eventPlan),
                    onTap: () async {
                      final picked = await pickMonth(context, initial: _date);
                      if (picked != null) {
                        setState(() => _date = Dates.endOfMonth(picked));
                      }
                    },
                  ),
                  if (!_isEdit && data.isPaired)
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          label: Text(context.l10n.goalsCouple),
                          icon: const Icon(AppIcons.users),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text(context.l10n.accountsPersonal),
                          icon: const Icon(AppIcons.user),
                        ),
                      ],
                      selected: {_isCouple},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) {
                        Haptics.selection();
                        setState(() => _isCouple = s.first);
                      },
                    ),
                  if (!_isCouple)
                    AppSwitchTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.visibilityPrivate),
                      subtitle: Text(context.l10n.goalFormPrivateHint),
                      value: _isPrivate,
                      onChanged: (v) => setState(() => _isPrivate = v),
                    ),
                  const SizedBox(height: 8),
                  MutedBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.goalFormRequiredMonthly(
                            context.moneyRounded(requiredMonthly),
                          ),
                          style: context.text.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.goalFormEngineHint,
                          style: context.text.bodySmall,
                        ),
                        AppSwitchTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.l10n.goalFormCustomPlan),
                          value: _customPlan,
                          onChanged: (v) => setState(() {
                            _customPlan = v;
                            if (v && _plan == 0) _plan = requiredMonthly;
                          }),
                        ),
                        if (_customPlan)
                          EuroField(
                            label: context.l10n.goalFormMonthly,
                            initialCents: _plan,
                            onChanged: (c) => setState(() => _plan = c ?? 0),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(context.l10n.goalFormIcon, style: context.text.labelLarge),
                  const SizedBox(height: 8),
                  IconChoicePicker(
                    selected: _iconKey,
                    options: IconKeys.goalOptions,
                    iconFor: AppIcons.goal,
                    tint: accentSwatch(_colorIndex),
                    onSelected: (key) => setState(() => _iconKey = key),
                  ),
                  const SizedBox(height: 14),
                  Text(context.l10n.goalFormColor, style: context.text.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (var i = 0; i < kAccentSwatches.length; i++)
                        Semantics(
                          button: true,
                          selected: _colorIndex == i,
                          child: BouncyTap(
                            pressedScale: 0.88,
                            haptic: TapHaptic.selection,
                            onTap: () => setState(() => _colorIndex = i),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: kAccentSwatches[i],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _colorIndex == i
                                        ? context.colors.onSurface
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.l10n.goalFormPriority,
                    style: context.text.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                        value: 1,
                        label: Text(context.l10n.goalPriorityHigh),
                      ),
                      ButtonSegment(
                        value: 2,
                        label: Text(context.l10n.goalPriorityMedium),
                      ),
                      ButtonSegment(
                        value: 3,
                        label: Text(context.l10n.goalPriorityLow),
                      ),
                    ],
                    selected: {_priority},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) {
                      Haptics.selection();
                      setState(() => _priority = s.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _save(data),
                child: Text(
                  _isEdit ? context.l10n.goalFormSave : context.l10n.goalsCreate,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
