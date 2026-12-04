import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../l10n/l10n.dart';
import '../utils/dates.dart';
import 'entities/entities.dart';
import 'enums.dart';
import 'macroarea.dart';
import 'portfolio.dart';
import 'split_calculator.dart';

/// Livello di accesso del visualizzatore a un conto.
enum AccountAccess { full, balanceOnly, hidden }

/// Fotografia immutabile di tutti i dati della coppia, filtrata secondo la
/// matrice privacy "Mio, Tuo, Nostro" per il partner che sta guardando.
///
/// In locale/demo il dispositivo possiede tutti i dati ed è questa classe a
/// nascondere quelli privati; in cloud le regole di sicurezza di Firestore
/// filtrano già a monte e questo filtro fa da seconda linea di difesa.
class FinanceData {
  FinanceData({
    required this.mode,
    required this.viewerId,
    required this.couple,
    required List<Partner> partners,
    required this.allAccounts,
    required this.allTransactions,
    required this.incomes,
    required this.allRecurring,
    required this.allScheduled,
    required this.allGoals,
    required this.allReceipts,
    required this.allWishlist,
    this.allHoldings = const [],
    this.confirmations = const [],
    this.allCategoryBudgets = const [],
    this.quotes = const {},
    DateTime? now,
  }) : partners = [...partners]
         ..sort((a, b) => a.role.index.compareTo(b.role.index)),
       now = now ?? DateTime.now();

  final DataMode mode;
  final String viewerId;
  final Couple couple;
  final List<Partner> partners;
  final List<Account> allAccounts;
  final List<FinTransaction> allTransactions;
  final List<Income> incomes;
  final List<RecurringRule> allRecurring;
  final List<ScheduledExpense> allScheduled;
  final List<Goal> allGoals;
  final List<Receipt> allReceipts;
  final List<WishlistItem> allWishlist;

  /// Posizioni dei Conti Titoli presenti sul telefono.
  final List<Holding> allHoldings;

  /// Stipendi confermati (importo netto reale del mese).
  final List<IncomeConfirmation> confirmations;

  /// Soglie mensili per macroarea (di coppia o personali).
  final List<CategoryBudget> allCategoryBudgets;

  /// Quotazioni e tassi di cambio in cache (chiave: ticker o `FX:<valuta>`).
  final Map<String, MarketQuote> quotes;
  final DateTime now;

  DateTime get today => Dates.dateOnly(now);

  // --------------------------------------------------------------- partner
  late final Partner me =
      partners.firstWhereOrNull((p) => p.id == viewerId) ?? partners.first;

  late final Partner? other = partners.firstWhereOrNull((p) => p.id != me.id);

  Partner? get partnerA =>
      partners.firstWhereOrNull((p) => p.role == PartnerRole.a);
  Partner? get partnerB =>
      partners.firstWhereOrNull((p) => p.role == PartnerRole.b);

  bool get isPaired => other != null;

  late final Map<String, Partner> _partnerById = {
    for (final p in partners) p.id: p,
  };

  Partner? partnerById(String? id) => id == null ? null : _partnerById[id];

  String nameOf(String? partnerId) =>
      partnerById(partnerId)?.displayName ?? L10n.current.commonPartner;

  /// Partner di riferimento per un ambito (null = coppia).
  Partner? partnerForScope(BudgetScope scope) => switch (scope) {
    BudgetScope.me => me,
    BudgetScope.partner => other,
    BudgetScope.couple => null,
  };

  String scopeLabel(BudgetScope scope) => switch (scope) {
    BudgetScope.me => me.displayName,
    BudgetScope.partner => other?.displayName ?? L10n.current.commonPartner,
    BudgetScope.couple => L10n.current.scopeCouple,
  };

  // --------------------------------------------------------------- privacy
  late final Map<String, Account> accountById = {
    for (final a in allAccounts) a.id: a,
  };

  /// Conti visibili indicizzati per id (esclusi i conti privati del partner):
  /// i motori usano questa mappa così Locale/Demo e Cloud coincidono sempre.
  late final Map<String, Account> visibleAccountById = {
    for (final a in accounts) a.id: a,
  };

  AccountAccess accessFor(Account account) {
    if (account.isJoint || account.ownerId == viewerId) {
      return AccountAccess.full;
    }
    return switch (account.visibility) {
      AccountVisibility.transparent => AccountAccess.full,
      AccountVisibility.balanceOnly => AccountAccess.balanceOnly,
      AccountVisibility.private => AccountAccess.hidden,
    };
  }

