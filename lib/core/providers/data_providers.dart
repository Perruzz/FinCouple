import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/entities/entities.dart';
import '../domain/finance_data.dart';
import '../l10n/locale_providers.dart';
import 'core_providers.dart';

part 'data_providers.g.dart';

String _coupleId(Ref ref) =>
    ref.watch(sessionControllerProvider.select((s) => s.coupleId)) ?? '';

@Riverpod(keepAlive: true)
Stream<Couple?> couple(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchCouple(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<Partner>> partners(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchPartners(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<Account>> accounts(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchAccounts(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<Income>> incomes(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchIncomes(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<Goal>> goals(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchGoals(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<RecurringRule>> recurringRules(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchRecurring(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<ScheduledExpense>> scheduledExpenses(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchScheduled(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<FinTransaction>> transactions(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchTransactions(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<Receipt>> receipts(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchReceipts(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<WishlistItem>> wishlistItems(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchWishlist(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<Holding>> holdings(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchHoldings(_coupleId(ref));

@Riverpod(keepAlive: true)
Stream<List<IncomeConfirmation>> incomeConfirmations(Ref ref) =>
    ref.watch(financeRepositoryProvider).watchConfirmations(_coupleId(ref));

/// Cache delle quotazioni indicizzata per ticker (e `FX:<valuta>`).
@Riverpod(keepAlive: true)
Stream<Map<String, MarketQuote>> marketQuotes(Ref ref) => ref
    .watch(financeRepositoryProvider)
    .watchQuotes()
    .map((list) => {for (final q in list) q.symbol: q});

/// Combina tutti i flussi in un'unica fotografia filtrata per il partner che
/// sta guardando. Tutta la UI e i motori di calcolo partono da qui.
///
/// È sincrono e restituisce un [AsyncValue]: quando un flusso emette nuovi
/// dati la fotografia viene ricalcolata senza passare da uno stato di
/// caricamento (niente sfarfallii nella UI).
@Riverpod(keepAlive: true)
AsyncValue<FinanceData> financeData(Ref ref) {
  final session = ref.watch(sessionControllerProvider);
  // Al cambio di lingua nasce una nuova fotografia: motori di calcolo e
  // testi derivati (budget, previsioni, promemoria, report) si rigenerano.
  ref.watch(appLocaleProvider);
  final sources = <AsyncValue<Object?>>[
    ref.watch(coupleProvider),
    ref.watch(partnersProvider),
    ref.watch(accountsProvider),
    ref.watch(transactionsProvider),
    ref.watch(incomesProvider),
    ref.watch(recurringRulesProvider),
    ref.watch(scheduledExpensesProvider),
    ref.watch(goalsProvider),
    ref.watch(receiptsProvider),
    ref.watch(wishlistItemsProvider),
    ref.watch(holdingsProvider),
    ref.watch(incomeConfirmationsProvider),
    ref.watch(marketQuotesProvider),
  ];
  for (final source in sources) {
    if (source.hasError && !source.hasValue) {
      return AsyncError<FinanceData>(
        source.error!,
        source.stackTrace ?? StackTrace.current,
      );
    }
  }
  if (sources.any((s) => !s.hasValue)) return const AsyncLoading<FinanceData>();

  final couple = ref.watch(coupleProvider).value;
  final partners = ref.watch(partnersProvider).value ?? const <Partner>[];
  if (couple == null || partners.isEmpty) {
    return const AsyncLoading<FinanceData>();
  }

  final viewer = partners.any((p) => p.id == session.partnerId)
      ? session.partnerId!
      : partners.first.id;
  return AsyncData(
    FinanceData(
      mode: session.mode,
      viewerId: viewer,
      couple: couple,
      partners: partners,
      allAccounts: ref.watch(accountsProvider).requireValue,
      allTransactions: ref.watch(transactionsProvider).requireValue,
      incomes: ref.watch(incomesProvider).requireValue,
      allRecurring: ref.watch(recurringRulesProvider).requireValue,
      allScheduled: ref.watch(scheduledExpensesProvider).requireValue,
      allGoals: ref.watch(goalsProvider).requireValue,
      allReceipts: ref.watch(receiptsProvider).requireValue,
      allWishlist: ref.watch(wishlistItemsProvider).requireValue,
      allHoldings: ref.watch(holdingsProvider).requireValue,
      confirmations: ref.watch(incomeConfirmationsProvider).requireValue,
      quotes: ref.watch(marketQuotesProvider).requireValue,
    ),
  );
}

/// Accesso diretto ai dati quando la UI è già dentro il ramo "data".
@Riverpod(keepAlive: true)
FinanceData? financeDataOrNull(Ref ref) => ref.watch(financeDataProvider).value;
