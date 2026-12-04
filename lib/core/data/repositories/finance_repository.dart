import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import '../../domain/enums.dart';
import '../../domain/ids.dart';
import '../../l10n/l10n.dart';
import '../../utils/dates.dart';
import '../../utils/working_days.dart';
import '../local/app_database.dart';

/// Insieme di entità da scrivere in un'unica transazione (seed demo,
/// completamento dell'onboarding, import).
class EntityBundle {
  const EntityBundle({
    this.couples = const [],
    this.partners = const [],
    this.accounts = const [],
    this.incomes = const [],
    this.goals = const [],
    this.recurring = const [],
    this.scheduled = const [],
    this.transactions = const [],
    this.receipts = const [],
    this.wishlist = const [],
    this.holdings = const [],
    this.confirmations = const [],
    this.categoryBudgets = const [],
    this.quotes = const [],
  });

  final List<Couple> couples;
  final List<Partner> partners;
  final List<Account> accounts;
  final List<Income> incomes;
  final List<Goal> goals;
  final List<RecurringRule> recurring;
  final List<ScheduledExpense> scheduled;
  final List<FinTransaction> transactions;
  final List<Receipt> receipts;
  final List<WishlistItem> wishlist;
  final List<Holding> holdings;
  final List<IncomeConfirmation> confirmations;
  final List<CategoryBudget> categoryBudgets;

  /// Quotazioni iniziali della cache locale (non sincronizzate).
  final List<MarketQuote> quotes;
}

/// Repository offline-first: il database locale (drift) è l'unica fonte di
/// verità per la UI. In modalità cloud ogni scrittura viene anche accodata
/// nell'outbox, che il SyncEngine invia a Firestore appena possibile.
class FinanceRepository {
  FinanceRepository(
    this._db, {
    required this.enqueueForSync,
    this.onLocalWrite,
    this.onWipe,
  });

  final AppDatabase _db;

  /// Vero in modalità cloud: le modifiche vanno sincronizzate.
  final bool enqueueForSync;

  /// Notifica al SyncEngine che ci sono modifiche da inviare.
  final void Function()? onLocalWrite;

  /// Pulizia dello stato collegato al database (cursori di sincronizzazione)
  /// eseguita dopo ogni [wipeAll].
  final Future<void> Function()? onWipe;

  AppDatabase get database => _db;

  // ------------------------------------------------------------------ watch
  Stream<Couple?> watchCouple(String coupleId) => (_db.select(
    _db.couples,
  )..where((t) => t.id.equals(coupleId))).watchSingleOrNull();

