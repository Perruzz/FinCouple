import 'dart:math' as math;

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/icon_keys.dart';
import '../../../core/domain/ids.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/domain/portfolio.dart';
import '../../../core/domain/split_calculator.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/working_days.dart';

/// Risultato della generazione dei dati demo.
class DemoSeedResult {
  const DemoSeedResult({
    required this.bundle,
    required this.coupleId,
    required this.partnerAId,
    required this.partnerBId,
  });

  final EntityBundle bundle;
  final String coupleId;
  final String partnerAId;
  final String partnerBId;
}

/// Genera 12 mesi di dati realistici per una coppia italiana (Giulia e
/// Marco): stipendi con 13ª/14ª, conti "Mio, Tuo, Nostro" con privacy
/// diverse, spese fisse, spese variabili, pareggi, obiettivi, PAC,
/// scontrini con garanzia, spese programmate "Da Definire" e wishlist.
///
/// Le date sono relative a oggi e il generatore casuale ha un seme fisso:
/// la demo è sempre fresca ma deterministica.
class DemoSeed {
  DemoSeed({DateTime? now}) : now = Dates.dateOnly(now ?? DateTime.now());

  final DateTime now;
  final math.Random _random = math.Random(2026);

  /// Testi della demo nella lingua attiva al momento della generazione
  /// ("Rigenera i dati demo" li ricrea nella nuova lingua).
  final AppLocalizations _t = L10n.current;

  late final String coupleId = Ids.newId();
  late final String giulia = Ids.newId();
  late final String marco = Ids.newId();

  late final DateTime start = DateTime(now.year, now.month - 11);
  late final DateTime opening = Dates.addDays(start, -1);
  late final DateTime created = DateTime(start.year, start.month, start.day, 9);

  final _transactions = <FinTransaction>[];
  final _receipts = <Receipt>[];
  int _ledgerA = 0;

  // ---------------------------------------------------------------- conti
  late final Account gMain = _account(
    _t.draftMainAccount,
    AccountType.checking,
    giulia,
    180000,
    AccountVisibility.transparent,
    0,
  );
  late final Account gCard = _account(
    _t.accountTypePrepaid,
    AccountType.prepaid,
    giulia,
    18000,
    AccountVisibility.balanceOnly,
    1,
  );
  late final Account gCash = _account(
    _t.accountTypeCash,
    AccountType.cash,
    giulia,
    6000,
    AccountVisibility.transparent,
    2,
  );
  late final Account gPac = _account(
    _t.demoAccBrokerage,
    AccountType.investment,
    giulia,
    15000,
    AccountVisibility.balanceOnly,
    3,
  );
  late final Account mMain = _account(
    _t.draftMainAccount,
    AccountType.checking,
    marco,
    240000,
    AccountVisibility.transparent,
    0,
  );
  late final Account mSavings = _account(
    _t.accountTypeSavings,
    AccountType.savings,
    marco,
    520000,
    AccountVisibility.private,
    1,
  );
  late final Account mCash = _account(
    _t.accountTypeCash,
    AccountType.cash,
    marco,
    9000,
    AccountVisibility.transparent,
    2,
  );
  late final Account mLoan = _account(
    _t.demoAccCarLoan,
    AccountType.loan,
    marco,
    -620000,
    AccountVisibility.transparent,
    3,
  );
  late final Account joint = Account(
    id: Ids.newId(),
    coupleId: coupleId,
    isJoint: true,
    name: _t.draftHouseAccount,
    type: AccountType.checking,
    visibility: AccountVisibility.transparent,
    openingBalanceCents: 190000,
    openingDate: opening,
    colorIndex: 6,
    sortOrder: 0,
    createdAt: created,
    updatedAt: created,
  );

  Account _account(
    String name,
    AccountType type,
    String owner,
    int opening,
    AccountVisibility visibility,
    int order,
  ) => Account(
    id: Ids.newId(),
    coupleId: coupleId,
    ownerId: owner,
    isJoint: false,
    name: name,
    type: type,
    visibility: visibility,
    openingBalanceCents: opening,
    openingDate: this.opening,
    colorIndex: owner == giulia ? 0 : 1,
    sortOrder: order,
    createdAt: created,
    updatedAt: created,
  );

  // ---------------------------------------------------------- conto titoli
  /// Prezzi di mercato iniziali (cache locale): l'app li aggiorna dal vivo.
  static const _vwcePrice = 169.34;
  static const _aaplPriceUsd = 346.85;
  static const _btcPrice = 47061.03;
  static const _usdToEur = 0.9251;

  /// Generatore separato: i prezzi simulati non alterano il resto della demo.
  final math.Random _market = math.Random(42);

  Holding _holding(
    String symbol,
    String name,
    InstrumentType type,
    String currency,
    String exchange,
    double quantity,
    double avgCost,
  ) => Holding(
    id: Ids.newId(),
    coupleId: coupleId,
    accountId: gPac.id,
    symbol: symbol,
    name: name,
    type: type,
    currency: currency,
    exchange: exchange,
    quantity: quantity,
    avgCost: avgCost,
    createdAt: created,
    updatedAt: created,
  );

  /// VWCE: posizione iniziale più un acquisto PAC ogni mese.
  late Holding _vwce = _holding(
    'VWCE.DE',
    'Vanguard FTSE All-World UCITS ETF',
    InstrumentType.etf,
    'EUR',
    'XETRA',
    20,
    118.40,
  );