  bool _hasFullAccess(String? accountId) {
    if (accountId == null) return false;
    final account = accountById[accountId];
    return account != null && accessFor(account) == AccountAccess.full;
  }

  /// Conti visibili (anche archiviati) — esclusi i conti privati del partner.
  late final List<Account> accounts = allAccounts
      .where((a) => accessFor(a) != AccountAccess.hidden)
      .sorted(_accountOrder);

  /// Conti aperti e visibili.
  late final List<Account> activeAccounts = accounts
      .where((a) => !a.isArchived)
      .toList();

  /// Conti su cui il visualizzatore può registrare movimenti (propri + cointestati).
  late final List<Account> writableAccounts = activeAccounts
      .where(
        (a) => a.isJoint || a.ownerId == viewerId || mode != DataMode.cloud,
      )
      .toList();

  static int _accountOrder(Account a, Account b) {
    if (a.isJoint != b.isJoint) return a.isJoint ? 1 : -1;
    final order = a.sortOrder.compareTo(b.sortOrder);
    return order != 0 ? order : a.createdAt.compareTo(b.createdAt);
  }

  List<Account> accountsOf(String? partnerId, {bool includeArchived = false}) =>
      (includeArchived ? accounts : activeAccounts)
          .where((a) => !a.isJoint && a.ownerId == partnerId)
          .toList();

  List<Account> get jointAccounts =>
      activeAccounts.where((a) => a.isJoint).toList();

  /// Nome del conto rispettando la privacy (i conti nascosti restano anonimi).
  String accountLabel(String? accountId) {
    if (accountId == null) return '—';
    final account = accountById[accountId];
    if (account == null) return L10n.current.accountUnavailable;
    if (accessFor(account) == AccountAccess.hidden) {
      return L10n.current.accountPrivateOf(nameOf(account.ownerId));
    }
    return account.name;
  }

  bool canSeeTransaction(FinTransaction t) {
    if (t.partnerId == viewerId) return true;
    // Un versamento/prelievo su un obiettivo privato del partner non deve
    // svelarne il nome nemmeno se transita da un conto trasparente.
    if (t.goalId != null) {
      final goal = _goalById[t.goalId];
      if (goal != null && !_canSeeGoal(goal)) return false;
    }
    if (t.isShared || t.kind == TxKind.settlement) return true;
    if (_hasFullAccess(t.accountId) || _hasFullAccess(t.toAccountId)) {
      return true;
    }
    if (t.goalId != null) {
      final goal = _goalById[t.goalId];
      if (goal != null && _canSeeGoal(goal)) return true;
    }
    return false;
  }

  bool _canSeeGoal(Goal g) =>
      g.ownerId == null || g.ownerId == viewerId || !g.isPrivate;

  bool _canSeeCategoryBudget(CategoryBudget b) =>
      b.deletedAt == null &&
      (b.ownerId == null || b.ownerId == viewerId || !b.isPrivate);

  /// Movimenti visibili, dal più recente.
  late final List<FinTransaction> transactions = allTransactions
      .where(canSeeTransaction)
      .toList();

  late final Map<String, FinTransaction> _txById = {
    for (final t in allTransactions) t.id: t,
  };

  late final List<Goal> goals = allGoals.where(_canSeeGoal).toList();

  /// Soglie mensili per macroarea visibili al visualizzatore.
  late final List<CategoryBudget> categoryBudgets = allCategoryBudgets
      .where(_canSeeCategoryBudget)
      .toList();

  /// Soglie applicabili all'ambito [scope] (coppia o singolo partner).
  List<CategoryBudget> categoryBudgetsForScope(BudgetScope scope) {
    final partner = partnerForScope(scope);
    if (partner == null) {
      return categoryBudgets.where((b) => b.isCouple).toList();
    }
    return categoryBudgets.where((b) => b.ownerId == partner.id).toList();
  }

  CategoryBudget? categoryBudgetFor(Macroarea m, BudgetScope scope) {
    final partner = partnerForScope(scope);
    return categoryBudgets.firstWhereOrNull(
      (b) =>
          b.category == m.name &&
          (partner == null ? b.isCouple : b.ownerId == partner.id),
    );
  }

