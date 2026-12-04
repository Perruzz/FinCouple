import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:fincouple/core/domain/icon_keys.dart';
import 'package:fincouple/core/domain/macroarea.dart';

/// Costruttore di dati di test leggibile: una coppia "Anna" (A) e "Luca" (B).
class Fixture {
  Fixture({DateTime? now}) : now = now ?? DateTime(2026, 12, 10);

  final DateTime now;
  final String coupleId = 'couple';
  final String anna = 'anna';
  final String luca = 'luca';

  final accounts = <Account>[];
  final transactions = <FinTransaction>[];
  final incomes = <Income>[];
  final recurring = <RecurringRule>[];
  final scheduled = <ScheduledExpense>[];
  final goals = <Goal>[];
  final receipts = <Receipt>[];
  final wishlist = <WishlistItem>[];
  final holdings = <Holding>[];
  final confirmations = <IncomeConfirmation>[];
  final quotes = <String, MarketQuote>{};

  SplitMode splitMode = SplitMode.equal;
  int _counter = 0;

  String _id(String prefix) => '$prefix-${_counter++}';

  DateTime get _t => DateTime(2026);

  Couple get couple => Couple(
    id: coupleId,
    name: 'Anna & Luca',
    splitMode: splitMode,
    splitRatioABp: 6000,
    safetyBufferBp: 1000,
    createdAt: _t,
    updatedAt: _t,
  );