  late final List<Holding> _otherHoldings = [
    _holding(
      'AAPL',
      'Apple Inc.',
      InstrumentType.stock,
      'USD',
      'NasdaqGS',
      4,
      162.30,
    ),
    _holding(
      'BTC-EUR',
      'Bitcoin EUR',
      InstrumentType.crypto,
      'EUR',
      'CCC',
      0.0125,
      52800,
    ),
  ];

  /// Prezzo simulato di VWCE in un mese passato (crescita media ~0,9% al
  /// mese con oscillazioni), coerente con il prezzo attuale in cache.
  late final Map<int, double> _vwceMonthly = () {
    final months = Dates.monthDiff(start, now);
    final prices = <int, double>{months: _vwcePrice * 0.985};
    for (var i = months - 1; i >= 0; i--) {
      final change = 0.009 + (_market.nextDouble() * 0.06 - 0.03);
      prices[i] = prices[i + 1]! / (1 + change);
    }
    return prices;
  }();

  List<MarketQuote> get _quotes {
    final fetched = Dates.addDays(now, -1).add(const Duration(hours: 21));
    MarketQuote quote(
      String symbol,
      String currency,
      double price,
      double previous,
      String exchange,
      String type,
    ) => MarketQuote(
      symbol: symbol,
      currency: currency,
      price: price,
      previousClose: previous,
      marketState: MarketState.closed,
      exchange: exchange,
      instrumentType: type,
      quoteTime: fetched,
      fetchedAt: fetched,
      source: 'demo',
    );
    return [
      quote('VWCE.DE', 'EUR', _vwcePrice, 170.78, 'XETRA', 'ETF'),
      quote('AAPL', 'USD', _aaplPriceUsd, 350.95, 'NasdaqGS', 'EQUITY'),
      quote('BTC-EUR', 'EUR', _btcPrice, 48795.78, 'CCC', 'CRYPTOCURRENCY'),
      MarketQuote(
        symbol: MarketQuote.fxSymbol('USD'),
        name: 'USD/EUR',
        currency: 'EUR',
        price: _usdToEur,
        marketState: MarketState.unknown,
        fetchedAt: fetched,
        source: 'demo',
      ),
    ];
  }

  /// Acquisto mensile del PAC con la liquidità appena versata sul conto.
  void _pacPurchase(DateTime day) {
    final price = _vwceMonthly[Dates.monthDiff(start, day)] ?? _vwcePrice;
    final quantity = (19990 / 100 / price * 10000).floorToDouble() / 10000;
    final cost = (quantity * price * 100).round();
    final trade = _tx(
      kind: TxKind.adjustment,
      amount: -cost,
      account: gPac.id,
      partner: giulia,
      date: day,
      merchant: _t.tradeBuyMerchant(_vwce.symbol),
    ).copyWith(holdingId: _vwce.id, quantity: quantity);
    _add(trade);
    _vwce = PortfolioMath.applyBuy(_vwce, quantity, cost, now: day);
  }

  // -------------------------------------------------------------- entrate
  late final String giuliaSalarySeries = Ids.newId();
  late final DateTime raiseDate = DateTime(now.year, now.month - 3);

  late final List<Income> incomes = [
    _income(
      giulia,
      giuliaSalarySeries,
      _t.incomeKindSalary,
      195000,
      27,
      gMain.id,
      thirteenth: true,
      fourteenth: true,
      from: opening,
      to: Dates.addDays(raiseDate, -1),
    ),
    _income(
      giulia,
      giuliaSalarySeries,
      _t.incomeKindSalary,
      205000,
      27,
      gMain.id,
      thirteenth: true,
      fourteenth: true,
      from: raiseDate,
    ),
    _income(
      marco,
      Ids.newId(),
      _t.incomeKindSalary,
      235000,
      10,
      mMain.id,
      thirteenth: true,
      from: opening,
    ),
    _income(
      marco,
      Ids.newId(),
      _t.demoIncomeLessons,
      15000,
      20,
      mMain.id,
      kind: IncomeKind.variable,
      autoPost: false,
      from: opening,
    ),
  ];

  Income _income(
    String partner,
    String series,
    String label,
    int amount,
    int payDay,
    String account, {
    bool thirteenth = false,
    bool fourteenth = false,
    IncomeKind kind = IncomeKind.salary,
    bool autoPost = true,
    required DateTime from,
    DateTime? to,
  }) => Income(
    id: Ids.newId(),
    coupleId: coupleId,
    partnerId: partner,
    seriesId: series,
    label: label,
    kind: kind,
    amountCents: amount,
    payDay: payDay,
    accountId: account,
    hasThirteenth: thirteenth,
    thirteenthMonth: 12,
    hasFourteenth: fourteenth,
    fourteenthMonth: 7,
    amortizeExtras: true,
    autoPost: autoPost,
    validFrom: from,
    validTo: to,
    createdAt: created,
    updatedAt: created,
  );

  int get _proportionalBp => SplitCalculator.proportionalRatioABp(
    incomes[1].monthlyEquivalentCents,
    incomes[2].monthlyEquivalentCents,
  );

