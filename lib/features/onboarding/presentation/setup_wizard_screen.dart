import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/pastel_palette.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/sheets.dart';
import '../application/onboarding_draft.dart';
import '../application/onboarding_service.dart';

enum _Step {
  profiles,
  salaryMe,
  salaryPartner,
  accountsMe,
  accountsPartner,
  joint,
  split,
  theme,
}

/// Wizard di configurazione: profili, stipendi, conti con privacy, conto
/// cointestato, regola di ripartizione e tema. Tutto resta modificabile
/// dalle Impostazioni senza alterare lo storico.
class SetupWizardScreen extends ConsumerStatefulWidget {
  const SetupWizardScreen({super.key, this.cloudRole});

  /// `local` (default), `creator` o `joiner`.
  final String? cloudRole;

  @override
  ConsumerState<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends ConsumerState<SetupWizardScreen> {
  final _pageController = PageController();
  int _index = 0;
  bool _saving = false;

  String get _role => widget.cloudRole ?? 'local';
  bool get _isLocal => _role == 'local';
  bool get _isCreator => _role == 'creator';

  late final List<_Step> _steps = switch (_role) {
    'creator' => const [
      _Step.profiles,
      _Step.salaryMe,
      _Step.accountsMe,
      _Step.joint,
      _Step.split,
      _Step.theme,
    ],
    'joiner' => const [
      _Step.profiles,
      _Step.salaryMe,
      _Step.accountsMe,
      _Step.theme,
    ],
    _ => _Step.values,
  };

  OnboardingDraft get _draft => ref.read(onboardingDraftHolderProvider);

  @override
  void initState() {
    super.initState();
    if (!_isLocal) {
      // In cloud l'identità arriva dal pairing (stessi UUID su Firestore).
      final session = ref.read(sessionControllerProvider);
      final draft = _draft;
      if (session.coupleId != null) draft.coupleId = session.coupleId!;
      if (session.partnerId != null) draft.me.id = session.partnerId!;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String? _validate(_Step step) {
    final d = _draft;
    switch (step) {
      case _Step.profiles:
        if (!d.me.isValid) return context.l10n.wizardNameRequired;
        if (_isLocal && !d.partner.isValid) {
          return context.l10n.wizardPartnerNameRequired;
        }
      case _Step.accountsMe:
        if (d.me.accounts.every((a) => a.name.trim().isEmpty)) {
          return context.l10n.wizardAccountRequired;
        }
      case _Step.accountsPartner:
        if (d.partner.accounts.every((a) => a.name.trim().isEmpty)) {
          return context.l10n.wizardPartnerAccountRequired;
        }
      default:
        return null;
    }
    return null;
  }

  Future<void> _next() async {
    final error = _validate(_steps[_index]);
    if (error != null) {
      await Haptics.error();
      if (mounted) showSnack(context, error);
      return;
    }
    FocusScope.of(context).unfocus();
    if (_index < _steps.length - 1) {
      await Haptics.light();
      setState(() => _index++);
      await _pageController.animateToPage(
        _index,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      final service = ref.read(onboardingServiceProvider);
      Future<void> celebrate() async {
        if (!mounted) return;
        await showCelebration(
          context,
          title: context.l10n.wizardDoneTitle,
          message: context.l10n.wizardDoneMessage,
          icon: AppIcons.duoConfetti,
        );
      }

      if (_isLocal) {
        await service.completeLocal(_draft, beforeStart: celebrate);
      } else {
        await service.completeCloud(
          _draft,
          isCreator: _isCreator,
          beforeStart: celebrate,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, context.l10n.wizardSaveError('$e'));
      }
    }
  }

  void _back() {
    if (_index == 0) {
      context.pop();
      return;
    }
    setState(() => _index--);
    _pageController.animateToPage(
      _index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(onboardingDraftHolderProvider);
    if (_saving) {
      return Scaffold(
        body: LoadingView(message: context.l10n.wizardCreating),
      );
    }
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(AppIcons.back),
            onPressed: _back,
          ),
          title: Text(context.l10n.wizardStep(_index + 1, _steps.length)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnimatedProgressBar(
                value: (_index + 1) / _steps.length,
                height: 6,
                duration: const Duration(milliseconds: 400),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [for (final step in _steps) _buildStep(step)],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(
                      _index == _steps.length - 1
                          ? context.l10n.wizardFinish
                          : context.l10n.commonContinue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(_Step step) {
    final d = _draft;
    void touch() => ref.read(onboardingDraftHolderProvider.notifier).touch();
    final l10n = context.l10n;
    final partnerName = d.partner.name.trim().isEmpty
        ? l10n.wizardThePartner
        : d.partner.name.trim();
    return switch (step) {
      _Step.profiles => _ProfilesStep(
        draft: d,
        includePartner: _isLocal,
        includeCoupleName: _isLocal || _isCreator,
        onChanged: touch,
      ),
      _Step.salaryMe => _SalaryStep(
        title: l10n.wizardYourSalary,
        partner: d.me,
        onChanged: touch,
      ),
      _Step.salaryPartner => _SalaryStep(
        title: l10n.wizardPartnerSalary(partnerName),
        partner: d.partner,
        onChanged: touch,
      ),
      _Step.accountsMe => _AccountsStep(
        title: l10n.wizardYourAccounts,
        subtitle: l10n.wizardYourAccountsHint,
        accounts: d.me.accounts,
        onChanged: touch,
      ),
      _Step.accountsPartner => _AccountsStep(
        title: l10n.wizardPartnerAccounts(partnerName),
        subtitle: l10n.wizardPartnerAccountsHint,
        accounts: d.partner.accounts,
        onChanged: touch,
      ),
      _Step.joint => _JointStep(draft: d, onChanged: touch),
      _Step.split => _SplitStep(
        draft: d,
        includePartnerSalary: _isLocal,
        onChanged: touch,
      ),
      _Step.theme => _ThemeStep(draft: d, onChanged: touch),
    };
  }
}

// ======================================================================= step

class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final heading = Text(title, style: context.text.headlineSmall);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        if (reduceMotion)
          heading
        else
          heading.animate().fadeIn().slideX(begin: 0.05, end: 0),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: context.text.bodyMedium?.copyWith(
            color: context.fin.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }
}

class _ProfilesStep extends StatelessWidget {
  const _ProfilesStep({
    required this.draft,
    required this.includePartner,
    required this.includeCoupleName,
    required this.onChanged,
  });

  final OnboardingDraft draft;
  final bool includePartner;
  final bool includeCoupleName;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      title: context.l10n.wizardWhoTitle,
      subtitle: context.l10n.wizardWhoHint,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: draft.me.name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: context.l10n.wizardYourName,
                  prefixIcon: const Icon(AppIcons.user),
                ),
                onChanged: (v) {
                  draft.me.name = v;
                  onChanged();
                },
              ),
              const SizedBox(height: 12),
              IconChoicePicker.avatar(
                selected: draft.me.iconKey,
                tint: context.fin.partnerA,
                onSelected: (key) {
                  draft.me.iconKey = key;
                  onChanged();
                },
              ),
            ],
          ),
        ),
        if (includePartner) ...[
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: draft.partner.name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: context.l10n.wizardPartnerName,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: AppIcon(AppIcons.duoHeart, size: 20),
                    ),
                  ),
                  onChanged: (v) {
                    draft.partner.name = v;
                    onChanged();
                  },
                ),
                const SizedBox(height: 12),
                IconChoicePicker.avatar(
                  selected: draft.partner.iconKey,
                  tint: context.fin.partnerB,
                  onSelected: (key) {
                    draft.partner.iconKey = key;
                    onChanged();
                  },
                ),
              ],
            ),
          ),
        ],
        if (includeCoupleName) ...[
          const SizedBox(height: 14),
          TextFormField(
            initialValue: draft.coupleName,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: context.l10n.wizardCoupleName,
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: AppIcon(AppIcons.duoHouse, size: 20),
              ),
            ),
            onChanged: (v) {
              draft.coupleName = v;
              onChanged();
            },
          ),
        ],
      ],
    );
  }
}

