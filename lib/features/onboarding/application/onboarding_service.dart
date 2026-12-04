import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/icon_keys.dart';
import '../../../core/domain/ids.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/pastel_palette.dart';
import '../../../core/utils/dates.dart';
import '../data/demo_seed.dart';

part 'onboarding_service.g.dart';

/// Conto inserito durante l'onboarding.
class AccountDraft {
  AccountDraft({
    String? id,
    required this.name,
    required this.type,
    this.balanceCents = 0,
    this.visibility = AccountVisibility.transparent,
  }) : id = id ?? Ids.newId();

  final String id;
  String name;
  AccountType type;
  int balanceCents;
  AccountVisibility visibility;
}

/// Profilo e stipendio di un partner durante l'onboarding.
class PartnerDraft {
  PartnerDraft({
    String? id,
    this.name = '',
    this.iconKey = IconKeys.smiley,
    this.salaryCents = 0,
    this.payDay = 27,
    this.thirteenth = true,
    this.fourteenth = false,
    this.variableCents = 0,
    List<AccountDraft>? accounts,
  }) : id = id ?? Ids.newId(),
       accounts =
           accounts ??
           [
             AccountDraft(
               name: L10n.current.draftMainAccount,
               type: AccountType.checking,
             ),
           ];

  String id;
  String name;

  /// Avatar vettoriale (chiave di [IconKeys]).
  String iconKey;
  int salaryCents;
  int payDay;
  bool thirteenth;
  bool fourteenth;
  int variableCents;
  final List<AccountDraft> accounts;

  bool get isValid => name.trim().isNotEmpty;
}

/// Bozza completa dell'onboarding (modificabile passo dopo passo).
class OnboardingDraft {
  OnboardingDraft({String? coupleId}) : coupleId = coupleId ?? Ids.newId();

  String coupleId;
  String coupleName = '';
  final PartnerDraft me = PartnerDraft(iconKey: IconKeys.defaultAvatarA);
  final PartnerDraft partner = PartnerDraft(iconKey: IconKeys.defaultAvatarB);
  SplitMode splitMode = SplitMode.proportional;
  int customRatioBp = 6000;
  bool hasJoint = true;
  final List<AccountDraft> jointAccounts = [
    AccountDraft(name: L10n.current.draftHouseAccount, type: AccountType.checking),
  ];
  PastelPalette palette = PastelPalette.matchaSage;
  ThemeMode themeMode = ThemeMode.system;
}

@Riverpod(keepAlive: true)
OnboardingService onboardingService(Ref ref) => OnboardingService(ref);

/// Crea gli spazi di coppia (demo, locale, cloud) a partire dalla bozza.
class OnboardingService {
  OnboardingService(this._ref);

  final Ref _ref;

  FinanceRepository get _repo => _ref.read(financeRepositoryProvider);

  /// Avvia la demo con 12 mesi di dati realistici.
  Future<void> startDemo() async {
    await _ref.read(sessionControllerProvider.notifier).reset();
    await _ref.read(financeRepositoryProvider).wipeAll();
    final seed = DemoSeed().generate();
    await _ref.read(financeRepositoryProvider).saveBundle(seed.bundle);
    await _ref
        .read(sessionControllerProvider.notifier)
        .start(
          mode: DataMode.demo,
          coupleId: seed.coupleId,
          partnerId: seed.partnerAId,
        );
  }

  /// Completa l'onboarding locale (entrambi i partner sullo stesso telefono).
  /// [beforeStart] viene eseguito prima di attivare la sessione (es. animazione).
  Future<void> completeLocal(
    OnboardingDraft draft, {
    Future<void> Function()? beforeStart,
  }) async {
    await _repo.wipeAll();
    final bundle = buildBundle(draft, includePartner: true, createCouple: true);
    await _ref
        .read(sessionControllerProvider.notifier)
        .prepare(
          mode: DataMode.local,
          coupleId: draft.coupleId,
          partnerId: draft.me.id,
        );
    await _ref.read(financeRepositoryProvider).saveBundle(bundle);
    await _applyAppearance(draft);
    await beforeStart?.call();
    await _ref
        .read(sessionControllerProvider.notifier)
        .start(
          mode: DataMode.local,
          coupleId: draft.coupleId,
          partnerId: draft.me.id,
        );
  }

  /// Completa l'onboarding cloud: ognuno configura solo i propri dati.
  /// Il partner che crea lo spazio imposta anche conti cointestati e regole.
  Future<void> completeCloud(
    OnboardingDraft draft, {
    required bool isCreator,
    Future<void> Function()? beforeStart,
  }) async {
    final repo = _ref.read(financeRepositoryProvider);
    final existingCouple = await repo.getCouple(draft.coupleId);
    final partners = await repo.getPartners(draft.coupleId);
    final mine = partners.where((p) => p.id == draft.me.id).firstOrNull;

    final bundle = buildBundle(
      draft,
      includePartner: false,
      createCouple: false,
      includeJoint: isCreator,
      existingPartner: mine,
    );
    await repo.saveBundle(bundle);
    if (isCreator && existingCouple != null) {
      await repo.saveCouple(
        existingCouple.copyWith(
          name: draft.coupleName.trim().isEmpty
              ? existingCouple.name
              : draft.coupleName.trim(),
          splitMode: draft.splitMode,
          splitRatioABp: draft.customRatioBp,
        ),
      );
    }
    await _applyAppearance(draft);
    await beforeStart?.call();
    await _ref
        .read(sessionControllerProvider.notifier)
        .start(
          mode: DataMode.cloud,
          coupleId: draft.coupleId,
          partnerId: draft.me.id,
        );
  }

