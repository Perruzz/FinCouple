import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:flutter_test/flutter_test.dart';

/// Migrazione del database locale v2 (v1.1.x) → v3 (Conto Titoli e conferme
/// dello stipendio): i dati esistenti restano intatti.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('v2 → v3: nuove tabelle e colonne, movimenti esistenti intatti', () async {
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
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);
  });
}