class _SalaryStep extends StatelessWidget {
  const _SalaryStep({
    required this.title,
    required this.partner,
    required this.onChanged,
  });

  final String title;
  final PartnerDraft partner;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final extras = (partner.thirteenth ? 1 : 0) + (partner.fourteenth ? 1 : 0);
    final yearly = partner.salaryCents * (12 + extras);
    return _StepScaffold(
      title: title,
      subtitle: context.l10n.wizardSalaryHint,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EuroField(
                label: context.l10n.wizardNetSalary,
                initialCents: partner.salaryCents,
                onChanged: (c) {
                  partner.salaryCents = c ?? 0;
                  onChanged();
                },
              ),
              const SizedBox(height: 16),
              DayOfMonthField(
                label: context.l10n.incomesPayDayLabel,
                value: partner.payDay,
                onChanged: (d) {
                  partner.payDay = d;
                  onChanged();
                },
              ),
              AppSwitchTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.wizardThirteenth),
                value: partner.thirteenth,
                onChanged: (v) {
                  partner.thirteenth = v;
                  onChanged();
                },
              ),
              AppSwitchTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.wizardFourteenth),
                value: partner.fourteenth,
                onChanged: (v) {
                  partner.fourteenth = v;
                  onChanged();
                },
              ),
              const SizedBox(height: 8),
              EuroField(
                label: context.l10n.wizardVariable,
                initialCents: partner.variableCents,
                helper: context.l10n.wizardVariableHint,
                onChanged: (c) {
                  partner.variableCents = c ?? 0;
                  onChanged();
                },
              ),
            ],
          ),
        ),
        if (partner.salaryCents > 0) ...[
          const SizedBox(height: 14),
          MutedBox(
            child: Row(
              children: [
                AppIcon(
                  AppIcons.duoCalculator,
                  size: 22,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.wizardYearly(
                      Money.formatRounded(yearly),
                      Money.formatRounded((yearly / 12).round()),
                    ),
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AccountsStep extends StatelessWidget {
  const _AccountsStep({
    required this.title,
    required this.subtitle,
    required this.accounts,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final List<AccountDraft> accounts;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      title: title,
      subtitle: subtitle,
      children: [_AccountsEditor(accounts: accounts, onChanged: onChanged)],
    );
  }
}

/// Editor della lista conti (nome, tipo, saldo, visibilità).
class _AccountsEditor extends StatefulWidget {
  const _AccountsEditor({
    required this.accounts,
    required this.onChanged,
    this.joint = false,
  });

  final List<AccountDraft> accounts;
  final VoidCallback onChanged;
  final bool joint;

  @override
  State<_AccountsEditor> createState() => _AccountsEditorState();
}

class _AccountsEditorState extends State<_AccountsEditor> {
  static const _suggestions = [
    AccountType.prepaid,
    AccountType.cash,
    AccountType.investment,
    AccountType.savings,
  ];

  void _changed() {
    setState(() {});
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, a) in widget.accounts.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: ValueKey('name-${a.id}'),
                          initialValue: a.name,
                          decoration: InputDecoration(
                            labelText: context.l10n.accountsNameLabel,
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(12),
                              child: AppIcon(a.type.icon, size: 20),
                            ),
                          ),
                          onChanged: (v) {
                            a.name = v;
                            widget.onChanged();
                          },
                        ),
                      ),
                      if (widget.accounts.length > 1)
                        IconButton(
                          tooltip: context.l10n.commonRemove,
                          onPressed: () {
                            widget.accounts.removeAt(i);
                            _changed();
                          },
                          icon: const Icon(AppIcons.delete),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AccountTypeSelector(
                    value: a.type,
                    allowed: widget.joint
                        ? const [
                            AccountType.checking,
                            AccountType.savings,
                            AccountType.prepaid,
                          ]
                        : AccountType.values,
                    onChanged: (t) {
                      a.type = t;
                      _changed();
                    },
                  ),
                  const SizedBox(height: 12),
                  EuroField(
                    key: ValueKey('balance-${a.id}'),
                    label: a.type.isLiability
                        ? context.l10n.wizardDebtLabel
                        : context.l10n.accountsCurrentBalance,
                    initialCents: a.balanceCents,
                    allowNegative: true,
                    onChanged: (c) {
                      a.balanceCents = c ?? 0;
                      widget.onChanged();
                    },
                  ),
                  if (!widget.joint) ...[
                    const SizedBox(height: 14),
                    Text(
                      context.l10n.accountsVisibility,
                      style: context.text.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    VisibilitySelector(
                      value: a.visibility,
                      onChanged: (v) {
                        a.visibility = v;
                        _changed();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(AppIcons.add),
              label: Text(context.l10n.wizardOtherAccount),
              onPressed: () {
                widget.accounts.add(
                  AccountDraft(name: '', type: AccountType.checking),
                );
                _changed();
              },
            ),
            if (!widget.joint)
              for (final s in _suggestions)
                if (!widget.accounts.any((a) => a.type == s))
                  ActionChip(
                    avatar: AppIcon(s.icon, size: 18),
                    label: Text(s.label),
                    onPressed: () {
                      widget.accounts.add(
                        AccountDraft(
                          name: s.label,
                          type: s,
                          visibility:
                              s == AccountType.investment ||
                                  s == AccountType.savings
                              ? AccountVisibility.balanceOnly
                              : AccountVisibility.transparent,
                        ),
                      );
                      _changed();
                    },
                  ),
          ],
        ),
      ],
    );
  }
}

class _JointStep extends StatefulWidget {
  const _JointStep({required this.draft, required this.onChanged});

  final OnboardingDraft draft;
  final VoidCallback onChanged;

  @override
  State<_JointStep> createState() => _JointStepState();
}

class _JointStepState extends State<_JointStep> {
  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    return _StepScaffold(
      title: context.l10n.wizardJointTitle,
      subtitle: context.l10n.wizardJointHint,
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: AppSwitchTile(
            title: Text(context.l10n.wizardHasJoint),
            value: d.hasJoint,
            onChanged: (v) => setState(() {
              d.hasJoint = v;
              widget.onChanged();
            }),
          ),
        ),
        const SizedBox(height: 12),
        if (d.hasJoint)
          _AccountsEditor(
            accounts: d.jointAccounts,
            joint: true,
            onChanged: widget.onChanged,
          ),
      ],
    );
  }
}