  Stream<List<Partner>> watchPartners(String coupleId) =>
      (_db.select(_db.partners)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.role)]))
          .watch();

  Stream<List<Account>> watchAccounts(String coupleId) =>
      (_db.select(_db.accounts)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .watch();

  Stream<List<Income>> watchIncomes(String coupleId) =>
      (_db.select(_db.incomes)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.validFrom)]))
          .watch();

  Stream<List<Goal>> watchGoals(String coupleId) =>
      (_db.select(_db.goals)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.priority),
              (t) => OrderingTerm.asc(t.targetDate),
            ]))
          .watch();

  Stream<List<RecurringRule>> watchRecurring(String coupleId) =>
      (_db.select(_db.recurringRules)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.dayOfMonth)]))
          .watch();

  Stream<List<ScheduledExpense>> watchScheduled(String coupleId) =>
      (_db.select(_db.scheduledExpenses)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]))
          .watch();

  Stream<List<FinTransaction>> watchTransactions(String coupleId) =>
      (_db.select(_db.transactions)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.occurredOn),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .watch();

  Stream<List<Receipt>> watchReceipts(String coupleId) =>
      (_db.select(_db.receipts)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.purchaseDate),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .watch();

  Stream<List<WishlistItem>> watchWishlist(String coupleId) =>
      (_db.select(_db.wishlistItems)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.isDone),
              (t) => OrderingTerm.asc(t.priority),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .watch();

  Stream<List<Holding>> watchHoldings(String coupleId) =>
      (_db.select(_db.holdings)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  Stream<List<IncomeConfirmation>> watchConfirmations(String coupleId) =>
      (_db.select(_db.incomeConfirmations)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.month)]))
          .watch();

  Stream<List<CategoryBudget>> watchCategoryBudgets(String coupleId) =>
      (_db.select(_db.categoryBudgets)
            ..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.category)]))
          .watch();

  Stream<List<MarketQuote>> watchQuotes() =>
      _db.select(_db.marketQuotes).watch();

  // ------------------------------------------------------------------ read
  Future<Couple?> getCouple(String id) => (_db.select(
    _db.couples,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<Partner>> getPartners(String coupleId) => (_db.select(
    _db.partners,
  )..where((t) => t.coupleId.equals(coupleId) & t.deletedAt.isNull())).get();

  Future<FinTransaction?> getTransaction(String id) => (_db.select(
    _db.transactions,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<bool> transactionExists(String id) async =>
      (await (_db.select(
        _db.transactions,
      )..where((t) => t.id.equals(id))).getSingleOrNull()) !=
      null;

  Future<Receipt?> getReceipt(String id) => (_db.select(
    _db.receipts,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<ScheduledExpense?> getScheduled(String id) => (_db.select(
    _db.scheduledExpenses,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Goal?> getGoal(String id) =>
      (_db.select(_db.goals)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Holding?> getHolding(String id) => (_db.select(
    _db.holdings,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<IncomeConfirmation?> getConfirmation(String id) => (_db.select(
    _db.incomeConfirmations,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<CategoryBudget?> getCategoryBudget(String id) => (_db.select(
    _db.categoryBudgets,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<MarketQuote>> getQuotes() => _db.select(_db.marketQuotes).get();

  Future<bool> hasAnyCouple() async =>
      (await _db.select(_db.couples).get()).isNotEmpty;

  /// Salva la coppia e i profili appena creati (o letti) dal pairing cloud.
  /// Esistono già su Firestore, quindi non vengono accodati nell'outbox.
  Future<void> storeRemoteProfiles(
    Couple couple,
    List<Partner> partners,
  ) async {
    await _db.transaction(() async {
      await _db.into(_db.couples).insertOnConflictUpdate(couple.toInsertable());
      for (final p in partners) {
        await _db.into(_db.partners).insertOnConflictUpdate(p.toInsertable());
      }
    });
  }

  // ------------------------------------------------------------------ write
  DateTime _stamp() => DateTime.now();

  Future<void> _enqueue(String table, String id) async {
    if (!enqueueForSync) return;
    await _db
        .into(_db.outboxEntries)
        .insert(
          OutboxEntriesCompanion.insert(
            entityTable: table,
            rowId: id,
            enqueuedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _afterWrite(String table, String id) async {
    await _enqueue(table, id);
    onLocalWrite?.call();
  }

  Future<void> saveCouple(Couple c) async {
    final row = c.copyWith(updatedAt: _stamp());
    await _db.into(_db.couples).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(c.tableName, c.id);
  }

  Future<void> savePartner(Partner p) async {
    final row = p.copyWith(updatedAt: _stamp());
    await _db.into(_db.partners).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(p.tableName, p.id);
  }

  Future<void> saveAccount(Account a) async {
    final row = a.copyWith(updatedAt: _stamp());
    await _db.into(_db.accounts).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(a.tableName, a.id);
  }

  Future<void> saveIncome(Income i) async {
    final row = i.copyWith(updatedAt: _stamp());
    await _db.into(_db.incomes).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(i.tableName, i.id);
  }

  Future<void> saveGoal(Goal g) async {
    final row = g.copyWith(updatedAt: _stamp());
    await _db.into(_db.goals).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(g.tableName, g.id);
  }

  Future<void> saveRecurring(RecurringRule r) async {
    final row = r.copyWith(updatedAt: _stamp());
    await _db
        .into(_db.recurringRules)
        .insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(r.tableName, r.id);
  }

  Future<void> saveScheduled(ScheduledExpense s) async {
    final row = s.copyWith(updatedAt: _stamp());
    await _db
        .into(_db.scheduledExpenses)
        .insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(s.tableName, s.id);
  }

  Future<void> saveTransaction(FinTransaction t) async {
    final row = t.copyWith(updatedAt: _stamp());
    await _db.into(_db.transactions).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(t.tableName, t.id);
  }

  Future<void> saveReceipt(Receipt r) async {
    final row = r.copyWith(updatedAt: _stamp());
    await _db.into(_db.receipts).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(r.tableName, r.id);
  }

  Future<void> saveWishlistItem(WishlistItem w) async {
    final row = w.copyWith(updatedAt: _stamp());
    await _db
        .into(_db.wishlistItems)
        .insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(w.tableName, w.id);
  }

  Future<void> saveHolding(Holding h) async {
    final row = h.copyWith(updatedAt: _stamp());
    await _db.into(_db.holdings).insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(h.tableName, h.id);
  }

  Future<void> saveConfirmation(IncomeConfirmation c) async {
    final row = c.copyWith(updatedAt: _stamp());
    await _db
        .into(_db.incomeConfirmations)
        .insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(c.tableName, c.id);
  }

  Future<void> saveCategoryBudget(CategoryBudget b) async {
    final row = b.copyWith(updatedAt: _stamp());
    await _db
        .into(_db.categoryBudgets)
        .insertOnConflictUpdate(row.toInsertable());
    await _afterWrite(b.tableName, b.id);
  }

  /// Aggiorna la cache delle quotazioni (solo locale, mai sincronizzata).
  Future<void> saveQuotes(Iterable<MarketQuote> quotes) async {
    if (quotes.isEmpty) return;
    await _db.batch((b) {
      for (final q in quotes) {
        b.insert(
          _db.marketQuotes,
          q.toInsertable(),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  /// Esegue più scritture in un'unica transazione del database locale.
  Future<T> inTransaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  // ------------------------------------------------------- soft delete
  /// Elimina (soft) un movimento; se [actorPartnerId] è indicato (modalità
  /// cloud), scollega lo scontrino solo se appartiene allo stesso partner
  /// (le regole Firestore consentono al solo proprietario di modificare lo
  /// scontrino).
  Future<void> deleteTransaction(
    FinTransaction t, {
    String? actorPartnerId,
  }) async {
    await _db.transaction(() async {
      await saveTransaction(t.copyWith(deletedAt: DateTime.now()));
      // Uno scontrino collegato resta in archivio ma perde il collegamento.
      if (t.receiptId != null) {
        final receipt = await getReceipt(t.receiptId!);
        if (receipt != null &&
            (actorPartnerId == null || receipt.ownerId == actorPartnerId)) {
          await saveReceipt(receipt.copyWith(transactionId: null));
        }
      }
    });
  }

  Future<void> deleteGoal(Goal g) =>
      saveGoal(g.copyWith(deletedAt: DateTime.now()));

  Future<void> deleteRecurring(RecurringRule r) =>
      saveRecurring(r.copyWith(deletedAt: DateTime.now()));

  Future<void> deleteScheduled(ScheduledExpense s) =>
      saveScheduled(s.copyWith(deletedAt: DateTime.now()));

  Future<void> deleteReceipt(Receipt r) =>
      saveReceipt(r.copyWith(deletedAt: DateTime.now()));

  Future<void> deleteWishlistItem(WishlistItem w) =>
      saveWishlistItem(w.copyWith(deletedAt: DateTime.now()));

  Future<void> deleteIncome(Income i) =>
      saveIncome(i.copyWith(deletedAt: DateTime.now()));

  Future<void> deleteHolding(Holding h) =>
      saveHolding(h.copyWith(deletedAt: DateTime.now()));

  Future<void> deleteCategoryBudget(CategoryBudget b) =>
      saveCategoryBudget(b.copyWith(deletedAt: DateTime.now()));

  /// Un conto con movimenti viene archiviato (chiuso) per non perdere lo storico.
  Future<void> archiveAccount(Account a) =>
      saveAccount(a.copyWith(archivedAt: DateTime.now()));

  Future<void> restoreAccount(Account a) =>
      saveAccount(a.copyWith(archivedAt: null));

  /// Eliminazione (logica) di un conto creato per errore: consentita solo se
  /// nessun movimento, entrata, ricorrenza o spesa programmata lo usa, così
  /// saldi e storico non cambiano. Altrimenti il conto va archiviato.
  Future<void> deleteAccount(Account a) async {
    final inUse = await isAccountInUse(a.id);
    if (inUse) {
      throw StateError('Il conto ${a.id} ha dati collegati: va archiviato');
    }
    await saveAccount(a.copyWith(deletedAt: DateTime.now()));
  }

  /// Vero se il conto compare in movimenti, entrate, ricorrenze o spese
  /// programmate non eliminate.
  Future<bool> isAccountInUse(String accountId) async {
    final tx =
        await (_db.select(_db.transactions)
              ..where(
                (t) =>
                    (t.accountId.equals(accountId) |
                        t.toAccountId.equals(accountId)) &
                    t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    if (tx.isNotEmpty) return true;
    final incomes =
        await (_db.select(_db.incomes)
              ..where(
                (t) => t.accountId.equals(accountId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    if (incomes.isNotEmpty) return true;
    final rules =
        await (_db.select(_db.recurringRules)
              ..where(
                (t) =>
                    (t.accountId.equals(accountId) |
                        t.toAccountId.equals(accountId)) &
                    t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    if (rules.isNotEmpty) return true;
    final scheduled =
        await (_db.select(_db.scheduledExpenses)
              ..where(
                (t) => t.accountId.equals(accountId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    if (scheduled.isNotEmpty) return true;
    final holdings =
        await (_db.select(_db.holdings)
              ..where(
                (t) => t.accountId.equals(accountId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    if (holdings.isNotEmpty) return true;
    final confirmations =
        await (_db.select(_db.incomeConfirmations)
              ..where(
                (t) => t.accountId.equals(accountId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    return confirmations.isNotEmpty;
  }

  // ------------------------------------------------------- operazioni
  /// Aggiorna uno stipendio "da una certa data": chiude la versione attuale e
  /// ne crea una nuova con lo stesso seriesId (lo storico resta intatto).
  Future<Income> reviseIncome(
    Income current,
    Income revised,
    DateTime effectiveFrom,
  ) async {
    final from = DateTime(
      effectiveFrom.year,
      effectiveFrom.month,
      effectiveFrom.day,
    );
    if (!from.isAfter(current.validFrom)) {
      // Modifica retroattiva dalla data d'inizio: si aggiorna la versione stessa.
      final updated = revised.copyWith(
        validFrom: current.validFrom,
        validTo: current.validTo,
      );
      await saveIncome(updated);
      return updated;
    }
    final next = Income(
      id: Ids.newId(),
      coupleId: current.coupleId,
      partnerId: current.partnerId,
      seriesId: current.seriesId,
      label: revised.label,
      kind: revised.kind,
      amountCents: revised.amountCents,
      payDay: revised.payDay,
      accountId: revised.accountId,
      hasThirteenth: revised.hasThirteenth,
      thirteenthMonth: revised.thirteenthMonth,
      hasFourteenth: revised.hasFourteenth,
      fourteenthMonth: revised.fourteenthMonth,
      amortizeExtras: revised.amortizeExtras,
      autoPost: revised.autoPost,
      validFrom: from,
      validTo: current.validTo,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _db.transaction(() async {
      await saveIncome(
        current.copyWith(
          validTo: DateTime(from.year, from.month, from.day - 1),
        ),
      );
      await saveIncome(next);
    });
    return next;
  }

  /// Scrive un insieme di entità in un'unica transazione.
  Future<void> saveBundle(EntityBundle bundle) async {
    await _db.transaction(() async {
      for (final c in bundle.couples) {
        await saveCouple(c);
      }
      for (final p in bundle.partners) {
        await savePartner(p);
      }
      for (final a in bundle.accounts) {
        await saveAccount(a);
      }
      for (final i in bundle.incomes) {
        await saveIncome(i);
      }
      for (final g in bundle.goals) {
        await saveGoal(g);
      }
      for (final r in bundle.recurring) {
        await saveRecurring(r);
      }
      for (final s in bundle.scheduled) {
        await saveScheduled(s);
      }
      await _db.batch((b) {
        for (final t in bundle.transactions) {
          b.insert(
            _db.transactions,
            t.toInsertable(),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
      for (final t in bundle.transactions) {
        await _enqueue(t.tableName, t.id);
      }
      for (final r in bundle.receipts) {
        await saveReceipt(r);
      }
      for (final w in bundle.wishlist) {
        await saveWishlistItem(w);
      }
      for (final h in bundle.holdings) {
        await saveHolding(h);
      }
      for (final c in bundle.confirmations) {
        await saveConfirmation(c);
      }
      for (final b in bundle.categoryBudgets) {
        await saveCategoryBudget(b);
      }
    });
    await saveQuotes(bundle.quotes);
    onLocalWrite?.call();
  }

  /// Registra le occorrenze maturate di ricorrenze e stipendi (idempotente:
  /// gli ID deterministici impediscono i doppioni anche tra due telefoni).
  ///
  /// Gli stipendi arrivano il giorno lavorativo precedente se il giorno di
  /// paga cade nel weekend o in un festivo; i mesi già confermati
  /// ([confirmedKeys], chiavi "serie|mese") non vengono toccati perché
  /// l'accredito reale è già stato registrato dalla conferma.
  Future<int> postDueOccurrences({
    required List<RecurringRule> rules,
    required List<Income> incomes,
    required String coupleId,
    required String fallbackPartnerId,
    required Map<String, Account> accounts,
    required int Function(int amount, SplitMode? mode, int? ratioBp) shareA,
    SplitMode defaultSplitMode = SplitMode.proportional,
    String? couplePartnerId,
    Set<String> confirmedKeys = const {},
    DateTime? now,
  }) async {
    final today = Dates.dateOnly(now ?? DateTime.now());
    final from = Dates.addMonths(today, -2);
    final toInsert = <FinTransaction>[];

    for (final rule in rules) {
      if (!rule.autoPost || rule.isPaused || rule.deletedAt != null) continue;
      final account = accounts[rule.accountId];
      if (account == null || account.isArchived) continue;
      final created = Dates.dateOnly(rule.createdAt);
      final start = created.isAfter(from) ? created : from;
      for (final date in rule.occurrencesBetween(start, today)) {
        final id = Ids.recurringOccurrence(rule.id, date);
        if (await transactionExists(id)) continue;
        final isTransfer = rule.kind == RecurringKind.transfer;
        final shared = !isTransfer && (rule.isShared || rule.ownerId == null);
        final a = shared
            ? shareA(rule.amountCents, rule.splitMode, rule.splitRatioABp)
            : 0;
        toInsert.add(
          FinTransaction(
            id: id,
            coupleId: coupleId,
            kind: isTransfer ? TxKind.transfer : TxKind.expense,
            amountCents: rule.amountCents,
            accountId: rule.accountId,
            toAccountId: rule.toAccountId,
            partnerId:
                rule.ownerId ??
                account.ownerId ??
                couplePartnerId ??
                fallbackPartnerId,
            occurredOn: date,
            category: isTransfer ? null : rule.category,
            subcategory: rule.subcategory,
            merchant: rule.title,
            isShared: shared,
            splitMode: shared ? (rule.splitMode ?? defaultSplitMode) : null,
            shareACents: a,
            shareBCents: shared ? rule.amountCents - a : 0,
            isFixed: rule.isFixed,
            recurringId: rule.id,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
      }
    }

    // Controlla fino al mese successivo: uno stipendio con paga il 1° che cade
    // in un festivo o weekend (es. 1° gennaio) viene anticipato a fine mese.
    final nextMonth = DateTime(today.year, today.month + 1);
    for (final income in incomes) {
      if (!income.autoPost ||
          income.accountId == null ||
          income.deletedAt != null) {
        continue;
      }
      final account = accounts[income.accountId];
      if (account == null || account.isArchived) continue;
      final created = Dates.dateOnly(income.createdAt);
      final anchor = created.isAfter(from) ? created : from;
      var month = DateTime(anchor.year, anchor.month);
      while (!month.isAfter(nextMonth)) {
        final payDate = Dates.clampedDay(month.year, month.month, income.payDay);
        final creditDate = WorkingDays.onOrBefore(payDate);
        final confirmed = confirmedKeys.contains(
          '${income.seriesId}|${Dates.iso(DateTime(month.year, month.month))}',
        );
        if (!confirmed &&
            !creditDate.isAfter(today) &&
            !payDate.isBefore(created) &&
            income.isValidOn(payDate)) {
          final entries = <(String, String?)>[
            (income.label, null),
            // Il secondo campo entra nell'id deterministico: resta fisso
            // (in italiano) per non duplicare gli accrediti al cambio lingua.
            if (income.hasThirteenth && month.month == income.thirteenthMonth)
              (L10n.current.incomesThirteenth, '13ª mensilità'),
            if (income.hasFourteenth && month.month == income.fourteenthMonth)
              (L10n.current.incomesFourteenth, '14ª mensilità'),
          ];
          for (final (label, extra) in entries) {
            final id = Ids.incomeOccurrence(
              income.seriesId,
              payDate,
              extra: extra,
            );
            if (await transactionExists(id)) continue;
            toInsert.add(
              FinTransaction(
                id: id,
                coupleId: coupleId,
                kind: TxKind.income,
                amountCents: income.amountCents,
                accountId: income.accountId!,
                partnerId: income.partnerId,
                occurredOn: creditDate,
                merchant: label,
                isShared: false,
                shareACents: 0,
                shareBCents: 0,
                isFixed: true,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            );
          }
        }
        month = DateTime(month.year, month.month + 1);
      }
    }

    if (toInsert.isEmpty) return 0;
    await saveBundle(EntityBundle(transactions: toInsert));
    return toInsert.length;
  }

  // ------------------------------------------------------------ outbox
  Future<List<OutboxEntry>> pendingOutbox() => (_db.select(
    _db.outboxEntries,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  Future<int> pendingCount() async {
    final count = _db.outboxEntries.id.count();
    final row = await (_db.selectOnly(
      _db.outboxEntries,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Stream<int> watchPendingCount() {
    final count = _db.outboxEntries.id.count();
    return (_db.selectOnly(
      _db.outboxEntries,
    )..addColumns([count])).watchSingle().map((row) => row.read(count) ?? 0);
  }

  Future<void> wipeAll() async {
    await _db.wipe();
    await onWipe?.call();
  }
}