  // ------------------------------------------------------------ ricorrenze
  late final List<RecurringRule> recurring = [
    _rule(
      _t.demoRent,
      95000,
      joint.id,
      1,
      Macroarea.casa,
      'Affitto / Mutuo',
      shared: true,
    ),
    _rule(
      _t.demoUtilities,
      12000,
      joint.id,
      15,
      Macroarea.casa,
      'Luce',
      shared: true,
      frequency: Frequency.bimonthly,
    ),
    _rule(
      _t.demoFiber,
      2790,
      joint.id,
      5,
      Macroarea.casa,
      'Internet',
      shared: true,
    ),
    _rule(
      'Netflix',
      1399,
      gMain.id,
      12,
      Macroarea.abbonamenti,
      'Streaming',
      owner: giulia,
      shared: true,
      split: SplitMode.equal,
    ),
    _rule(
      'Spotify Duo',
      1699,
      mMain.id,
      18,
      Macroarea.abbonamenti,
      'Musica',
      owner: marco,
      shared: true,
      split: SplitMode.equal,
    ),
    _rule(
      _t.subGym,
      4500,
      mMain.id,
      3,
      Macroarea.salute,
      'Palestra',
      owner: marco,
    ),
    _rule(
      _t.demoPhone,
      999,
      gMain.id,
      22,
      Macroarea.abbonamenti,
      'Telefonia',
      owner: giulia,
    ),
    _rule(
      _t.demoPhone,
      799,
      mMain.id,
      22,
      Macroarea.abbonamenti,
      'Telefonia',
      owner: marco,
    ),
    _rule(
      _t.demoCarInsurance,
      48000,
      mMain.id,
      14,
      Macroarea.trasporti,
      'Assicurazione',
      owner: marco,
      frequency: Frequency.yearly,
      startMonth: DateTime(now.year, now.month - 7),
    ),
    _transferRule(_t.demoHouseShare, 95000, gMain.id, joint.id, 28, giulia),
    _transferRule(_t.demoHouseShare, 115000, mMain.id, joint.id, 11, marco),
    _transferRule(_t.demoEtfPlan, 20000, gMain.id, gPac.id, 28, giulia),
    _transferRule(_t.demoCarLoanPayment, 20000, mMain.id, mLoan.id, 15, marco),
    _transferRule(
      _t.demoSavingsTransfer,
      15000,
      mMain.id,
      mSavings.id,
      12,
      marco,
    ),
  ];

  RecurringRule _rule(
    String title,
    int amount,
    String account,
    int day,
    Macroarea category,
    String sub, {
    String? owner,
    bool shared = false,
    SplitMode split = SplitMode.proportional,
    Frequency frequency = Frequency.monthly,
    DateTime? startMonth,
  }) {
    final s = startMonth ?? start;
    return RecurringRule(
      id: Ids.newId(),
      coupleId: coupleId,
      ownerId: owner,
      accountId: account,
      kind: RecurringKind.expense,
      title: title,
      amountCents: amount,
      category: category.name,
      subcategory: sub,
      frequency: frequency,
      dayOfMonth: day,
      startDate: Dates.clampedDay(s.year, s.month, day),
      isShared: shared,
      splitMode: shared ? split : null,
      isFixed: true,
      autoPost: true,
      isPaused: false,
      reminderDaysBefore: amount >= 20000 ? 3 : 1,
      createdAt: created,
      updatedAt: created,
    );
  }

  RecurringRule _transferRule(
    String title,
    int amount,
    String from,
    String to,
    int day,
    String owner,
  ) => RecurringRule(
    id: Ids.newId(),
    coupleId: coupleId,
    ownerId: owner,
    accountId: from,
    toAccountId: to,
    kind: RecurringKind.transfer,
    title: title,
    amountCents: amount,
    frequency: Frequency.monthly,
    dayOfMonth: day,
    startDate: Dates.clampedDay(start.year, start.month, day),
    isShared: false,
    isFixed: true,
    autoPost: true,
    isPaused: false,
    reminderDaysBefore: 0,
    createdAt: created,
    updatedAt: created,
  );

  // ------------------------------------------------------------- obiettivi
  late final Goal carGoal = _goal(
    _t.demoGoalCar,
    IconKeys.car,
    GoalKind.car,
    1600000,
    DateTime(now.year + 1, 12, 31),
    500000,
    priority: 1,
    color: 3,
  );
  late final Goal emergencyGoal = _goal(
    _t.demoGoalEmergency,
    IconKeys.lifebuoy,
    GoalKind.emergency,
    1000000,
    Dates.endOfMonth(DateTime(now.year, now.month + 10)),
    570000,
    priority: 1,
    color: 0,
  );
  late final Goal houseGoal = _goal(
    _t.demoGoalHouse,
    IconKeys.house,
    GoalKind.house,
    4000000,
    DateTime(now.year + 4, 12, 31),
    530000,
    priority: 2,
    color: 7,
    plan: 20000,
  );
  late final Goal photoGoal = _goal(
    _t.demoGoalPhoto,
    IconKeys.camera,
    GoalKind.education,
    120000,
    Dates.endOfMonth(DateTime(now.year, now.month + 4)),
    24000,
    owner: giulia,
    priority: 2,
    color: 2,
  );
  late final Goal bikeGoal = _goal(
    _t.demoGoalBike,
    IconKeys.bicycle,
    GoalKind.other,
    250000,
    Dates.endOfMonth(DateTime(now.year, now.month + 10)),
    42000,
    owner: marco,
    priority: 3,
    color: 6,
  );
  late final Goal surpriseGoal = _goal(
    _t.demoGoalAnniversary,
    IconKeys.gift,
    GoalKind.other,
    80000,
    Dates.endOfMonth(DateTime(now.year, now.month + 3)),
    0,
    owner: marco,
    priority: 2,
    color: 4,
    private: true,
  );
  late final Goal tripGoal = _goal(
    _t.demoGoalGreece,
    IconKeys.airplane,
    GoalKind.travel,
    200000,
    Dates.endOfMonth(DateTime(now.year, now.month - 5)),
    200000,
    priority: 2,
    color: 1,
    completed: true,
  );