  List<Partner> get partners => [
    Partner(
      id: anna,
      coupleId: coupleId,
      displayName: 'Anna',
      iconKey: IconKeys.flower,
      colorIndex: 0,
      role: PartnerRole.a,
      createdAt: _t,
      updatedAt: _t,
    ),
    Partner(
      id: luca,
      coupleId: coupleId,
      displayName: 'Luca',
      iconKey: IconKeys.smiley,
      colorIndex: 1,
      role: PartnerRole.b,
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  Account account(
    String name, {
    String? owner,
    bool joint = false,
    AccountType type = AccountType.checking,
    AccountVisibility visibility = AccountVisibility.transparent,
    int opening = 0,
  }) {
    final a = Account(
      id: _id('acc'),
      coupleId: coupleId,
      ownerId: joint ? null : owner,
      isJoint: joint,
      name: name,
      type: type,
      visibility: joint ? AccountVisibility.transparent : visibility,
      openingBalanceCents: opening,
      openingDate: DateTime(2026),
      colorIndex: 0,
      sortOrder: accounts.length,
      createdAt: _t,
      updatedAt: _t,
    );
    accounts.add(a);
    return a;
  }

  FinTransaction expense(
    Account from,
    int cents, {
    DateTime? on,
    Macroarea category = Macroarea.alimentari,
    bool shared = false,
    int? shareA,
    String? partner,
    bool fixed = false,
    String? recurringId,
    String? scheduledId,
  }) {
    final a = shared ? (shareA ?? cents ~/ 2) : 0;
    final t = FinTransaction(
      id: _id('tx'),
      coupleId: coupleId,
      kind: TxKind.expense,
      amountCents: cents,
      accountId: from.id,
      partnerId: partner ?? from.ownerId ?? anna,
      occurredOn: on ?? now,
      category: category.name,
      merchant: 'Negozio',
      isShared: shared,
      splitMode: shared ? SplitMode.equal : null,
      shareACents: a,
      shareBCents: shared ? cents - a : 0,
      isFixed: fixed,
      recurringId: recurringId,
      scheduledId: scheduledId,
      createdAt: on ?? now,
      updatedAt: on ?? now,
    );
    transactions.add(t);
    return t;
  }

  FinTransaction move(
    TxKind kind,
    Account from,
    int cents, {
    Account? to,
    String? goalId,
    DateTime? on,
    String? partner,
  }) {
    final t = FinTransaction(
      id: _id('tx'),
      coupleId: coupleId,
      kind: kind,
      amountCents: cents,
      accountId: from.id,
      toAccountId: to?.id,
      partnerId: partner ?? from.ownerId ?? anna,
      occurredOn: on ?? now,
      isShared: false,
      shareACents: 0,
      shareBCents: 0,
      isFixed: false,
      goalId: goalId,
      createdAt: on ?? now,
      updatedAt: on ?? now,
    );
    transactions.add(t);
    return t;
  }

  Income salary(
    String partner,
    int cents, {
    int payDay = 27,
    Account? account,
    bool thirteenth = false,
    DateTime? from,
  }) {
    final i = Income(
      id: _id('inc'),
      coupleId: coupleId,
      partnerId: partner,
      seriesId: _id('series'),
      label: 'Stipendio',
      kind: IncomeKind.salary,
      amountCents: cents,
      payDay: payDay,
      accountId: account?.id,
      hasThirteenth: thirteenth,
      thirteenthMonth: 12,
      hasFourteenth: false,
      fourteenthMonth: 7,
      amortizeExtras: true,
      autoPost: true,
      validFrom: from ?? DateTime(2025),
      createdAt: _t,
      updatedAt: _t,
    );
    incomes.add(i);
    return i;
  }

  RecurringRule rule(
    String title,
    Account account,
    int cents, {
    int day = 1,
    Frequency frequency = Frequency.monthly,
    bool shared = false,
    RecurringKind kind = RecurringKind.expense,
    Macroarea category = Macroarea.casa,
    Account? to,
    bool fixed = true,
    DateTime? start,
  }) {
    final r = RecurringRule(
      id: _id('rule'),
      coupleId: coupleId,
      ownerId: account.isJoint ? null : account.ownerId,
      accountId: account.id,
      toAccountId: to?.id,
      kind: kind,
      title: title,
      amountCents: cents,
      category: kind == RecurringKind.expense ? category.name : null,
      frequency: frequency,
      dayOfMonth: day,
      startDate: start ?? DateTime(2025, 1, day),
      isShared: shared,
      splitMode: shared ? SplitMode.equal : null,
      isFixed: fixed,
      autoPost: true,
      isPaused: false,
      reminderDaysBefore: 2,
      createdAt: _t,
      updatedAt: _t,
    );
    recurring.add(r);
    return r;
  }

  Goal goal(
    String name,
    int target,
    DateTime date, {
    String? owner,
    int initial = 0,
    bool private = false,
    int? plan,
  }) {
    final g = Goal(
      id: _id('goal'),
      coupleId: coupleId,
      ownerId: owner,
      name: name,
      iconKey: IconKeys.target,
      colorIndex: 0,
      kind: GoalKind.other,
      targetCents: target,
      targetDate: date,
      initialSavedCents: initial,
      monthlyPlanCents: plan,
      priority: 2,
      isPrivate: private,
      createdAt: _t,
      updatedAt: _t,
    );
    goals.add(g);
    return g;
  }

  ScheduledExpense planned(
    String title,
    DateTime due, {
    int? amount,
    int? min,
    int? max,
    Account? account,
    String? owner,
    bool shared = false,
  }) {
    final uncertain = min != null && max != null;
    final s = ScheduledExpense(
      id: _id('sched'),
      coupleId: coupleId,
      ownerId: shared ? null : (owner ?? account?.ownerId),
      accountId: account?.id,
      title: title,
      dueDate: due,
      isUncertain: uncertain,
      amountCents: uncertain ? max : amount!,
      minAmountCents: min,
      maxAmountCents: max,
      status: ScheduledStatus.planned,
      reminderDaysBefore: 14,
      isShared: shared,
      splitMode: shared ? SplitMode.equal : null,
      createdAt: _t,
      updatedAt: _t,
    );
    scheduled.add(s);
    return s;
  }

  Holding holding(
    Account account,
    String symbol,
    double quantity, {
    double? avgCost,
    InstrumentType type = InstrumentType.etf,
    String currency = 'EUR',
    double? manualPrice,
    DateTime? created,
  }) {
    final h = Holding(
      id: _id('hold'),
      coupleId: coupleId,
      accountId: account.id,
      symbol: symbol,
      name: symbol.isEmpty ? 'BTP' : 'Strumento $symbol',
      type: type,
      currency: currency,
      quantity: quantity,
      avgCost: avgCost,
      manualPrice: manualPrice,
      createdAt: created ?? _t,
      updatedAt: created ?? _t,
    );
    holdings.add(h);
    return h;
  }

  /// Quotazione in cache (prezzo nella valuta di quotazione).
  MarketQuote quote(
    String symbol,
    double price, {
    String currency = 'EUR',
    double? changePercent,
    MarketState state = MarketState.open,
  }) {
    final q = MarketQuote(
      symbol: symbol,
      currency: currency,
      price: price,
      changePercent: changePercent,
      marketState: state,
      fetchedAt: now,
      source: 'test',
    );
    quotes[symbol] = q;
    return q;
  }

  /// Tasso di cambio: euro per un'unità di [currency].
  void fx(String currency, double eurPerUnit) {
    quotes[MarketQuote.fxSymbol(currency)] = MarketQuote(
      symbol: MarketQuote.fxSymbol(currency),
      currency: 'EUR',
      price: eurPerUnit,
      marketState: MarketState.unknown,
      fetchedAt: now,
      source: 'test',
    );
  }

  FinanceData data({String? viewer, DataMode mode = DataMode.local}) =>
      FinanceData(
        mode: mode,
        viewerId: viewer ?? anna,
        couple: couple,
        partners: partners,
        allAccounts: accounts,
        allTransactions: [...transactions]
          ..sort((a, b) => b.occurredOn.compareTo(a.occurredOn)),
        incomes: incomes,
        allRecurring: recurring,
        allScheduled: scheduled,
        allGoals: goals,
        allReceipts: receipts,
        allWishlist: wishlist,
        allHoldings: holdings,
        confirmations: confirmations,
        quotes: quotes,
        now: now,
      );
}