class _SplitStep extends StatefulWidget {
  const _SplitStep({
    required this.draft,
    required this.includePartnerSalary,
    required this.onChanged,
  });

  final OnboardingDraft draft;
  final bool includePartnerSalary;
  final VoidCallback onChanged;

  @override
  State<_SplitStep> createState() => _SplitStepState();
}

class _SplitStepState extends State<_SplitStep> {
  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    int monthly(PartnerDraft p) =>
        p.salaryCents +
        (p.salaryCents * ((p.thirteenth ? 1 : 0) + (p.fourteenth ? 1 : 0)) / 12)
            .round();
    final proportional = widget.includePartnerSalary
        ? SplitCalculator.proportionalRatioABp(
            monthly(d.me),
            monthly(d.partner),
          )
        : null;
    return _StepScaffold(
      title: context.l10n.wizardSplitTitle,
      subtitle: context.l10n.wizardSplitHint,
      children: [
        for (final mode in SplitMode.coupleDefaults)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              border: Border.all(
                color: d.splitMode == mode
                    ? context.colors.primary
                    : Colors.transparent,
                width: 2,
              ),
              onTap: () => setState(() {
                Haptics.selection();
                d.splitMode = mode;
                widget.onChanged();
              }),
              child: Row(
                children: [
                  Icon(switch (mode) {
                    SplitMode.equal => AppIcons.scales,
                    SplitMode.proportional => AppIcons.pie,
                    _ => AppIcons.filters,
                  }, color: context.colors.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mode.label, style: context.text.titleSmall),
                        Text(
                          mode == SplitMode.proportional && proportional != null
                              ? context.l10n.wizardSplitWithSalaries(
                                  SplitCalculator.ratioLabel(proportional),
                                )
                              : mode.description,
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (d.splitMode == mode)
                    Icon(AppIcons.checkCircle, color: context.colors.primary),
                ],
              ),
            ),
          ),
        if (d.splitMode == SplitMode.custom) ...[
          const SizedBox(height: 8),
          Text(
            context.l10n.wizardSplitShares(
              (d.customRatioBp / 100).round(),
              100 - (d.customRatioBp / 100).round(),
            ),
            style: context.text.titleSmall,
          ),
          Slider(
            value: d.customRatioBp / 100,
            min: 0,
            max: 100,
            divisions: 20,
            label: SplitCalculator.ratioLabel(d.customRatioBp),
            onChanged: (v) => setState(() {
              d.customRatioBp = (v * 100).round();
              widget.onChanged();
            }),
          ),
        ],
      ],
    );
  }
}