  late final Map<String, Goal> _goalById = {for (final g in allGoals) g.id: g};

  Goal? goalById(String? id) => id == null ? null : _goalById[id];

  late final List<RecurringRule> recurring = allRecurring
      .where(
        (r) =>
            r.ownerId == null ||
            r.ownerId == viewerId ||
            r.isShared ||
            _hasFullAccess(r.accountId),
      )
      .toList();

  late final List<ScheduledExpense> scheduled = allScheduled
      .where(
        (s) =>
            s.ownerId == null ||
            s.ownerId == viewerId ||
            s.isShared ||
            _hasFullAccess(s.accountId),
      )
      .toList();

  late final Set<String> _visibleTxIds = {for (final t in transactions) t.id};

  late final List<Receipt> receipts = allReceipts
      .where(
        (r) =>
            r.ownerId == viewerId ||
            (r.transactionId != null &&
                _visibleTxIds.contains(r.transactionId)),
      )
      .toList();

  late final List<WishlistItem> wishlist = allWishlist
      .where(
        (w) =>
            w.forPartnerId == null ||
            w.forPartnerId != viewerId ||
            w.addedBy == viewerId,
      )
      .toList();

  FinTransaction? transactionById(String? id) => id == null ? null : _txById[id];

  /// Vero se il partner indicato ha conti non completamente visibili.
  bool isPartialFor(String? partnerId) {
    if (partnerId == null) {
      return allAccounts.any((a) => accessFor(a) != AccountAccess.full);
    }
    if (partnerId == viewerId) return false;
    return allAccounts.any(
      (a) => a.ownerId == partnerId && accessFor(a) != AccountAccess.full,
    );
  }

  // --------------------------------------------------------------- saldi
  /// Saldo di ogni conto: apertura + effetto di tutti i movimenti.
  ///
  /// È la stessa formula con cui il SyncEngine pubblica su Firestore il saldo
  /// attuale (`balance_cache_cents`) dei conti del proprietario: il partner
  /// vede così, per i conti "Solo saldo", esattamente lo stesso totale.
  static Map<String, int> computeBalances(
    Iterable<Account> accounts,
    Iterable<FinTransaction> transactions,
  ) {
    final map = {for (final a in accounts) a.id: a.openingBalanceCents};
    for (final t in transactions) {
      if (map.containsKey(t.accountId)) {
        map[t.accountId] = map[t.accountId]! + t.effectOn(t.accountId);
      }
      final to = t.toAccountId;
      if (to != null && to != t.accountId && map.containsKey(to)) {
        map[to] = map[to]! + t.effectOn(to);
      }
    }
    return map;
  }

  late final Map<String, int> _computedBalances = computeBalances(
    allAccounts,
    allTransactions,
  );

  /// Saldo attuale: liquidità del conto più il controvalore dei titoli.
  ///
  /// In cloud i conti "Solo saldo" del partner usano il saldo pubblicato dal
  /// telefono del proprietario (titoli inclusi), perché movimenti e posizioni
  /// non arrivano al dispositivo (le regole di Firestore li bloccano).
  int balanceOf(String accountId) {
    final account = accountById[accountId];
    if (account == null) return 0;
    if (_usesPublishedBalance(account)) {
      return account.balanceCacheCents ?? _computedBalances[accountId] ?? 0;
    }
    return cashBalanceOf(accountId) + holdingsValueOf(accountId);
  }

  bool _usesPublishedBalance(Account account) =>
      mode == DataMode.cloud && accessFor(account) != AccountAccess.full;

  /// Liquidità del conto (apertura + movimenti), senza i titoli.
  int cashBalanceOf(String accountId) {
    final account = accountById[accountId];
    if (account == null) return 0;
    if (_usesPublishedBalance(account)) return balanceOf(accountId);
    return _computedBalances[accountId] ?? account.openingBalanceCents;
  }

  /// Saldo di un conto alla fine del giorno [date] (per lo storico).
  int balanceAt(Account account, DateTime date) {
    final day = Dates.dateOnly(date);
    if (Dates.dateOnly(account.openingDate).isAfter(day)) return 0;
    if (_usesPublishedBalance(account)) return balanceOf(account.id);
    if (!day.isBefore(today)) return balanceOf(account.id);
    var balance = account.openingBalanceCents;
    for (final t in allTransactions) {
      if (Dates.dateOnly(t.occurredOn).isAfter(day)) continue;
      if (t.accountId == account.id || t.toAccountId == account.id) {
        balance += t.effectOn(account.id);
      }
    }
    return balance + _holdingsValueAt(account.id, day);
  }