  Goal _goal(
    String name,
    String iconKey,
    GoalKind kind,
    int target,
    DateTime date,
    int initial, {
    String? owner,
    int priority = 2,
    int color = 0,
    bool private = false,
    bool completed = false,
    int? plan,
  }) => Goal(
    id: Ids.newId(),
    coupleId: coupleId,
    ownerId: owner,
    name: name,
    iconKey: iconKey,
    colorIndex: color,
    kind: kind,
    targetCents: target,
    targetDate: date,
    initialSavedCents: initial,
    monthlyPlanCents: plan,
    priority: priority,
    isPrivate: private,
    completedAt: completed ? DateTime(now.year, now.month - 5, 20) : null,
    createdAt: created,
    updatedAt: created,
  );

  // ============================================================ generazione
  DemoSeedResult generate() {
    final couple = Couple(
      id: coupleId,
      name: 'Giulia & Marco',
      inviteCode: 'DEMO42',
      splitMode: SplitMode.proportional,
      splitRatioABp: 6000,
      safetyBufferBp: 1000,
      createdAt: created,
      updatedAt: created,
    );
    final partners = [
      Partner(
        id: giulia,
        coupleId: coupleId,
        displayName: 'Giulia',
        iconKey: IconKeys.flower,
        colorIndex: 0,
        role: PartnerRole.a,
        createdAt: created,
        updatedAt: created,
      ),
      Partner(
        id: marco,
        coupleId: coupleId,
        displayName: 'Marco',
        iconKey: IconKeys.smiley,
        colorIndex: 1,
        role: PartnerRole.b,
        createdAt: created,
        updatedAt: created,
      ),
    ];
    final accounts = [
      gMain,
      gCard,
      gCash,
      gPac,
      mMain,
      mSavings,
      mCash,
      mLoan,
      joint,
    ];
    final goals = [
      carGoal,
      emergencyGoal,
      houseGoal,
      photoGoal,
      bikeGoal,
      surpriseGoal,
      tripGoal,
    ];

    _generateIncomes();
    _generateRecurring();
    _generateDailyLife();
    _generateWarrantyReceipts();

    return DemoSeedResult(
      coupleId: coupleId,
      partnerAId: giulia,
      partnerBId: marco,
      bundle: EntityBundle(
        couples: [couple],
        partners: partners,
        accounts: accounts,
        incomes: incomes,
        goals: goals,
        recurring: recurring,
        scheduled: _scheduled(),
        transactions: _transactions,
        receipts: _receipts,
        wishlist: _wishlist(),
        holdings: [_vwce, ..._otherHoldings],
        categoryBudgets: _categoryBudgets(),
        quotes: _quotes,
      ),
    );
  }

  List<CategoryBudget> _categoryBudgets() => [
    for (final (category, limitCents) in const [
      (Macroarea.alimentari, 52000),
      (Macroarea.ristoranti, 26000),
      (Macroarea.trasporti, 30000),
      (Macroarea.shopping, 16000),
    ])
      CategoryBudget(
        id: Ids.categoryBudget(coupleId, category.name),
        coupleId: coupleId,
        category: category.name,
        monthlyLimitCents: limitCents,
        isPrivate: false,
        createdAt: created,
        updatedAt: created,
      ),
  ];

  int _between(int min, int max) => min + _random.nextInt(max - min + 1);

  bool _chance(double p) => _random.nextDouble() < p;

  T _pick<T>(List<T> list) => list[_random.nextInt(list.length)];

  void _add(FinTransaction t) => _transactions.add(t);

  FinTransaction _tx({
    String? id,
    required TxKind kind,
    required int amount,
    required String account,
    String? to,
    required String partner,
    required DateTime date,
    Macroarea? category,
    String? sub,
    String? merchant,
    String? note,
    bool shared = false,
    SplitMode? split,
    bool fixed = false,
    String? recurringId,
    String? goalId,
    String? receiptId,
  }) {
    var shareA = 0;
    var shareB = 0;
    if (shared) {
      final ratio = switch (split ?? SplitMode.proportional) {
        SplitMode.equal => 5000,
        SplitMode.proportional => _proportionalBp,
        SplitMode.custom => 6000,
        SplitMode.fullA => 10000,
        SplitMode.fullB => 0,
        SplitMode.exact => 5000,
      };
      final s = SplitCalculator.split(amount, ratio);
      shareA = s.a;
      shareB = s.b;
    }
    final stamp = DateTime(
      date.year,
      date.month,
      date.day,
      8 + _random.nextInt(12),
      _random.nextInt(60),
    );
    return FinTransaction(
      id: id ?? Ids.newId(),
      coupleId: coupleId,
      kind: kind,
      amountCents: amount,
      accountId: account,
      toAccountId: to,
      partnerId: partner,
      occurredOn: date,
      category: category?.name,
      subcategory: sub,
      merchant: merchant,
      note: note,
      isShared: shared,
      splitMode: shared ? (split ?? SplitMode.proportional) : null,
      shareACents: shareA,
      shareBCents: shareB,
      isFixed: fixed,
      receiptId: receiptId,
      recurringId: recurringId,
      goalId: goalId,
      createdAt: stamp,
      updatedAt: stamp,
    );
  }

