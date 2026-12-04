// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(couple)
final coupleProvider = CoupleProvider._();

final class CoupleProvider
    extends $FunctionalProvider<AsyncValue<Couple?>, Couple?, Stream<Couple?>>
    with $FutureModifier<Couple?>, $StreamProvider<Couple?> {
  CoupleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'coupleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$coupleHash();

  @$internal
  @override
  $StreamProviderElement<Couple?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Couple?> create(Ref ref) {
    return couple(ref);
  }
}

String _$coupleHash() => r'26d7173ad2b909ac7928416fc504dae54708fc04';

@ProviderFor(partners)
final partnersProvider = PartnersProvider._();

final class PartnersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Partner>>,
          List<Partner>,
          Stream<List<Partner>>
        >
    with $FutureModifier<List<Partner>>, $StreamProvider<List<Partner>> {
  PartnersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'partnersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$partnersHash();

  @$internal
  @override
  $StreamProviderElement<List<Partner>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Partner>> create(Ref ref) {
    return partners(ref);
  }
}

String _$partnersHash() => r'27e074d5f94e8de4b9b6f3fa2c0ea63daec80abb';

@ProviderFor(accounts)
final accountsProvider = AccountsProvider._();

final class AccountsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Account>>,
          List<Account>,
          Stream<List<Account>>
        >
    with $FutureModifier<List<Account>>, $StreamProvider<List<Account>> {
  AccountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountsHash();

  @$internal
  @override
  $StreamProviderElement<List<Account>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Account>> create(Ref ref) {
    return accounts(ref);
  }
}

String _$accountsHash() => r'66d8bf344ae604139c1d11532814d327f60104c4';

@ProviderFor(incomes)
final incomesProvider = IncomesProvider._();

final class IncomesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Income>>,
          List<Income>,
          Stream<List<Income>>
        >
    with $FutureModifier<List<Income>>, $StreamProvider<List<Income>> {
  IncomesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomesHash();

  @$internal
  @override
  $StreamProviderElement<List<Income>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Income>> create(Ref ref) {
    return incomes(ref);
  }
}

String _$incomesHash() => r'c8efd972288abd329188a2ac463eeeda1eddcc93';

@ProviderFor(goals)
final goalsProvider = GoalsProvider._();

final class GoalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Goal>>,
          List<Goal>,
          Stream<List<Goal>>
        >
    with $FutureModifier<List<Goal>>, $StreamProvider<List<Goal>> {
  GoalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalsHash();

  @$internal
  @override
  $StreamProviderElement<List<Goal>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Goal>> create(Ref ref) {
    return goals(ref);
  }
}

String _$goalsHash() => r'b9f425845b864973ac4263b4dc6ce25392de150f';

@ProviderFor(recurringRules)
final recurringRulesProvider = RecurringRulesProvider._();

final class RecurringRulesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecurringRule>>,
          List<RecurringRule>,
          Stream<List<RecurringRule>>
        >
    with
        $FutureModifier<List<RecurringRule>>,
        $StreamProvider<List<RecurringRule>> {
  RecurringRulesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recurringRulesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurringRulesHash();

  @$internal
  @override
  $StreamProviderElement<List<RecurringRule>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecurringRule>> create(Ref ref) {
    return recurringRules(ref);
  }
}

String _$recurringRulesHash() => r'a62f93ddc7c0816705e4b56bdf0cdb043ade0e30';

@ProviderFor(scheduledExpenses)
final scheduledExpensesProvider = ScheduledExpensesProvider._();

final class ScheduledExpensesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ScheduledExpense>>,
          List<ScheduledExpense>,
          Stream<List<ScheduledExpense>>
        >
    with
        $FutureModifier<List<ScheduledExpense>>,
        $StreamProvider<List<ScheduledExpense>> {
  ScheduledExpensesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scheduledExpensesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scheduledExpensesHash();

  @$internal
  @override
  $StreamProviderElement<List<ScheduledExpense>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ScheduledExpense>> create(Ref ref) {
    return scheduledExpenses(ref);
  }
}

String _$scheduledExpensesHash() => r'1c44b37e5be1604e7600b84ca401a2729aa9b195';

@ProviderFor(transactions)
final transactionsProvider = TransactionsProvider._();

final class TransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FinTransaction>>,
          List<FinTransaction>,
          Stream<List<FinTransaction>>
        >
    with
        $FutureModifier<List<FinTransaction>>,
        $StreamProvider<List<FinTransaction>> {
  TransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<FinTransaction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FinTransaction>> create(Ref ref) {
    return transactions(ref);
  }
}

String _$transactionsHash() => r'567a96f7577c16ff12f807085be22981bcaa7bcd';

@ProviderFor(receipts)
final receiptsProvider = ReceiptsProvider._();

final class ReceiptsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Receipt>>,
          List<Receipt>,
          Stream<List<Receipt>>
        >
    with $FutureModifier<List<Receipt>>, $StreamProvider<List<Receipt>> {
  ReceiptsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptsHash();

  @$internal
  @override
  $StreamProviderElement<List<Receipt>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Receipt>> create(Ref ref) {
    return receipts(ref);
  }
}

String _$receiptsHash() => r'8ff4fb803d7380472972b3f81621cb871d47b3d9';

@ProviderFor(wishlistItems)
final wishlistItemsProvider = WishlistItemsProvider._();

final class WishlistItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WishlistItem>>,
          List<WishlistItem>,
          Stream<List<WishlistItem>>
        >
    with
        $FutureModifier<List<WishlistItem>>,
        $StreamProvider<List<WishlistItem>> {
  WishlistItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wishlistItemsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wishlistItemsHash();

  @$internal
  @override
  $StreamProviderElement<List<WishlistItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<WishlistItem>> create(Ref ref) {
    return wishlistItems(ref);
  }
}