  // --------------------------------------------------------------- titoli
  late final Map<String, List<Holding>> _holdingsByAccount = groupBy(
    allHoldings.where((h) => h.deletedAt == null),
    (Holding h) => h.accountId,
  );

  late final List<FinTransaction> _trades = allTransactions
      .where((t) => t.isTrade)
      .toList();

  final Map<String, PortfolioSummary> _portfolioCache = {};

  /// Posizioni visibili (il partner le vede solo se vede il conto per
  /// intero: "Solo saldo" mostra il totale ma non gli strumenti).
  late final List<Holding> holdings = allHoldings
      .where((h) => h.deletedAt == null && _hasFullAccess(h.accountId))
      .toList();

  List<Holding> holdingsOf(String accountId) => _hasFullAccess(accountId)
      ? (_holdingsByAccount[accountId] ?? const [])
      : const [];

  late final Map<String, Holding> _holdingById = {
    for (final h in allHoldings) h.id: h,
  };

  Holding? holdingById(String? id) => id == null ? null : _holdingById[id];

  HoldingValuation valuationOf(Holding h) => PortfolioMath.value(h, quotes);

  /// Riepilogo del portafoglio di un conto (vuoto se non visibile).
  PortfolioSummary portfolioOf(String accountId) {
    if (!_hasFullAccess(accountId)) return PortfolioSummary.empty;
    return _summaryOf(accountId);
  }

  PortfolioSummary _summaryOf(String accountId) => _portfolioCache.putIfAbsent(
    accountId,
    () => PortfolioMath.summarize(
      _holdingsByAccount[accountId] ?? const [],
      quotes,
    ),
  );

  /// Controvalore dei titoli di un conto. Conta anche per i conti "Solo
  /// saldo" (fa parte del saldo mostrato al partner), mai per quelli privati.
  int holdingsValueOf(String accountId) {
    final account = accountById[accountId];
    if (account == null || accessFor(account) == AccountAccess.hidden) {
      return 0;
    }
    return _summaryOf(accountId).valueCents;
  }

  /// Compravendite registrate su una posizione, dalla più recente.
  List<FinTransaction> tradesOf(String holdingId) =>
      _trades.where((t) => t.holdingId == holdingId).toList();

  int _holdingsValueAt(String accountId, DateTime day) {
    var total = 0;
    for (final h in _holdingsByAccount[accountId] ?? const <Holding>[]) {
      final qty = PortfolioMath.quantityAt(h, day, _trades);
      if (qty <= PortfolioMath.epsilon) continue;
      total += PortfolioMath.value(
        h.copyWith(quantity: qty),
        quotes,
      ).valueCents;
    }
    return total;
  }

  /// Vero se ci sono strumenti con ticker da aggiornare (solo conti visibili:
  /// i titoli su conti privati del partner non partono in rete in locale/demo).
  bool get hasQuotedHoldings => allHoldings.any(
    (h) =>
        h.deletedAt == null &&
        h.hasTicker &&
        accountById[h.accountId] != null &&
        accessFor(accountById[h.accountId]!) != AccountAccess.hidden,
  );

  int totalBalance(Iterable<Account> list) =>
      list.fold(0, (sum, a) => sum + balanceOf(a.id));

  // --------------------------------------------------------------- obiettivi
  late final Map<String, int> _goalSaved = () {
    final map = {for (final g in allGoals) g.id: g.initialSavedCents};
    for (final t in allTransactions) {
      final id = t.goalId;
      if (id == null || !map.containsKey(id)) continue;
      if (t.kind == TxKind.goalDeposit) map[id] = map[id]! + t.amountCents;
      if (t.kind == TxKind.goalWithdrawal) map[id] = map[id]! - t.amountCents;
    }
    return map;
  }();

  int savedFor(Goal goal) => _goalSaved[goal.id] ?? goal.initialSavedCents;