  /// Spesa condivisa che aggiorna anche il ledger "chi deve cosa".
  void _sharedExpense({
    required int amount,
    required Account account,
    required DateTime date,
    required Macroarea category,
    String? sub,
    required String merchant,
    SplitMode split = SplitMode.proportional,
    String? receiptId,
  }) {
    final payer = account.ownerId ?? (_chance(0.5) ? giulia : marco);
    final t = _tx(
      kind: TxKind.expense,
      amount: amount,
      account: account.id,
      partner: payer,
      date: date,
      category: category,
      sub: sub,
      merchant: merchant,
      shared: true,
      split: split,
      receiptId: receiptId,
    );
    _add(t);
    if (!account.isJoint) {
      if (payer == giulia) {
        _ledgerA += t.shareBCents;
      } else {
        _ledgerA -= t.shareACents;
      }
    }
  }

  void _personalExpense({
    required int amount,
    required Account account,
    required DateTime date,
    required Macroarea category,
    String? sub,
    required String merchant,
  }) {
    _add(
      _tx(
        kind: TxKind.expense,
        amount: amount,
        account: account.id,
        partner: account.ownerId!,
        date: date,
        category: category,
        sub: sub,
        merchant: merchant,
      ),
    );
  }

  void _generateIncomes() {
    final monthLimit = DateTime(now.year, now.month + 1);
    for (final income in incomes) {
      var month = DateTime(start.year, start.month);
      while (!month.isAfter(monthLimit)) {
        final payDate = Dates.clampedDay(
          month.year,
          month.month,
          income.payDay,
        );
        final creditDate = income.kind == IncomeKind.salary
            ? WorkingDays.onOrBefore(payDate)
            : payDate;
        if (!creditDate.isAfter(now) && income.isValidOn(payDate)) {
          if (income.autoPost) {
            _add(
              _tx(
                id: Ids.incomeOccurrence(income.seriesId, payDate),
                kind: TxKind.income,
                amount: income.amountCents,
                account: income.accountId!,
                partner: income.partnerId,
                date: creditDate,
                merchant: income.label,
                fixed: true,
              ),
            );
            // (etichetta, chiave fissa dell'id deterministico)
            final extras = [
              if (income.hasThirteenth && month.month == income.thirteenthMonth)
                (_t.incomesThirteenth, '13ª mensilità'),
              if (income.hasFourteenth && month.month == income.fourteenthMonth)
                (_t.incomesFourteenth, '14ª mensilità'),
            ];
            for (final (label, extra) in extras) {
              _add(
                _tx(
                  id: Ids.incomeOccurrence(
                    income.seriesId,
                    payDate,
                    extra: extra,
                  ),
                  kind: TxKind.income,
                  amount: income.amountCents,
                  account: income.accountId!,
                  partner: income.partnerId,
                  date: creditDate,
                  merchant: label,
                  fixed: true,
                ),
              );
            }
          } else {
            // Entrata variabile: importo diverso ogni mese, registrata a mano.
            _add(
              _tx(
                kind: TxKind.income,
                amount: _between(9000, 22000),
                account: income.accountId!,
                partner: income.partnerId,
                date: creditDate,
                merchant: income.label,
              ),
            );
          }
        }
        month = DateTime(month.year, month.month + 1);
      }
    }
  }

  /// Occorrenze delle ricorrenze indicizzate per giorno (registrate nel
  /// ciclo giornaliero per mantenere il ledger in ordine cronologico).
  final _recurringByDay = <DateTime, List<FinTransaction>>{};

  void _generateRecurring() {
    for (final rule in recurring) {
      for (final date in rule.occurrencesBetween(start, now)) {
        final isTransfer = rule.kind == RecurringKind.transfer;
        _recurringByDay
            .putIfAbsent(date, () => [])
            .add(
              _tx(
                id: Ids.recurringOccurrence(rule.id, date),
                kind: isTransfer ? TxKind.transfer : TxKind.expense,
                amount: rule.amountCents,
                account: rule.accountId,
                to: rule.toAccountId,
                partner: rule.ownerId ?? (date.month.isEven ? giulia : marco),
                date: date,
                category: rule.macroarea,
                sub: rule.subcategory,
                merchant: rule.title,
                shared: rule.isShared,
                split: rule.splitMode,
                fixed: rule.isFixed,
                recurringId: rule.id,
              ),
            );
      }
    }
  }

  void _postRecurringOf(DateTime day) {
    for (final t in _recurringByDay[day] ?? const <FinTransaction>[]) {
      _add(t);
      if (!t.isShared || t.accountId == joint.id) continue;
      // Spesa condivisa pagata da un conto personale → aggiorna il ledger.
      if (t.accountId == gMain.id) {
        _ledgerA += t.shareBCents;
      } else if (t.accountId == mMain.id) {
        _ledgerA -= t.shareACents;
      }
    }
  }

