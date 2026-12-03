import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/pastel_palette.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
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
        if (!d.me.isValid) return 'Inserisci il tuo nome';
        if (_isLocal && !d.partner.isValid) {
          return 'Inserisci il nome del partner';
        }
      case _Step.accountsMe:
        if (d.me.accounts.every((a) => a.name.trim().isEmpty)) {
          return 'Aggiungi almeno un conto';
        }
      case _Step.accountsPartner:
        if (d.partner.accounts.every((a) => a.name.trim().isEmpty)) {
          return 'Aggiungi almeno un conto del partner';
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
          title: 'Tutto pronto!',
          message: 'Il vostro spazio di coppia è configurato. Potete modificare tutto dalle Impostazioni.',
          emoji: '🥂',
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
        showSnack(context, 'Errore durante il salvataggio: $e');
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
      return const Scaffold(
        body: LoadingView(message: 'Creo il vostro spazio di coppia…'),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _back,
        ),
        title: Text('Passo ${_index + 1} di ${_steps.length}'),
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
                        ? 'Completa configurazione'
                        : 'Continua',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(_Step step) {
    final d = _draft;
    void touch() => ref.read(onboardingDraftHolderProvider.notifier).touch();
    final partnerName = d.partner.name.trim().isEmpty
        ? 'il partner'
        : d.partner.name.trim();
    return switch (step) {
      _Step.profiles => _ProfilesStep(
        draft: d,
        includePartner: _isLocal,
        includeCoupleName: _isLocal || _isCreator,
        onChanged: touch,
      ),
      _Step.salaryMe => _SalaryStep(
        title: 'Il tuo stipendio',
        partner: d.me,
        onChanged: touch,
      ),
      _Step.salaryPartner => _SalaryStep(
        title: 'Lo stipendio di $partnerName',
        partner: d.partner,
        onChanged: touch,
      ),
      _Step.accountsMe => _AccountsStep(
        title: 'I tuoi conti',
        subtitle: 'Conto principale, carte, contanti, conto titoli… e chi può vederli.',
        accounts: d.me.accounts,
        onChanged: touch,
      ),
      _Step.accountsPartner => _AccountsStep(
        title: 'I conti di $partnerName',
        subtitle: 'In modalità locale potete configurarli entrambi da qui.',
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          title,
          style: context.text.headlineSmall,
        ).animate().fadeIn().slideX(begin: 0.05, end: 0),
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
      title: 'Chi siete?',
      subtitle: 'Nome ed emoji vi identificano in tutta l\'app ("Mio", "Tuo", "Nostro").',
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: draft.me.name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Il tuo nome',
                  prefixIcon: Icon(Icons.person_rounded),
                ),
                onChanged: (v) {
                  draft.me.name = v;
                  onChanged();
                },
              ),
              const SizedBox(height: 12),
              EmojiPicker(
                selected: draft.me.emoji,
                onSelected: (e) {
                  draft.me.emoji = e;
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
                  decoration: const InputDecoration(
                    labelText: 'Nome del partner',
                    prefixIcon: Icon(Icons.favorite_rounded),
                  ),
                  onChanged: (v) {
                    draft.partner.name = v;
                    onChanged();
                  },
                ),
                const SizedBox(height: 12),
                EmojiPicker(
                  selected: draft.partner.emoji,
                  onSelected: (e) {
                    draft.partner.emoji = e;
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
            decoration: const InputDecoration(
              labelText: 'Nome dello spazio di coppia (opzionale)',
              prefixIcon: Icon(Icons.home_rounded),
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
      subtitle: 'Netto mensile, giorno di accredito e mensilità aggiuntive. Un aumento futuro non modificherà lo storico.',
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EuroField(
                label: 'Stipendio netto mensile',
                initialCents: partner.salaryCents,
                onChanged: (c) {
                  partner.salaryCents = c ?? 0;
                  onChanged();
                },
              ),
              const SizedBox(height: 16),
              DayOfMonthField(
                label: 'Giorno di accredito',
                value: partner.payDay,
                onChanged: (d) {
                  partner.payDay = d;
                  onChanged();
                },
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('13ª mensilità (dicembre)'),
                value: partner.thirteenth,
                onChanged: (v) {
                  partner.thirteenth = v;
                  onChanged();
                },
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('14ª mensilità (luglio)'),
                value: partner.fourteenth,
                onChanged: (v) {
                  partner.fourteenth = v;
                  onChanged();
                },
              ),
              const SizedBox(height: 8),
              EuroField(
                label: 'Entrate variabili (media mensile, opzionale)',
                initialCents: partner.variableCents,
                helper: 'Freelance, straordinari, affitti…',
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
                const Icon(Icons.calculate_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Netto annuo ${Money.formatRounded(yearly)} · equivalente mensile ${Money.formatRounded((yearly / 12).round())}',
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
    ('Carta prepagata', AccountType.prepaid),
    ('Contanti', AccountType.cash),
    ('Conto titoli / PAC', AccountType.investment),
    ('Conto deposito', AccountType.savings),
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
                            labelText: 'Nome conto',
                            prefixIcon: Icon(a.type.icon),
                          ),
                          onChanged: (v) {
                            a.name = v;
                            widget.onChanged();
                          },
                        ),
                      ),
                      if (widget.accounts.length > 1)
                        IconButton(
                          tooltip: 'Rimuovi',
                          onPressed: () {
                            widget.accounts.removeAt(i);
                            _changed();
                          },
                          icon: const Icon(Icons.delete_outline_rounded),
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
                        ? 'Debito residuo (in negativo, es. -4800)'
                        : 'Saldo attuale',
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
                      'Visibilità per il partner',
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
              avatar: const Icon(Icons.add_rounded),
              label: const Text('Altro conto'),
              onPressed: () {
                widget.accounts.add(
                  AccountDraft(name: '', type: AccountType.checking),
                );
                _changed();
              },
            ),
            if (!widget.joint)
              for (final s in _suggestions)
                if (!widget.accounts.any((a) => a.type == s.$2))
                  ActionChip(
                    avatar: Icon(s.$2.icon, size: 18),
                    label: Text(s.$1),
                    onPressed: () {
                      widget.accounts.add(
                        AccountDraft(
                          name: s.$1,
                          type: s.$2,
                          visibility:
                              s.$2 == AccountType.investment ||
                                  s.$2 == AccountType.savings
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
      title: 'Il conto "Nostro"',
      subtitle: 'Un conto cointestato per affitto, bollette e spesa: sempre trasparente per entrambi.',
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: SwitchListTile.adaptive(
            title: const Text('Abbiamo un conto cointestato'),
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
      title: 'Come dividete le spese comuni?',
      subtitle: 'È la regola predefinita: potrete sceglierne un\'altra per ogni singola spesa.',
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
                    SplitMode.equal => Icons.balance_rounded,
                    SplitMode.proportional => Icons.pie_chart_rounded,
                    _ => Icons.tune_rounded,
                  }, color: context.colors.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mode.label, style: context.text.titleSmall),
                        Text(
                          mode == SplitMode.proportional && proportional != null
                              ? 'Con i vostri stipendi: ${SplitCalculator.ratioLabel(proportional)}'
                              : mode.description,
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (d.splitMode == mode)
                    Icon(
                      Icons.check_circle_rounded,
                      color: context.colors.primary,
                    ),
                ],
              ),
            ),
          ),
        if (d.splitMode == SplitMode.custom) ...[
          const SizedBox(height: 8),
          Text(
            'Quota tua: ${(d.customRatioBp / 100).round()}% · partner: ${100 - (d.customRatioBp / 100).round()}%',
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
      title: 'Scegliete il vostro stile',
      subtitle: 'Cinque palette pastello, ognuna con variante chiara e scura. L\'anteprima è dal vivo.',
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
          segments: const [
            ButtonSegment(
              value: ThemeMode.light,
              label: Text('Chiaro'),
              icon: Icon(Icons.light_mode_rounded),
            ),
            ButtonSegment(
              value: ThemeMode.system,
              label: Text('Auto'),
              icon: Icon(Icons.brightness_auto_rounded),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              label: Text('Scuro'),
              icon: Icon(Icons.dark_mode_rounded),
            ),
          ],
          selected: {draft.themeMode},
          onSelectionChanged: (s) {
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
      onTap: () {
        Haptics.selection();
        onTap();
      },
      border: Border.all(
        color: selected ? context.colors.primary : Colors.transparent,
        width: 2,
      ),
      child: Row(
        children: [
          Text(palette.emoji, style: const TextStyle(fontSize: 26)),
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
                    Icons.check_circle_rounded,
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