  int goalSavedAt(Goal goal, DateTime date) {
    final day = Dates.dateOnly(date);
    if (Dates.dateOnly(goal.createdAt).isAfter(day)) return 0;
    var saved = goal.initialSavedCents;
    for (final t in allTransactions) {
      if (t.goalId != goal.id || Dates.dateOnly(t.occurredOn).isAfter(day)) {
        continue;
      }
      if (t.kind == TxKind.goalDeposit) saved += t.amountCents;
      if (t.kind == TxKind.goalWithdrawal) saved -= t.amountCents;
    }
    return saved;
  }

  List<FinTransaction> contributionsFor(Goal goal) => allTransactions
      .where((t) => t.goalId == goal.id && t.kind.isGoal)
      .toList();

  // --------------------------------------------------------------- entrate
  List<Income> incomesOf(String partnerId) =>
      incomes.where((i) => i.partnerId == partnerId).toList();

  /// Versioni correnti (una per serie) delle entrate di un partner.
  List<Income> currentIncomesOf(String partnerId, {DateTime? on}) {
    final day = Dates.dateOnly(on ?? now);
    final bySeries = groupBy(incomesOf(partnerId), (Income i) => i.seriesId);
    final result = <Income>[];
    for (final versions in bySeries.values) {
      final sorted = versions.sorted(
        (a, b) => b.validFrom.compareTo(a.validFrom),
      );
      final valid = sorted.firstWhereOrNull((v) => v.isValidOn(day));
      if (valid != null) {
        result.add(valid);
      } else if (sorted.first.validFrom.isAfter(day)) {
        // Entrata futura (es. aumento dal mese prossimo): non conta oggi.
        continue;
      }
    }
    return result;
  }

  /// Versioni delle entrate di un partner valide nel mese [month] (una per
  /// serie, con la stessa risoluzione usata da [monthlyIncomeOf]).
  List<Income> incomesForMonth(String partnerId, DateTime month) {
    final bySeries = groupBy(incomesOf(partnerId), (Income i) => i.seriesId);
    final result = <Income>[];
    for (final versions in bySeries.values) {
      final v = _versionForMonth(versions, month);
      if (v != null) result.add(v);
    }
    return result;
  }

  /// Versione della serie valida nel mese (quella attiva al giorno di paga).
  Income? _versionForMonth(List<Income> versions, DateTime month) {
    final sorted = versions.sorted(
      (a, b) => b.validFrom.compareTo(a.validFrom),
    );
    for (final v in sorted) {
      final payDate = Dates.clampedDay(month.year, month.month, v.payDay);
      if (v.isValidOn(payDate)) return v;
    }
    return sorted.firstWhereOrNull((v) => v.overlapsMonth(month));
  }

  // ------------------------------------------------- stipendi confermati
  late final Map<String, IncomeConfirmation> _confirmationByKey = {
    for (final c in confirmations)
      if (c.deletedAt == null) confirmationKey(c.seriesId, c.month): c,
  };

  /// Chiave "serie|mese" di una conferma.
  static String confirmationKey(String seriesId, DateTime month) =>
      '$seriesId|${Dates.iso(Dates.startOfMonth(month))}';

  IncomeConfirmation? confirmationFor(String seriesId, DateTime month) =>
      _confirmationByKey[confirmationKey(seriesId, month)];

  /// Serie e mesi già confermati: la registrazione automatica li salta.
  Set<String> get confirmedIncomeKeys => _confirmationByKey.keys.toSet();

  /// Entrata di una versione nel mese: l'importo atteso, oppure quello reale
  /// se lo stipendio del mese è stato confermato (la differenza rispetto
  /// all'atteso si somma, così 13ª/14ª "spalmate" restano coerenti).
  int incomeAmountForMonth(
    Income v,
    DateTime month, {
    bool amortized = true,
    bool useConfirmed = true,
  }) {
    final expected = v.amountForMonth(month, amortized: amortized);
    if (!useConfirmed) return expected;
    final c = confirmationFor(v.seriesId, month);
    if (c == null) return expected;
    if (!c.isReceived) return 0;
    return math.max(0, expected + c.amountCents - c.expectedCents);
  }

  /// Entrate mensili per un partner nel mese indicato (reali se confermate).
  int monthlyIncomeOf(
    String partnerId,
    DateTime month, {
    bool amortized = true,
    bool useConfirmed = true,
  }) {
    final bySeries = groupBy(incomesOf(partnerId), (Income i) => i.seriesId);
    var total = 0;
    for (final versions in bySeries.values) {
      final v = _versionForMonth(versions, month);
      if (v != null) {
        total += incomeAmountForMonth(
          v,
          month,
          amortized: amortized,
          useConfirmed: useConfirmed,
        );
      }
    }
    return total;
  }

