// I custom row class usano `generateInsertable` per restare indipendenti da
// drift: le entità di dominio non conoscono il database.
// ignore_for_file: deprecated_member_use

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/entities/entities.dart';
import '../../domain/enums.dart';

part 'app_database.g.dart';

/// Colonne comuni a tutte le tabelle sincronizzate.
mixin SyncColumns on Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(Couple, generateInsertable: true)
class Couples extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get inviteCode => text().nullable()();
  TextColumn get splitMode => textEnum<SplitMode>()();
  IntColumn get splitRatioABp => integer().withDefault(const Constant(5000))();
  IntColumn get safetyBufferBp => integer().withDefault(const Constant(1000))();
  TextColumn get createdBy => text().nullable()();
}

@UseRowClass(Partner, generateInsertable: true)
@TableIndex(name: 'partners_couple_idx', columns: {#coupleId})
class Partners extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get displayName => text()();
  // Colonna storica `emoji`: contiene la chiave dell'avatar vettoriale.
  TextColumn get iconKey => text().named('emoji')();
  IntColumn get colorIndex => integer()();
  TextColumn get role => textEnum<PartnerRole>()();
}

@UseRowClass(Account, generateInsertable: true)
@TableIndex(name: 'accounts_couple_idx', columns: {#coupleId})
class Accounts extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get ownerId => text().nullable()();
  BoolColumn get isJoint => boolean()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<AccountType>()();
  TextColumn get visibility => textEnum<AccountVisibility>()();
  IntColumn get openingBalanceCents => integer()();
  DateTimeColumn get openingDate => dateTime()();
  IntColumn get colorIndex => integer()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  IntColumn get sortOrder => integer()();
  IntColumn get balanceCacheCents => integer().nullable()();
}

@UseRowClass(Income, generateInsertable: true)
@TableIndex(name: 'incomes_couple_idx', columns: {#coupleId})
class Incomes extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get partnerId => text()();
  TextColumn get seriesId => text()();
  TextColumn get label => text()();
  TextColumn get kind => textEnum<IncomeKind>()();
  IntColumn get amountCents => integer()();
  IntColumn get payDay => integer()();
  TextColumn get accountId => text().nullable()();
  BoolColumn get hasThirteenth => boolean()();
  IntColumn get thirteenthMonth => integer()();
  BoolColumn get hasFourteenth => boolean()();
  IntColumn get fourteenthMonth => integer()();
  BoolColumn get amortizeExtras => boolean()();
  BoolColumn get autoPost => boolean()();
  DateTimeColumn get validFrom => dateTime()();
  DateTimeColumn get validTo => dateTime().nullable()();
}

@UseRowClass(Goal, generateInsertable: true)
@TableIndex(name: 'goals_couple_idx', columns: {#coupleId})
class Goals extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get name => text()();
  // Colonna storica `emoji`: contiene la chiave dell'icona dell'obiettivo.
  TextColumn get iconKey => text().named('emoji')();
  IntColumn get colorIndex => integer()();
  TextColumn get kind => textEnum<GoalKind>()();
  IntColumn get targetCents => integer()();
  DateTimeColumn get targetDate => dateTime()();
  IntColumn get initialSavedCents => integer()();
  IntColumn get monthlyPlanCents => integer().nullable()();
  IntColumn get priority => integer()();
  BoolColumn get isPrivate => boolean()();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

@UseRowClass(RecurringRule, generateInsertable: true)
@TableIndex(name: 'recurring_couple_idx', columns: {#coupleId})
class RecurringRules extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()();
  TextColumn get kind => textEnum<RecurringKind>()();
  TextColumn get title => text()();
  IntColumn get amountCents => integer()();
  TextColumn get category => text().nullable()();
  TextColumn get subcategory => text().nullable()();
  TextColumn get frequency => textEnum<Frequency>()();
  IntColumn get dayOfMonth => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  BoolColumn get isShared => boolean()();
  TextColumn get splitMode => textEnum<SplitMode>().nullable()();
  IntColumn get splitRatioABp => integer().nullable()();
  BoolColumn get isFixed => boolean()();
  BoolColumn get autoPost => boolean()();
  BoolColumn get isPaused => boolean()();
  IntColumn get reminderDaysBefore => integer()();
}

@UseRowClass(ScheduledExpense, generateInsertable: true)
@TableIndex(name: 'scheduled_couple_idx', columns: {#coupleId, #dueDate})
class ScheduledExpenses extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get accountId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get category => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get dueDate => dateTime()();
  DateTimeColumn get periodEnd => dateTime().nullable()();
  BoolColumn get isUncertain => boolean()();
  IntColumn get amountCents => integer()();
  IntColumn get minAmountCents => integer().nullable()();
  IntColumn get maxAmountCents => integer().nullable()();
  TextColumn get status => textEnum<ScheduledStatus>()();
  TextColumn get convertedTransactionId => text().nullable()();
  IntColumn get reminderDaysBefore => integer()();
  BoolColumn get isShared => boolean()();
  TextColumn get splitMode => textEnum<SplitMode>().nullable()();
  IntColumn get splitRatioABp => integer().nullable()();
}

@UseRowClass(FinTransaction, generateInsertable: true)
@TableIndex(
  name: 'transactions_couple_date_idx',
  columns: {#coupleId, #occurredOn},
)
@TableIndex(name: 'transactions_account_idx', columns: {#accountId})
@TableIndex(name: 'transactions_to_account_idx', columns: {#toAccountId})
class Transactions extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get kind => textEnum<TxKind>()();
  IntColumn get amountCents => integer()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()();
  TextColumn get partnerId => text()();
  DateTimeColumn get occurredOn => dateTime()();
  TextColumn get category => text().nullable()();
  TextColumn get subcategory => text().nullable()();
  TextColumn get merchant => text().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get isShared => boolean()();
  TextColumn get splitMode => textEnum<SplitMode>().nullable()();
  IntColumn get shareACents => integer()();
  IntColumn get shareBCents => integer()();
  BoolColumn get isFixed => boolean()();
  TextColumn get receiptId => text().nullable()();
  TextColumn get recurringId => text().nullable()();
  TextColumn get scheduledId => text().nullable()();
  TextColumn get goalId => text().nullable()();
  // v3: acquisti e vendite di quote nel Conto Titoli.
  TextColumn get holdingId => text().nullable()();
  RealColumn get quantity => real().nullable()();
}

/// Posizioni dei Conti Titoli (v3).
@UseRowClass(Holding, generateInsertable: true)
@TableIndex(name: 'holdings_account_idx', columns: {#accountId})
@TableIndex(name: 'holdings_couple_idx', columns: {#coupleId})
class Holdings extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get accountId => text()();
  TextColumn get symbol => text()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<InstrumentType>().named('asset_type')();
  TextColumn get currency => text()();
  TextColumn get exchange => text().nullable()();
  RealColumn get quantity => real()();
  RealColumn get avgCost => real().nullable()();
  RealColumn get manualPrice => real().nullable()();
}

/// Conferme dello stipendio reale del mese (v3).
@UseRowClass(IncomeConfirmation, generateInsertable: true)
@TableIndex(name: 'confirmations_couple_idx', columns: {#coupleId})
class IncomeConfirmations extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get partnerId => text()();
  TextColumn get seriesId => text()();
  TextColumn get incomeId => text()();
  DateTimeColumn get month => dateTime()();
  DateTimeColumn get payDate => dateTime()();
  IntColumn get expectedCents => integer()();
  IntColumn get amountCents => integer()();
  TextColumn get accountId => text().nullable()();
  TextColumn get transactionId => text().nullable()();
  DateTimeColumn get confirmedAt => dateTime()();
}

/// Cache locale delle quotazioni e dei tassi di cambio (v3, non sincronizzata).
@UseRowClass(MarketQuote, generateInsertable: true)
class MarketQuotes extends Table {
  TextColumn get symbol => text()();
  TextColumn get name => text().nullable()();
  TextColumn get currency => text()();
  RealColumn get price => real()();
  RealColumn get previousClose => real().nullable()();
  RealColumn get changePercent => real().nullable()();
  TextColumn get marketState => textEnum<MarketState>()();
  TextColumn get exchange => text().nullable()();
  TextColumn get instrumentType => text().nullable()();
  DateTimeColumn get quoteTime => dateTime().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();
  TextColumn get source => text()();

  @override
  Set<Column<Object>> get primaryKey => {symbol};
}

@UseRowClass(Receipt, generateInsertable: true)
@TableIndex(name: 'receipts_couple_idx', columns: {#coupleId})
class Receipts extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get ownerId => text()();
  TextColumn get transactionId => text().nullable()();
  TextColumn get merchant => text().nullable()();
  IntColumn get totalCents => integer().nullable()();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get rawText => text().nullable()();
  TextColumn get localPath => text().nullable()();
  TextColumn get storagePath => text().nullable()();
  IntColumn get warrantyMonths => integer().nullable()();
  DateTimeColumn get warrantyExpiresOn => dateTime().nullable()();
  TextColumn get note => text().nullable()();
}

@UseRowClass(WishlistItem, generateInsertable: true)
@TableIndex(name: 'wishlist_couple_idx', columns: {#coupleId})
class WishlistItems extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get addedBy => text()();
  TextColumn get listType => textEnum<WishlistType>()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();
  TextColumn get url => text().nullable()();
  IntColumn get estimatedCents => integer().nullable()();
  IntColumn get priority => integer()();
  TextColumn get forPartnerId => text().nullable()();
  BoolColumn get isDone => boolean()();
  TextColumn get convertedGoalId => text().nullable()();
  TextColumn get convertedTransactionId => text().nullable()();
}

/// Soglie di spesa mensili per macroarea (v4).
@UseRowClass(CategoryBudget, generateInsertable: true)
@TableIndex(name: 'category_budgets_couple_idx', columns: {#coupleId})
class CategoryBudgets extends Table with SyncColumns {
  TextColumn get coupleId => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get category => text()();
  IntColumn get monthlyLimitCents => integer()();
  BoolColumn get isPrivate => boolean()();
}

/// Coda delle modifiche locali da inviare a Firestore (pattern "outbox").
@DataClassName('OutboxEntry')
@TableIndex(name: 'outbox_table_row_idx', columns: {#entityTable, #rowId})
class OutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityTable => text()();
  TextColumn get rowId => text()();
  DateTimeColumn get enqueuedAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
}

/// Stato remoto (Firestore) delle righe la cui posizione o visibilità dipende
/// da altri dati.
///
/// * Movimenti: [accountId] è il conto nel cui percorso vive il documento
///   (`accounts/{accountId}/transactions`) e [partnerVisible] indica se esiste
///   la copia in `shared_transactions`. Servono a lasciare una "lapide" nel
///   vecchio percorso quando il movimento cambia conto o smette di essere
///   visibile al partner.
/// * Scontrini: [partnerVisible] è il valore pubblicato di `partner_visible`.
@DataClassName('RemoteRef')
class RemoteRefs extends Table {
  TextColumn get entityTable => text()();
  TextColumn get rowId => text()();
  TextColumn get accountId => text().nullable()();
  BoolColumn get partnerVisible =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {entityTable, rowId};
}

@DriftDatabase(
  tables: [
    Couples,
    Partners,
    Accounts,
    Incomes,
    Goals,
    RecurringRules,
    ScheduledExpenses,
    Transactions,
    Receipts,
    WishlistItems,
    OutboxEntries,
    RemoteRefs,
    Holdings,
    IncomeConfirmations,
    MarketQuotes,
    CategoryBudgets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// v2: tabella `remote_refs` per il sync con Firestore.
  /// v3: Conto Titoli (posizioni, quotazioni in cache, compravendite sui
  /// movimenti) e conferme dello stipendio reale.
  /// v4: soglie mensili per macroarea (`category_budgets`) e indici di query.
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(remoteRefs);
      if (from < 3) {
        // Solo aggiunte: nessun dato esistente viene toccato.
        await m.addColumn(transactions, transactions.holdingId);
        await m.addColumn(transactions, transactions.quantity);
        await m.createTable(holdings);
        await m.createIndex(holdingsAccountIdx);
        await m.createTable(incomeConfirmations);
        await m.createIndex(confirmationsCoupleIdx);
        await m.createTable(marketQuotes);
      }
      if (from < 4) {
        await m.createTable(categoryBudgets);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS category_budgets_couple_idx '
          'ON category_budgets (couple_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS holdings_couple_idx '
          'ON holdings (couple_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS outbox_table_row_idx '
          'ON outbox_entries (entity_table, row_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS transactions_to_account_idx '
          'ON transactions (to_account_id)',
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(name: 'fincouple');

  /// Cancella tutti i dati locali (reset demo / logout dal cloud).
  Future<void> wipe() async {
    await transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
    // Svuota il log WAL così i dati eliminati non restano su disco.
    try {
      await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    } catch (_) {
      // Database in memoria nei test: ignora.
    }
  }
}