  void _generateDailyLife() {
    var day = start;
    while (!day.isAfter(now)) {
      _postRecurringOf(day);
      final weekday = day.weekday;
      final isWeekend = weekday >= 6;

      // Spesa al supermercato (2-3 volte a settimana).
      if (weekday == 2 || weekday == 6 || (weekday == 4 && _chance(0.25))) {
        final merchant = _pick([
          'Esselunga',
          'Coop',
          'Lidl',
          'Conad',
          'Carrefour Market',
        ]);
        final amount = _between(2200, 7400);
        final roll = _random.nextDouble();
        final account = roll < 0.6 ? joint : (roll < 0.82 ? gMain : mMain);
        final withReceipt = Dates.daysBetween(day, now) <= 20 && _chance(0.6);
        String? receiptId;
        if (withReceipt) {
          receiptId = Ids.newId();
        }
        _sharedExpense(
          amount: amount,
          account: account,
          date: day,
          category: Macroarea.alimentari,
          sub: 'Supermercato',
          merchant: merchant,
          receiptId: receiptId,
        );
        if (receiptId != null) {
          final tx = _transactions.last;
          _receipts.add(
            _receipt(
              id: receiptId,
              owner: tx.partnerId,
              transactionId: tx.id,
              merchant: merchant,
              total: amount,
              date: day,
              category: Macroarea.alimentari,
              raw:
                  '${merchant.toUpperCase()} S.P.A.\nDOCUMENTO COMMERCIALE\ndi vendita o prestazione\n'
                  'LATTE INTERO 1,49\nPANE INTEGRALE 2,30\nFRUTTA MISTA 4,80\n'
                  'TOTALE COMPLESSIVO ${(amount / 100).toStringAsFixed(2).replaceAll('.', ',')}\n'
                  'PAGAMENTO ELETTRONICO\n${Dates.numeric(day)} 18:42',
            ),
          );
        }
      }

      // Mercato rionale il sabato (contanti).
      if (weekday == 6 && _chance(0.45)) {
        _personalExpense(
          amount: _between(800, 2200),
          account: _chance(0.5) ? gCash : mCash,
          date: day,
          category: Macroarea.alimentari,
          sub: 'Mercato',
          merchant: _t.demoLocalMarket,
        );
      }

      // Ristoranti e svago.
      if ((weekday == 5 || weekday == 6) && _chance(0.42)) {
        final place = _pick([
          ('Pizzeria Da Michele', 2600, 4800, 'Pizzeria'),
          ('Trattoria La Pergola', 4800, 8800, 'Ristorante'),
          ('Sushi Zen', 4200, 7600, 'Ristorante'),
          ('Osteria del Borgo', 5200, 9000, 'Ristorante'),
          ('Cinema Odeon', 1600, 2400, 'Cinema & Eventi'),
        ]);
        _sharedExpense(
          amount: _between(place.$2, place.$3),
          account: _chance(0.5) ? gMain : mMain,
          date: day,
          category: Macroarea.ristoranti,
          sub: place.$4,
          merchant: place.$1,
          split: SplitMode.equal,
        );
      }

      // Caffè al bar nei giorni feriali.
      if (!isWeekend && _chance(0.3)) {
        _personalExpense(
          amount: _between(150, 650),
          account: _chance(0.5) ? gCash : mCash,
          date: day,
          category: Macroarea.ristoranti,
          sub: 'Bar & Caffè',
          merchant: _pick([
            'Bar Centrale',
            'Caffè Roma',
            'Pasticceria Venezia',
          ]),
        );
      }

      // Pranzo in pausa / delivery.
      if (!isWeekend && _chance(0.12)) {
        _personalExpense(
          amount: _between(900, 1800),
          account: _chance(0.5) ? gCard : mMain,
          date: day,
          category: Macroarea.ristoranti,
          sub: 'Delivery',
          merchant: _pick([
            'Poke House',
            'Piadineria Romagnola',
            _t.demoSushiDelivery,
          ]),
        );
      }

      // Carburante (Marco).
      if (weekday == 1 && _chance(0.7)) {
        _personalExpense(
          amount: _between(4000, 6500),
          account: mMain,
          date: day,
          category: Macroarea.trasporti,
          sub: 'Carburante',
          merchant: _pick(['Eni', 'Q8', 'IP', 'Tamoil']),
        );
      }

      // Treni (Giulia).
      if ((weekday == 1 || weekday == 4) && _chance(0.35)) {
        _personalExpense(
          amount: _between(890, 2490),
          account: gCard,
          date: day,
          category: Macroarea.trasporti,
          sub: 'Treni',
          merchant: _pick(['Trenitalia', 'Italo']),
        );
      }

      // Farmacia e cura personale.
      if (_chance(0.05)) {
        final owner = _chance(0.5) ? gMain : mMain;
        _personalExpense(
          amount: _between(650, 3400),
          account: owner,
          date: day,
          category: Macroarea.salute,
          sub: 'Farmacia',
          merchant: _t.demoPharmacy,
        );
      }

      // Shopping personale.
      if (isWeekend && _chance(0.12)) {
        final isGiulia = _chance(0.55);
        _personalExpense(
          amount: _between(1900, 8900),
          account: isGiulia ? gCard : mMain,
          date: day,
          category: Macroarea.shopping,
          sub: isGiulia ? 'Abbigliamento' : 'Varie',
          merchant: isGiulia
              ? _pick(['Zara', 'H&M', 'Libreria Feltrinelli'])
              : _pick(['Decathlon', 'Feltrinelli', 'Amazon']),
        );
      }

      // Casa: IKEA / ferramenta ogni tanto.
      if (isWeekend && _chance(0.04)) {
        _sharedExpense(
          amount: _between(2900, 18900),
          account: _chance(0.6) ? joint : gMain,
          date: day,
          category: Macroarea.casa,
          sub: 'Arredamento',
          merchant: _pick(['IKEA', 'Leroy Merlin', 'Maisons du Monde']),
        );
      }

      // Inizio mese: versamenti sugli obiettivi dal conto cointestato.
      if (day.day == 12) {
        _goalDeposit(carGoal, 30000, joint, day);
        _goalDeposit(emergencyGoal, 15000, joint, day);
        _goalDeposit(houseGoal, 15000, joint, day);
        _goalDeposit(photoGoal, 6000, gMain, day);
        _goalDeposit(bikeGoal, 8000, mMain, day);
        if (Dates.monthDiff(start, day) >= 2) {
          _goalDeposit(surpriseGoal, 5000, mSavings, day);
        }
      }

      // Prelievo contanti a inizio mese.
      if (day.day == 2) {
        _add(
          _tx(
            kind: TxKind.transfer,
            amount: 5000,
            account: gMain.id,
            to: gCash.id,
            partner: giulia,
            date: day,
            merchant: _t.demoAtm,
          ),
        );
        _add(
          _tx(
            kind: TxKind.transfer,
            amount: 6000,
            account: mMain.id,
            to: mCash.id,
            partner: marco,
            date: day,
            merchant: _t.demoAtm,
          ),
        );
        _add(
          _tx(
            kind: TxKind.transfer,
            amount: 15000,
            account: gMain.id,
            to: gCard.id,
            partner: giulia,
            date: day,
            merchant: _t.demoCardTopUp,
          ),
        );
      }

      // PAC: il versamento del 28 compra quote di VWCE (il valore del conto
      // segue poi le quotazioni di mercato, niente rivalutazioni a mano).
      if (day.day == 28) _pacPurchase(day);

      // Fine mese: bonifico di pareggio (non nel mese corrente).
      final isLastDay = day.day == Dates.daysInMonth(day.year, day.month);
      if (isLastDay && Dates.monthDiff(day, now) >= 2 && _ledgerA.abs() > 0) {
        final debtorIsGiulia = _ledgerA < 0;
        _add(
          _tx(
            kind: TxKind.settlement,
            amount: _ledgerA.abs(),
            account: debtorIsGiulia ? gMain.id : mMain.id,
            to: debtorIsGiulia ? mMain.id : gMain.id,
            partner: debtorIsGiulia ? giulia : marco,
            date: day,
            merchant: _t.demoMonthEndSettle,
          ),
        );
        _ledgerA = 0;
      }

      // Weekend fuori porta (5 mesi fa).
      if (Dates.isSameDay(
        day,
        Dates.addDays(DateTime(now.year, now.month - 5), 9),
      )) {
        _sharedExpense(
          amount: 24000,
          account: gMain,
          date: day,
          category: Macroarea.viaggi,
          sub: 'Hotel & Alloggi',
          merchant: 'Hotel Bellavista',
          split: SplitMode.equal,
        );
        _sharedExpense(
          amount: 8640,
          account: mMain,
          date: day,
          category: Macroarea.viaggi,
          sub: 'Treni',
          merchant: 'Trenitalia',
          split: SplitMode.equal,
        );
      }

      day = Dates.addDays(day, 1);
    }
  }

