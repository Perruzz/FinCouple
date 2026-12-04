import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:flutter_test/flutter_test.dart';

/// Migrazione del database locale v2 (v1.1.x) / v3 (v1.2.x) → v4 (Soglie
/// mensili per macroarea + indici): i dati esistenti restano intatti.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('v2 → v4: nuove tabelle, colonne e indici con dati esistenti intatti', () async {
    final schemaV2 = File('test/fixtures/schema_v2.sql')
        .readAsStringSync()
        .split(';\n')
        .where((s) => s.trim().isNotEmpty);
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in schemaV2) {
            if (statement.contains('sqlite_sequence')) continue;
            raw.execute(statement);
          }
          raw.execute(
            'INSERT INTO transactions (id, created_at, updated_at, couple_id, '
            'kind, amount_cents, account_id, partner_id, occurred_on, '
            'is_shared, share_a_cents, share_b_cents, is_fixed) VALUES '
            "('t1', '2026-11-01T10:00:00.000', '2026-11-01T10:00:00.000', "
            "'c', 'expense', 1250, 'a', 'p', '2026-11-01T00:00:00.000', 0, 0, "
            '0, 0)',
          );
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);

    final txs = await db.select(db.transactions).get();
    expect(txs.single.id, 't1');
    expect(txs.single.amountCents, 1250);
    expect(txs.single.holdingId, isNull);
    expect(txs.single.quantity, isNull);

    final now = DateTime(2026, 12, 4);
    await db
        .into(db.holdings)
        .insert(
          Holding(
            id: 'h1',
            coupleId: 'c',
            accountId: 'a',
            symbol: 'VWCE.DE',
            name: 'VWCE',
            type: InstrumentType.etf,
            currency: 'EUR',
            quantity: 12.4508,
            avgCost: 98.12,
            createdAt: now,
            updatedAt: now,
          ).toInsertable(),
        );
    final holding = (await db.select(db.holdings).get()).single;
    expect(holding.quantity, 12.4508);
    expect(await db.select(db.incomeConfirmations).get(), isEmpty);
    expect(await db.select(db.marketQuotes).get(), isEmpty);

    await db
        .into(db.categoryBudgets)
        .insert(
          CategoryBudget(
            id: 'cb1',
            coupleId: 'c',
            category: 'alimentari',
            monthlyLimitCents: 50000,
            isPrivate: false,
            createdAt: now,
            updatedAt: now,
          ).toInsertable(),
        );
    final budget = (await db.select(db.categoryBudgets).get()).single;
    expect(budget.category, 'alimentari');
    expect(budget.monthlyLimitCents, 50000);
    expect(budget.isCouple, isTrue);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 4);
  });

  test('v3 → v4: aggiunge category_budgets e indici senza perdere holdings o movimenti', () async {
    final schemaV2 = File('test/fixtures/schema_v2.sql')
        .readAsStringSync()
        .split(';\n')
        .where((s) => s.trim().isNotEmpty);
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in schemaV2) {
            if (statement.contains('sqlite_sequence')) continue;
            raw.execute(statement);
          }
          // Porta manualmente lo schema allo stato v3 prima di aprire AppDatabase.
          raw.execute('ALTER TABLE transactions ADD COLUMN holding_id TEXT');
          raw.execute('ALTER TABLE transactions ADD COLUMN quantity REAL');
          raw.execute(
            'CREATE TABLE holdings ('
            'id TEXT NOT NULL PRIMARY KEY, '
            'created_at DATETIME NOT NULL, '
            'updated_at DATETIME NOT NULL, '
            'deleted_at DATETIME, '
            'couple_id TEXT NOT NULL, '
            'account_id TEXT NOT NULL, '
            'symbol TEXT NOT NULL, '
            'name TEXT NOT NULL, '
            'asset_type TEXT NOT NULL, '
            'currency TEXT NOT NULL, '
            'exchange TEXT, '
            'quantity REAL NOT NULL, '
            'avg_cost REAL, '
            'manual_price REAL)',
          );
          raw.execute(
            'CREATE TABLE market_quotes ('
            'symbol TEXT NOT NULL PRIMARY KEY, '
            'currency TEXT NOT NULL, '
            'price REAL NOT NULL, '
            'previous_close REAL, '
            'change_percent REAL, '
            'market_state TEXT NOT NULL, '
            'fetched_at DATETIME NOT NULL, '
            'source TEXT NOT NULL)',
          );
          raw.execute(
            'CREATE TABLE income_confirmations ('
            'id TEXT NOT NULL PRIMARY KEY, '
            'created_at DATETIME NOT NULL, '
            'updated_at DATETIME NOT NULL, '
            'deleted_at DATETIME, '
            'couple_id TEXT NOT NULL, '
            'partner_id TEXT NOT NULL, '
            'series_id TEXT NOT NULL, '
            'income_id TEXT NOT NULL, '
            'month DATETIME NOT NULL, '
            'pay_date DATETIME NOT NULL, '
            'expected_cents INTEGER NOT NULL, '
            'amount_cents INTEGER NOT NULL, '
            'account_id TEXT, '
            'transaction_id TEXT, '
            'confirmed_at DATETIME NOT NULL)',
          );
          raw.execute(
            'INSERT INTO holdings (id, created_at, updated_at, couple_id, '
            'account_id, symbol, name, asset_type, currency, quantity) VALUES '
            "('h-v3', '2026-11-15T10:00:00.000', '2026-11-15T10:00:00.000', "
            "'c', 'pac', 'SWDA.MI', 'iShares MSCI World', 'etf', 'EUR', 10.5)",
          );
          raw.execute('PRAGMA user_version = 3');
        },
      ),
    );
    addTearDown(db.close);

    final holdings = await db.select(db.holdings).get();
    expect(holdings.single.id, 'h-v3');
    expect(holdings.single.quantity, 10.5);

    final now = DateTime(2026, 12, 4);
    await db
        .into(db.categoryBudgets)
        .insert(
          CategoryBudget(
            id: 'cb-priv',
            coupleId: 'c',
            ownerId: 'p1',
            category: 'ristoranti',
            monthlyLimitCents: 20000,
            isPrivate: true,
            createdAt: now,
            updatedAt: now,
          ).toInsertable(),
        );
    final saved = (await db.select(db.categoryBudgets).get()).single;
    expect(saved.isPrivate, isTrue);
    expect(saved.ownerId, 'p1');

    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND name LIKE '%_idx'",
        )
        .get();
    expect(
      indexes.map((r) => r.read<String>('name')),
      containsAll([
        'category_budgets_couple_idx',
        'holdings_couple_idx',
        'outbox_table_row_idx',
        'transactions_to_account_idx',
      ]),
    );
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 4);
  });

  test('v3 → v4: idempotente anche se gli indici v4 esistono già', () async {
    final schemaV2 = File('test/fixtures/schema_v2.sql')
        .readAsStringSync()
        .split(';\n')
        .where((s) => s.trim().isNotEmpty);
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in schemaV2) {
            if (statement.contains('sqlite_sequence')) continue;
            raw.execute(statement);
          }
          raw.execute('ALTER TABLE transactions ADD COLUMN holding_id TEXT');
          raw.execute('ALTER TABLE transactions ADD COLUMN quantity REAL');
          raw.execute(
            'CREATE TABLE holdings ('
            'id TEXT NOT NULL PRIMARY KEY, '
            'created_at DATETIME NOT NULL, '
            'updated_at DATETIME NOT NULL, '
            'deleted_at DATETIME, '
            'couple_id TEXT NOT NULL, '
            'account_id TEXT NOT NULL, '
            'symbol TEXT NOT NULL, '
            'name TEXT NOT NULL, '
            'asset_type TEXT NOT NULL, '
            'currency TEXT NOT NULL, '
            'exchange TEXT, '
            'quantity REAL NOT NULL, '
            'avg_cost REAL, '
            'manual_price REAL)',
          );
          raw.execute(
            'CREATE TABLE market_quotes ('
            'symbol TEXT NOT NULL PRIMARY KEY, '
            'currency TEXT NOT NULL, '
            'price REAL NOT NULL, '
            'previous_close REAL, '
            'change_percent REAL, '
            'market_state TEXT NOT NULL, '
            'fetched_at DATETIME NOT NULL, '
            'source TEXT NOT NULL)',
          );
          raw.execute(
            'CREATE TABLE income_confirmations ('
            'id TEXT NOT NULL PRIMARY KEY, '
            'created_at DATETIME NOT NULL, '
            'updated_at DATETIME NOT NULL, '
            'deleted_at DATETIME, '
            'couple_id TEXT NOT NULL, '
            'partner_id TEXT NOT NULL, '
            'series_id TEXT NOT NULL, '
            'income_id TEXT NOT NULL, '
            'month DATETIME NOT NULL, '
            'pay_date DATETIME NOT NULL, '
            'expected_cents INTEGER NOT NULL, '
            'amount_cents INTEGER NOT NULL, '
            'account_id TEXT, '
            'transaction_id TEXT, '
            'confirmed_at DATETIME NOT NULL)',
          );
          // Indici già presenti prima dell'upgrade: CREATE INDEX IF NOT EXISTS
          // deve completare senza errori.
          raw.execute(
            'CREATE INDEX holdings_couple_idx ON holdings (couple_id)',
          );
          raw.execute(
            'CREATE INDEX outbox_table_row_idx '
            'ON outbox_entries (entity_table, row_id)',
          );
          raw.execute(
            'CREATE INDEX transactions_to_account_idx '
            'ON transactions (to_account_id)',
          );
          raw.execute('PRAGMA user_version = 3');
        },
      ),
    );
    addTearDown(db.close);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 4);
    expect(await db.select(db.categoryBudgets).get(), isEmpty);
  });
}