String _$wishlistItemsHash() => r'a2160d7cea2b7f7b924a0c2b6eccae4b43605999';

@ProviderFor(holdings)
final holdingsProvider = HoldingsProvider._();

final class HoldingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Holding>>,
          List<Holding>,
          Stream<List<Holding>>
        >
    with $FutureModifier<List<Holding>>, $StreamProvider<List<Holding>> {
  HoldingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'holdingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$holdingsHash();

  @$internal
  @override
  $StreamProviderElement<List<Holding>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Holding>> create(Ref ref) {
    return holdings(ref);
  }
}

String _$holdingsHash() => r'f479cf894b627a810bd1d20c0d0cb7f98c374cfc';

@ProviderFor(incomeConfirmations)
final incomeConfirmationsProvider = IncomeConfirmationsProvider._();

final class IncomeConfirmationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<IncomeConfirmation>>,
          List<IncomeConfirmation>,
          Stream<List<IncomeConfirmation>>
        >
    with
        $FutureModifier<List<IncomeConfirmation>>,
        $StreamProvider<List<IncomeConfirmation>> {
  IncomeConfirmationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomeConfirmationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomeConfirmationsHash();

  @$internal
  @override
  $StreamProviderElement<List<IncomeConfirmation>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<IncomeConfirmation>> create(Ref ref) {
    return incomeConfirmations(ref);
  }
}

String _$incomeConfirmationsHash() =>
    r'bada4f08552d54f6214730f0c7cf1534db152ad5';

@ProviderFor(categoryBudgets)
final categoryBudgetsProvider = CategoryBudgetsProvider._();

final class CategoryBudgetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryBudget>>,
          List<CategoryBudget>,
          Stream<List<CategoryBudget>>
        >
    with
        $FutureModifier<List<CategoryBudget>>,
        $StreamProvider<List<CategoryBudget>> {
  CategoryBudgetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoryBudgetsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryBudgetsHash();

  @$internal
  @override
  $StreamProviderElement<List<CategoryBudget>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CategoryBudget>> create(Ref ref) {
    return categoryBudgets(ref);
  }
}

String _$categoryBudgetsHash() => r'e26afdc580029620a8d243f23ebfd33cd2ef315f';

/// Cache delle quotazioni indicizzata per ticker (e `FX:<valuta>`).

@ProviderFor(marketQuotes)
final marketQuotesProvider = MarketQuotesProvider._();

/// Cache delle quotazioni indicizzata per ticker (e `FX:<valuta>`).

final class MarketQuotesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, MarketQuote>>,
          Map<String, MarketQuote>,
          Stream<Map<String, MarketQuote>>
        >
    with
        $FutureModifier<Map<String, MarketQuote>>,
        $StreamProvider<Map<String, MarketQuote>> {
  /// Cache delle quotazioni indicizzata per ticker (e `FX:<valuta>`).
  MarketQuotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'marketQuotesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$marketQuotesHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, MarketQuote>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, MarketQuote>> create(Ref ref) {
    return marketQuotes(ref);
  }
}

String _$marketQuotesHash() => r'1beea0e31eb3224e7b848af619392f8fc85c9a29';

/// Combina tutti i flussi in un'unica fotografia filtrata per il partner che
/// sta guardando. Tutta la UI e i motori di calcolo partono da qui.
///
/// È sincrono e restituisce un [AsyncValue]: quando un flusso emette nuovi
/// dati la fotografia viene ricalcolata senza passare da uno stato di
/// caricamento (niente sfarfallii nella UI).

@ProviderFor(financeData)
final financeDataProvider = FinanceDataProvider._();

/// Combina tutti i flussi in un'unica fotografia filtrata per il partner che
/// sta guardando. Tutta la UI e i motori di calcolo partono da qui.
///
/// È sincrono e restituisce un [AsyncValue]: quando un flusso emette nuovi
/// dati la fotografia viene ricalcolata senza passare da uno stato di
/// caricamento (niente sfarfallii nella UI).

final class FinanceDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<FinanceData>,
          AsyncValue<FinanceData>,
          AsyncValue<FinanceData>
        >
    with $Provider<AsyncValue<FinanceData>> {
  /// Combina tutti i flussi in un'unica fotografia filtrata per il partner che
  /// sta guardando. Tutta la UI e i motori di calcolo partono da qui.
  ///
  /// È sincrono e restituisce un [AsyncValue]: quando un flusso emette nuovi
  /// dati la fotografia viene ricalcolata senza passare da uno stato di
  /// caricamento (niente sfarfallii nella UI).
  FinanceDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeDataProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeDataHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<FinanceData>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<FinanceData> create(Ref ref) {
    return financeData(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<FinanceData> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<FinanceData>>(value),
    );
  }
}

String _$financeDataHash() => r'8a2ec075ad080b48da3d31bd470e82d9f5bd1d5e';

/// Accesso diretto ai dati quando la UI è già dentro il ramo "data".

@ProviderFor(financeDataOrNull)
final financeDataOrNullProvider = FinanceDataOrNullProvider._();

/// Accesso diretto ai dati quando la UI è già dentro il ramo "data".

final class FinanceDataOrNullProvider
    extends $FunctionalProvider<FinanceData?, FinanceData?, FinanceData?>
    with $Provider<FinanceData?> {
  /// Accesso diretto ai dati quando la UI è già dentro il ramo "data".
  FinanceDataOrNullProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'financeDataOrNullProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$financeDataOrNullHash();

  @$internal
  @override
  $ProviderElement<FinanceData?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FinanceData? create(Ref ref) {
    return financeDataOrNull(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinanceData? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinanceData?>(value),
    );
  }
}

String _$financeDataOrNullHash() => r'319afa3a971c78a26edca5ec7877de1403825860';