  void _goalDeposit(Goal goal, int amount, Account from, DateTime date) {
    if (goal.isCompleted) return;
    _add(
      _tx(
        kind: TxKind.goalDeposit,
        amount: amount,
        account: from.id,
        partner: from.ownerId ?? giulia,
        date: date,
        merchant: _t.txGoalDepositMerchant(goal.name),
        goalId: goal.id,
      ),
    );
  }

  Receipt _receipt({
    String? id,
    required String owner,
    String? transactionId,
    required String merchant,
    required int total,
    required DateTime date,
    required Macroarea category,
    String? raw,
    int? warrantyMonths,
    String? note,
  }) {
    return Receipt(
      id: id ?? Ids.newId(),
      coupleId: coupleId,
      ownerId: owner,
      transactionId: transactionId,
      merchant: merchant,
      totalCents: total,
      purchaseDate: date,
      category: category.name,
      rawText: raw,
      warrantyMonths: warrantyMonths,
      warrantyExpiresOn: warrantyMonths == null
          ? null
          : Dates.addMonths(date, warrantyMonths),
      note: note,
      createdAt: DateTime(date.year, date.month, date.day, 19),
      updatedAt: DateTime(date.year, date.month, date.day, 19),
    );
  }

  void _generateWarrantyReceipts() {
    // Acquisti con garanzia legale di 24 mesi: uno in scadenza a breve.
    final washer = Dates.addDays(Dates.addMonths(now, -23), -12);
    _receipts.add(
      _receipt(
        owner: giulia,
        merchant: 'Unieuro',
        total: 44900,
        date: washer,
        category: Macroarea.shopping,
        warrantyMonths: 24,
        note: _t.demoWasher,
        raw: 'UNIEURO S.P.A.\nLAVATRICE 9KG A\nTOTALE EURO 449,00\nGaranzia 24 mesi',
      ),
    );
    final phone = Dates.addMonths(now, -8);
    _receipts.add(
      _receipt(
        owner: marco,
        merchant: 'MediaWorld',
        total: 32900,
        date: phone,
        category: Macroarea.shopping,
        warrantyMonths: 24,
        note: 'Smartphone',
        raw: 'MEDIAWORLD\nSMARTPHONE 128GB\nTOTALE 329,00',
      ),
    );

    // Cuffie acquistate di recente e registrate come spesa con scontrino.
    final headphonesDate = Dates.addDays(now, -40);
    final receiptId = Ids.newId();
    final tx = _tx(
      kind: TxKind.expense,
      amount: 12900,
      account: gCard.id,
      partner: giulia,
      date: headphonesDate,
      category: Macroarea.shopping,
      sub: 'Elettronica',
      merchant: 'Euronics',
      receiptId: receiptId,
    );
    _add(tx);
    _receipts.add(
      _receipt(
        id: receiptId,
        owner: giulia,
        transactionId: tx.id,
        merchant: 'Euronics',
        total: 12900,
        date: headphonesDate,
        category: Macroarea.shopping,
        warrantyMonths: 24,
        note: _t.demoHeadphones,
        raw: 'EURONICS\nCUFFIE BLUETOOTH ANC\nTOTALE COMPLESSIVO 129,00\nPAGAMENTO ELETTRONICO',
      ),
    );
  }