class _ThemeStep extends ConsumerWidget {
  const _ThemeStep({required this.draft, required this.onChanged});

  final OnboardingDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StepScaffold(
      title: context.l10n.wizardThemeTitle,
      subtitle: context.l10n.wizardThemeHint,
      children: [
        for (final p in PastelPalette.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaletteTile(
              palette: p,
              selected: draft.palette == p,
              onTap: () {
                draft.palette = p;
                ref.read(settingsControllerProvider.notifier).setPalette(p);
                onChanged();
              },
            ),
          ),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: [
            ButtonSegment(
              value: ThemeMode.system,
              label: Text(
                context.l10n.themeModeSystem,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              icon: const Icon(AppIcons.autoMode),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              label: Text(
                context.l10n.themeModeLight,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              icon: const Icon(AppIcons.lightMode),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text(
                context.l10n.themeModeDark,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              icon: const Icon(AppIcons.darkMode),
            ),
          ],
          selected: {draft.themeMode},
          showSelectedIcon: false,
          onSelectionChanged: (s) {
            Haptics.selection();
            draft.themeMode = s.first;
            ref.read(settingsControllerProvider.notifier).setThemeMode(s.first);
            onChanged();
          },
        ),
      ],
    );
  }
}

/// Riquadro di anteprima di una palette pastello (usato anche in Impostazioni).
class PaletteTile extends StatelessWidget {
  const PaletteTile({
    super.key,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final PastelPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = palette.colors(Theme.of(context).brightness);
    return AppCard(
      onTap: onTap,
      border: Border.all(
        color: selected ? context.colors.primary : Colors.transparent,
        width: 2,
      ),
      child: Row(
        children: [
          IconBadge(icon: palette.icon, tint: colors.primary, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(palette.label, style: context.text.titleSmall),
                Text(palette.description, style: context.text.bodySmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final c in [
                      colors.primary,
                      colors.primaryContainer,
                      colors.secondary,
                      colors.tertiary,
                      colors.background,
                    ])
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.colors.outline),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: selected
                ? Icon(
                    AppIcons.checkCircle,
                    key: const ValueKey('on'),
                    color: context.colors.primary,
                  )
                : const SizedBox(key: ValueKey('off'), width: 24),
          ),
        ],
      ),
    );
  }
}