  int monthlyIncomeForScope(
    BudgetScope scope,
    DateTime month, {
    bool amortized = true,
  }) {
    final partner = partnerForScope(scope);
    if (partner != null) {
      return monthlyIncomeOf(partner.id, month, amortized: amortized);
    }
    return partners.fold(
      0,
      (s, p) => s + monthlyIncomeOf(p.id, month, amortized: amortized),
    );
  }

  /// Quota proporzionale di A calcolata sugli stipendi correnti attesi: un
  /// bonus confermato in un mese non cambia la ripartizione delle spese.
  late final int proportionalRatioABp = SplitCalculator.proportionalRatioABp(
    partnerA == null
        ? 0
        : monthlyIncomeOf(partnerA!.id, now, useConfirmed: false),
    partnerB == null
        ? 0
        : monthlyIncomeOf(partnerB!.id, now, useConfirmed: false),
  );

  int ratioABpFor(SplitMode? mode, {int? overrideBp}) =>
      SplitCalculator.ratioABp(
        mode ?? couple.splitMode,
        proportionalBp: proportionalRatioABp,
        coupleCustomBp: couple.splitRatioABp,
        overrideBp: overrideBp,
      );

  /// Calcola le quote per una nuova spesa di coppia.
  ShareSplit splitFor(
    int amount,
    SplitMode mode, {
    int? overrideBp,
    int? exactShareA,
  }) {
    if (mode == SplitMode.exact && exactShareA != null) {
      return SplitCalculator.exact(amount, exactShareA);
    }
    return SplitCalculator.split(
      amount,
      ratioABpFor(mode, overrideBp: overrideBp),
    );
  }

  /// Etichetta della modalità con i nomi reali (es. "Tutto a carico di Giulia").
  String splitModeLabel(SplitMode mode) => switch (mode) {
    SplitMode.fullA => L10n.current.splitAllOn(partnerA?.displayName ?? 'A'),
    SplitMode.fullB => L10n.current.splitAllOn(partnerB?.displayName ?? 'B'),
    SplitMode.proportional => L10n.current.splitProportionalRatio(
      SplitCalculator.ratioLabel(proportionalRatioABp),
    ),
    SplitMode.custom => L10n.current.splitCustomRatio(
      SplitCalculator.ratioLabel(couple.splitRatioABp),
    ),
    _ => mode.label,
  };

  // --------------------------------------------------------------- quote
  /// Partner "proprietario" di un movimento non condiviso.
  String ownerOf(FinTransaction t) {
    final account = accountById[t.accountId];
    if (account != null && !account.isJoint && account.ownerId != null) {
      return account.ownerId!;
    }
    return t.partnerId;
  }

  /// Quota del movimento che spetta a un partner (per analisi e budget).
  int shareOf(FinTransaction t, String partnerId) {
    final partner = partnerById(partnerId);
    if (partner == null) return 0;
    if (t.isShared) {
      return partner.role == PartnerRole.a ? t.shareACents : t.shareBCents;
    }
    return ownerOf(t) == partnerId ? t.amountCents : 0;
  }

  int shareForScope(FinTransaction t, BudgetScope scope) {
    final partner = partnerForScope(scope);
    if (partner == null) return t.amountCents;
    return shareOf(t, partner.id);
  }

  /// Quota di un elemento pianificato (ricorrenza, spesa programmata, obiettivo).
  int plannedShareForScope({
    required int amount,
    required String? ownerId,
    required bool isShared,
    required BudgetScope scope,
    SplitMode? splitMode,
    int? splitRatioABp,
  }) {
    final partner = partnerForScope(scope);
    if (partner == null) return amount;
    if (!isShared && ownerId != null) return ownerId == partner.id ? amount : 0;
    final split = SplitCalculator.split(
      amount,
      ratioABpFor(splitMode, overrideBp: splitRatioABp),
    );
    return split.forRole(partner.role);
  }

  /// Conti che appartengono a un ambito (proprio, del partner, o tutti).
  List<Account> accountsForScope(BudgetScope scope) {
    final partner = partnerForScope(scope);
    if (partner == null) return activeAccounts;
    return accountsOf(partner.id);
  }
}