  Future<void> _applyAppearance(OnboardingDraft draft) async {
    final settings = _ref.read(settingsControllerProvider.notifier);
    await settings.setPalette(draft.palette);
    await settings.setThemeMode(draft.themeMode);
    await NotificationService.instance.requestPermission();
  }

  /// Converte la bozza in entità di dominio.
  EntityBundle buildBundle(
    OnboardingDraft draft, {
    required bool includePartner,
    required bool createCouple,
    bool includeJoint = true,
    Partner? existingPartner,
  }) {
    final now = DateTime.now();
    final today = Dates.today();
    final coupleId = draft.coupleId;

    final partners = <Partner>[];
    final accounts = <Account>[];
    final incomes = <Income>[];

    void addPartner(PartnerDraft p, PartnerRole role, {Partner? existing}) {
      final fallbackName = role == PartnerRole.a
          ? L10n.current.profilePartnerA
          : L10n.current.profilePartnerB;
      final resolvedName = p.name.trim().isEmpty ? fallbackName : p.name.trim();
      partners.add(
        existing?.copyWith(displayName: resolvedName, iconKey: p.iconKey) ??
            Partner(
              id: p.id,
              coupleId: coupleId,
              displayName: resolvedName,
              iconKey: p.iconKey,
              colorIndex: role.index,
              role: role,
              createdAt: now,
              updatedAt: now,
            ),
      );
      final validAccounts = p.accounts
          .where((a) => a.name.trim().isNotEmpty)
          .toList();
      var order = 0;
      for (final a in validAccounts) {
        accounts.add(
          Account(
            id: a.id,
            coupleId: coupleId,
            ownerId: p.id,
            isJoint: false,
            name: a.name.trim(),
            type: a.type,
            visibility: a.visibility,
            openingBalanceCents: a.balanceCents,
            openingDate: today,
            colorIndex: role.index,
            sortOrder: order++,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      final mainAccount =
          validAccounts
              .where((a) => a.type == AccountType.checking)
              .firstOrNull ??
          validAccounts.firstOrNull;
      final clampedPayDay = p.payDay.clamp(1, 31);
      if (p.salaryCents > 0) {
        incomes.add(
          Income(
            id: Ids.newId(),
            coupleId: coupleId,
            partnerId: p.id,
            seriesId: Ids.newId(),
            label: IncomeKind.salary.label,
            kind: IncomeKind.salary,
            amountCents: p.salaryCents,
            payDay: clampedPayDay,
            accountId: mainAccount?.id,
            hasThirteenth: p.thirteenth,
            thirteenthMonth: 12,
            hasFourteenth: p.fourteenth,
            fourteenthMonth: 7,
            amortizeExtras: true,
            autoPost: true,
            validFrom: DateTime(today.year, today.month),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      if (p.variableCents > 0) {
        incomes.add(
          Income(
            id: Ids.newId(),
            coupleId: coupleId,
            partnerId: p.id,
            seriesId: Ids.newId(),
            label: L10n.current.onboardingVariableIncome,
            kind: IncomeKind.variable,
            amountCents: p.variableCents,
            payDay: 15,
            accountId: mainAccount?.id,
            hasThirteenth: false,
            thirteenthMonth: 12,
            hasFourteenth: false,
            fourteenthMonth: 7,
            amortizeExtras: false,
            autoPost: false,
            validFrom: DateTime(today.year, today.month),
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
    }

    final myRole = existingPartner?.role ?? PartnerRole.a;
    addPartner(draft.me, myRole, existing: existingPartner);
    if (includePartner) addPartner(draft.partner, PartnerRole.b);

    if (includeJoint && draft.hasJoint) {
      var order = 0;
      for (final a in draft.jointAccounts) {
        if (a.name.trim().isEmpty) continue;
        accounts.add(
          Account(
            id: a.id,
            coupleId: coupleId,
            isJoint: true,
            name: a.name.trim(),
            type: a.type,
            visibility: AccountVisibility.transparent,
            openingBalanceCents: a.balanceCents,
            openingDate: today,
            colorIndex: 6,
            sortOrder: order++,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
    }

    final meName = draft.me.name.trim().isEmpty
        ? L10n.current.profilePartnerA
        : draft.me.name.trim();
    final partnerName = draft.partner.name.trim().isEmpty
        ? L10n.current.profilePartnerB
        : draft.partner.name.trim();
    final couples = createCouple
        ? [
            Couple(
              id: coupleId,
              name: draft.coupleName.trim().isEmpty
                  ? '$meName & $partnerName'
                  : draft.coupleName.trim(),
              inviteCode: Ids.inviteCode(),
              splitMode: draft.splitMode,
              splitRatioABp: draft.customRatioBp,
              safetyBufferBp: 1000,
              createdAt: now,
              updatedAt: now,
            ),
          ]
        : <Couple>[];

    return EntityBundle(
      couples: couples,
      partners: partners,
      accounts: accounts,
      incomes: incomes,
    );
  }
}