  List<ScheduledExpense> _scheduled() {
    final summerYear = now.month >= 8 ? now.year + 1 : now.year;
    ScheduledExpense s(
      String title,
      DateTime due, {
      int? amount,
      int? min,
      int? max,
      String? owner,
      String? account,
      Macroarea? category,
      bool shared = false,
      DateTime? periodEnd,
      int reminder = 14,
      String? note,
    }) {
      final uncertain = min != null && max != null;
      return ScheduledExpense(
        id: Ids.newId(),
        coupleId: coupleId,
        ownerId: owner,
        accountId: account,
        title: title,
        category: category?.name,
        note: note,
        dueDate: due,
        periodEnd: periodEnd,
        isUncertain: uncertain,
        amountCents: uncertain ? max : (amount ?? 0),
        minAmountCents: min,
        maxAmountCents: max,
        status: ScheduledStatus.planned,
        reminderDaysBefore: reminder,
        isShared: shared,
        splitMode: shared ? SplitMode.proportional : null,
        createdAt: created,
        updatedAt: created,
      );
    }

    return [
      s(
        _t.demoSummerTrip,
        DateTime(summerYear, 8),
        min: 120000,
        max: 160000,
        shared: true,
        category: Macroarea.viaggi,
        periodEnd: DateTime(summerYear, 8, 31),
        reminder: 45,
        note: _t.demoSummerTripNote,
      ),
      s(
        _t.demoMomGift,
        Dates.addDays(now, 12),
        min: 6000,
        max: 10000,
        owner: giulia,
        account: gMain.id,
        category: Macroarea.shopping,
        reminder: 14,
      ),
      s(
        _t.demoAnniversaryDinner,
        Dates.addDays(now, 9),
        amount: 14000,
        shared: true,
        account: joint.id,
        category: Macroarea.ristoranti,
        reminder: 5,
      ),
      s(
        _t.demoCarService,
        Dates.addDays(now, 20),
        amount: 7900,
        owner: marco,
        account: mMain.id,
        category: Macroarea.trasporti,
        reminder: 7,
      ),
      s(
        _t.demoDentist,
        Dates.addDays(now, 38),
        min: 15000,
        max: 30000,
        owner: giulia,
        account: gMain.id,
        category: Macroarea.salute,
        reminder: 21,
      ),
      s(
        _t.demoCarTax,
        Dates.addDays(now, 64),
        amount: 23800,
        owner: marco,
        account: mMain.id,
        category: Macroarea.trasporti,
        reminder: 10,
      ),
      s(
        _t.demoBoiler,
        Dates.addDays(now, 95),
        amount: 11000,
        shared: true,
        account: joint.id,
        category: Macroarea.casa,
        reminder: 10,
      ),
    ];
  }

  List<WishlistItem> _wishlist() {
    WishlistItem w(
      String title,
      WishlistType type,
      String addedBy, {
      int? cents,
      int priority = 2,
      String? forPartner,
      bool done = false,
      String? note,
    }) => WishlistItem(
      id: Ids.newId(),
      coupleId: coupleId,
      addedBy: addedBy,
      listType: type,
      title: title,
      note: note,
      estimatedCents: cents,
      priority: priority,
      forPartnerId: forPartner,
      isDone: done,
      createdAt: Dates.addDays(now, -_between(1, 40)),
      updatedAt: Dates.addDays(now, -_between(0, 3)),
    );

    return [
      w(
        _t.demoRobotVacuum,
        WishlistType.wishlist,
        giulia,
        cents: 29900,
        priority: 1,
        note: _t.demoRobotVacuumNote,
      ),
      w(_t.demoEspresso, WishlistType.wishlist, marco, cents: 45000),
      w(_t.demoSofa, WishlistType.wishlist, giulia, cents: 120000, priority: 3),
      w(
        'Smartwatch',
        WishlistType.gift,
        giulia,
        cents: 24900,
        forPartner: marco,
        note: _t.demoForMarcoBirthday,
      ),
      w(
        _t.demoSpaWeekend,
        WishlistType.gift,
        marco,
        cents: 32000,
        forPartner: giulia,
        priority: 1,
        note: _t.demoSurpriseGiulia,
      ),
      w(_t.demoDetergent, WishlistType.shopping, marco),
      w(_t.demoBakingPaper, WishlistType.shopping, giulia),
      w(_t.demoCoffeeBeans, WishlistType.shopping, marco),
      w(_t.demoOliveOil, WishlistType.shopping, giulia, priority: 1),
      w(_t.demoBread, WishlistType.shopping, giulia, done: true),
    ];
  }
}
