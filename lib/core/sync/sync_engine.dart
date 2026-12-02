import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local/app_database.dart';
import '../domain/entities/entities.dart';
import '../services/cloud_service.dart';

enum SyncPhase { idle, syncing, offline, error }

@immutable
class SyncStatus {
  const SyncStatus({
    required this.phase,
    this.pending = 0,
    this.lastSyncAt,
    this.message,
    this.realtimeConnected = false,
  });

  final SyncPhase phase;
  final int pending;
  final DateTime? lastSyncAt;
  final String? message;
  final bool realtimeConnected;

  SyncStatus copyWith({
    SyncPhase? phase,
    int? pending,
    DateTime? lastSyncAt,
    String? message,
    bool? realtimeConnected,
  }) => SyncStatus(
    phase: phase ?? this.phase,
    pending: pending ?? this.pending,
    lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    message: message,
    realtimeConnected: realtimeConnected ?? this.realtimeConnected,
  );

  static const initial = SyncStatus(phase: SyncPhase.idle);
}

/// Motore di sincronizzazione offline-first con Supabase.
///
/// * **Push** — ogni scrittura locale finisce nell'outbox; il motore invia le
///   righe con upsert a blocchi, nell'ordine richiesto dalle foreign key.
/// * **Pull** — all'avvio scarica le righe modificate dopo l'ultimo pull
///   (`updated_at` impostato dal server → orologio unico).
/// * **Realtime** — le modifiche del partner arrivano via `postgres_changes`
///   e vengono applicate al database locale (che aggiorna subito la UI).
/// * **Conflitti** — last-write-wins; una riga con modifiche locali non
///   ancora inviate non viene sovrascritta finché il push non va a buon fine.
/// * **Privacy** — la RLS filtra ciò che arriva; la riconciliazione elimina le
///   copie locali di righe diventate invisibili (es. conto reso "Privato").
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.client,
    required this.coupleId,
    required this.prefs,
  });

  final AppDatabase db;
  final SupabaseClient client;
  final String coupleId;
  final SharedPreferences prefs;

  /// Ordine di invio compatibile con le foreign key dello schema.
  static const tables = [
    'couples',
    'partners',
    'accounts',
    'incomes',
    'goals',
    'recurring_rules',
    'scheduled_expenses',
    'transactions',
    'receipts',
    'wishlist_items',
  ];

  final _statusController = StreamController<SyncStatus>.broadcast();
  SyncStatus _status = SyncStatus.initial;
  RealtimeChannel? _channel;
  Timer? _debounce;
  Timer? _retryTimer;
  int _retryAttempt = 0;
  bool _pushing = false;
  bool _pushAgain = false;
  bool _disposed = false;

  Stream<SyncStatus> get statusStream => _statusController.stream;
  SyncStatus get status => _status;

  void _emit(SyncStatus status) {
    if (_disposed) return;
    _status = status;
    _statusController.add(status);
  }

  Future<void> start() async {
    _emit(
      _status.copyWith(
        phase: SyncPhase.syncing,
        message: 'Sincronizzazione in corso…',
      ),
    );
    try {
      await pullAll();
      await reconcile();
      _subscribe();
      await push();
      _emit(
        _status.copyWith(
          phase: SyncPhase.idle,
          lastSyncAt: DateTime.now(),
          pending: await _pendingCount(),
        ),
      );
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _debounce?.cancel();
    _retryTimer?.cancel();
    final channel = _channel;
    _channel = null;
    if (channel != null) await client.removeChannel(channel);
    await _statusController.close();
  }

  /// Da chiamare dopo ogni scrittura locale (con debounce).
  void schedulePush() {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 700),
      () => unawaited(push()),
    );
  }

  /// Sincronizzazione completa manuale ("Sincronizza ora").
  Future<void> syncNow() async {
    _emit(
      _status.copyWith(
        phase: SyncPhase.syncing,
        message: 'Sincronizzazione in corso…',
      ),
    );
    try {
      await push();
      await pullAll();
      await reconcile();
      _emit(
        _status.copyWith(
          phase: SyncPhase.idle,
          lastSyncAt: DateTime.now(),
          pending: await _pendingCount(),
        ),
      );
    } catch (e) {
      _handleError(e);
    }
  }

  // ================================================================== push
  Future<void> push() async {
    if (_disposed) return;
    if (_pushing) {
      _pushAgain = true;
      return;
    }
    _pushing = true;
    try {
      final entries = await (db.select(
        db.outboxEntries,
      )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
      if (entries.isEmpty) {
        _emit(_status.copyWith(pending: 0));
        return;
      }
      _emit(
        _status.copyWith(
          phase: SyncPhase.syncing,
          pending: entries.length,
          message: 'Invio modifiche…',
        ),
      );
      final byTable = groupBy(entries, (OutboxEntry e) => e.entityTable);
      for (final table in tables) {
        final group = byTable[table];
        if (group == null) continue;
        final maxId = group.map((e) => e.id).max;
        final ids = group.map((e) => e.rowId).toSet().toList();
        final rows = await _localRows(table, ids);
        final accepted = await _upsert(table, rows);
        final done = {
          ...accepted,
          ...ids.where((id) => rows.every((r) => r['id'] != id)),
        };
        await (db.delete(db.outboxEntries)..where(
              (t) =>
                  t.entityTable.equals(table) &
                  t.rowId.isIn(done) &
                  t.id.isSmallerOrEqualValue(maxId),
            ))
            .go();
      }
      _retryAttempt = 0;
      _emit(
        _status.copyWith(
          phase: SyncPhase.idle,
          lastSyncAt: DateTime.now(),
          pending: await _pendingCount(),
        ),
      );
    } catch (e) {
      _handleError(e);
    } finally {
      _pushing = false;
      if (_pushAgain) {
        _pushAgain = false;
        unawaited(push());
      }
    }
  }

  /// Upsert a blocchi; in caso di errore riprova riga per riga e scarta solo
  /// quelle rifiutate dal server per permessi/vincoli (non dalla rete).
  Future<Set<String>> _upsert(
    String table,
    List<Map<String, dynamic>> rows,
  ) async {
    final accepted = <String>{};
    for (final chunk in rows.slices(200)) {
      try {
        await client.from(table).upsert(chunk);
        accepted.addAll(chunk.map((r) => r['id'] as String));
      } on PostgrestException {
        for (final row in chunk) {
          try {
            await client.from(table).upsert(row);
            accepted.add(row['id'] as String);
          } on PostgrestException catch (e) {
            // 42501 = RLS, 23xxx = vincoli: la riga non potrà mai essere accettata.
            final code = e.code ?? '';
            if (code == '42501' ||
                code.startsWith('23') ||
                code.startsWith('22')) {
              debugPrint(
                'Sync: riga $table/${row['id']} scartata (${e.code}): ${e.message}',
              );
              accepted.add(row['id'] as String);
            } else {
              rethrow;
            }
          }
        }
      }
    }
    return accepted;
  }

  Future<List<Map<String, dynamic>>> _localRows(
    String table,
    List<String> ids,
  ) async {
    List<SyncEntity> entities;
    switch (table) {
      case 'couples':
        entities = await (db.select(
          db.couples,
        )..where((t) => t.id.isIn(ids))).get();
      case 'partners':
        entities = await (db.select(
          db.partners,
        )..where((t) => t.id.isIn(ids))).get();
      case 'accounts':
        entities = await (db.select(
          db.accounts,
        )..where((t) => t.id.isIn(ids))).get();
      case 'incomes':
        entities = await (db.select(
          db.incomes,
        )..where((t) => t.id.isIn(ids))).get();
      case 'goals':
        entities = await (db.select(
          db.goals,
        )..where((t) => t.id.isIn(ids))).get();
      case 'recurring_rules':
        entities = await (db.select(
          db.recurringRules,
        )..where((t) => t.id.isIn(ids))).get();
      case 'scheduled_expenses':
        entities = await (db.select(
          db.scheduledExpenses,
        )..where((t) => t.id.isIn(ids))).get();
      case 'transactions':
        entities = await (db.select(
          db.transactions,
        )..where((t) => t.id.isIn(ids))).get();
      case 'receipts':
        final receipts = await (db.select(
          db.receipts,
        )..where((t) => t.id.isIn(ids))).get();
        entities = [for (final r in receipts) await _ensureReceiptUploaded(r)];
      case 'wishlist_items':
        entities = await (db.select(
          db.wishlistItems,
        )..where((t) => t.id.isIn(ids))).get();
      default:
        entities = const [];
    }
    return entities.map((e) {
      final json = e.toJson();
      // updated_at è gestito dal server; created_at resta quello del client.
      json.remove('updated_at');
      // Il percorso locale della foto non ha senso sull'altro telefono.
      if (table == 'receipts') json['local_path'] = null;
      return json;
    }).toList();
  }

  /// Carica la foto dello scontrino su Storage prima di inviarne i metadati.
  Future<Receipt> _ensureReceiptUploaded(Receipt receipt) async {
    final local = receipt.localPath;
    if (receipt.storagePath != null || local == null) return receipt;
    final file = File(local);
    if (!file.existsSync()) return receipt;
    final path = await CloudService.instance.uploadReceipt(
      file: file,
      coupleId: coupleId,
      receiptId: receipt.id,
    );
    final updated = receipt.copyWith(storagePath: path);
    await db.into(db.receipts).insertOnConflictUpdate(updated.toInsertable());
    return updated;
  }

  // ================================================================== pull
  String _cursorKey(String table) => 'sync.$coupleId.pulled.$table';

  Future<void> pullAll() async {
    for (final table in tables) {
      await _pullTable(table);
    }
  }

  Future<void> _pullTable(String table) async {
    final since = prefs.getString(_cursorKey(table));
    const pageSize = 1000;
    var from = 0;
    String? maxUpdated = since;
    while (true) {
      var query = client.from(table).select();
      query = table == 'couples'
          ? query.eq('id', coupleId)
          : query.eq('couple_id', coupleId);
      if (since != null) query = query.gt('updated_at', since);
      final page = await query
          .order('updated_at', ascending: true)
          .range(from, from + pageSize - 1);
      for (final row in page) {
        await applyRemote(table, row);
        final updated = row['updated_at'] as String?;
        if (updated != null &&
            (maxUpdated == null || updated.compareTo(maxUpdated) > 0)) {
          maxUpdated = updated;
        }
      }
      if (page.length < pageSize) break;
      from += pageSize;
    }
    if (maxUpdated != null) {
      await prefs.setString(_cursorKey(table), maxUpdated);
    }
  }

  /// Applica una riga remota al database locale (se non ci sono modifiche
  /// locali in attesa per la stessa riga).
  Future<void> applyRemote(String table, Map<String, dynamic> json) async {
    final id = json['id'];
    if (id is! String) return;
    final pending =
        await (db.select(db.outboxEntries)
              ..where((t) => t.entityTable.equals(table) & t.rowId.equals(id))
              ..limit(1))
            .get();
    if (pending.isNotEmpty) return;

    switch (table) {
      case 'couples':
        await db
            .into(db.couples)
            .insertOnConflictUpdate(Couple.fromJson(json).toInsertable());
      case 'partners':
        await db
            .into(db.partners)
            .insertOnConflictUpdate(Partner.fromJson(json).toInsertable());
      case 'accounts':
        await db
            .into(db.accounts)
            .insertOnConflictUpdate(Account.fromJson(json).toInsertable());
      case 'incomes':
        await db
            .into(db.incomes)
            .insertOnConflictUpdate(Income.fromJson(json).toInsertable());
      case 'goals':
        await db
            .into(db.goals)
            .insertOnConflictUpdate(Goal.fromJson(json).toInsertable());
      case 'recurring_rules':
        await db
            .into(db.recurringRules)
            .insertOnConflictUpdate(
              RecurringRule.fromJson(json).toInsertable(),
            );
      case 'scheduled_expenses':
        await db
            .into(db.scheduledExpenses)
            .insertOnConflictUpdate(
              ScheduledExpense.fromJson(json).toInsertable(),
            );
      case 'transactions':
        await db
            .into(db.transactions)
            .insertOnConflictUpdate(
              FinTransaction.fromJson(json).toInsertable(),
            );
      case 'receipts':
        final remote = Receipt.fromJson(json);
        final local = await (db.select(
          db.receipts,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        // Conserva il percorso della foto se questo telefono la possiede.
        await db
            .into(db.receipts)
            .insertOnConflictUpdate(
              remote.copyWith(localPath: local?.localPath).toInsertable(),
            );
      case 'wishlist_items':
        await db
            .into(db.wishlistItems)
            .insertOnConflictUpdate(WishlistItem.fromJson(json).toInsertable());
    }
  }

  /// Rimuove le copie locali di righe che la RLS non rende più visibili.
  Future<void> reconcile() async {
    for (final table in tables.where(
      (t) => t != 'couples' && t != 'partners',
    )) {
      final remoteIds = <String>{};
      const pageSize = 1000;
      var from = 0;
      while (true) {
        final page = await client
            .from(table)
            .select('id')
            .eq('couple_id', coupleId)
            .order('id', ascending: true)
            .range(from, from + pageSize - 1);
        remoteIds.addAll(page.map((r) => r['id'] as String));
        if (page.length < pageSize) break;
        from += pageSize;
      }
      final pendingIds =
          (await (db.select(
                db.outboxEntries,
              )..where((t) => t.entityTable.equals(table))).get())
              .map((e) => e.rowId)
              .toSet();
      final keep = {...remoteIds, ...pendingIds};
      final localIds = await _localIds(table);
      final stale = localIds.where((id) => !keep.contains(id)).toList();
      if (stale.isEmpty) continue;
      await _deleteLocal(table, stale);
    }
  }

  Future<List<String>> _localIds(String table) async {
    final info = db.allTables.firstWhere((t) => t.actualTableName == table);
    final rows = await db
        .customSelect(
          'SELECT id FROM ${info.actualTableName} WHERE couple_id = ?',
          variables: [Variable.withString(coupleId)],
          readsFrom: {info},
        )
        .get();
    return rows.map((r) => r.read<String>('id')).toList();
  }

  Future<void> _deleteLocal(String table, List<String> ids) async {
    final info = db.allTables.firstWhere((t) => t.actualTableName == table);
    for (final chunk in ids.slices(500)) {
      final placeholders = List.filled(chunk.length, '?').join(', ');
      await db.customUpdate(
        'DELETE FROM ${info.actualTableName} WHERE id IN ($placeholders)',
        variables: [for (final id in chunk) Variable.withString(id)],
        updates: {info},
        updateKind: UpdateKind.delete,
      );
    }
  }

  // ============================================================== realtime
  void _subscribe() {
    if (_channel != null) return;
    var channel = client.channel('fincouple-$coupleId');
    for (final table in tables) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: table == 'couples' ? 'id' : 'couple_id',
          value: coupleId,
        ),
        callback: (payload) {
          final record = payload.newRecord;
          if (record.isEmpty) return;
          unawaited(_applyRealtime(table, record));
        },
      );
    }
    _channel = channel.subscribe((status, error) {
      final connected = status == RealtimeSubscribeStatus.subscribed;
      _emit(
        _status.copyWith(
          realtimeConnected: connected,
          message: _status.message,
        ),
      );
      if (status == RealtimeSubscribeStatus.channelError ||
          status == RealtimeSubscribeStatus.timedOut) {
        debugPrint('Realtime: $status $error');
      }
    });
  }

  Future<void> _applyRealtime(String table, Map<String, dynamic> record) async {
    try {
      await applyRemote(table, record);
      final updated = record['updated_at'] as String?;
      final cursor = prefs.getString(_cursorKey(table));
      if (updated != null &&
          (cursor == null || updated.compareTo(cursor) > 0)) {
        await prefs.setString(_cursorKey(table), updated);
      }
      _emit(_status.copyWith(lastSyncAt: DateTime.now()));
    } catch (e) {
      debugPrint('Realtime: impossibile applicare $table: $e');
    }
  }

  // ================================================================ errori
  Future<int> _pendingCount() async {
    final count = db.outboxEntries.id.count();
    final row = await (db.selectOnly(
      db.outboxEntries,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  void _handleError(Object error) {
    final description = error.toString();
    final offline =
        error is SocketException ||
        error is TimeoutException ||
        description.contains('SocketException') ||
        description.contains('ClientException') ||
        description.contains('Failed host lookup');
    _emit(
      _status.copyWith(
        phase: offline ? SyncPhase.offline : SyncPhase.error,
        message: offline
            ? 'Offline: le modifiche verranno inviate appena possibile'
            : CloudService.describeError(error),
      ),
    );
    _retryTimer?.cancel();
    _retryAttempt = (_retryAttempt + 1).clamp(1, 6);
    final delay = Duration(seconds: 5 * (1 << (_retryAttempt - 1)));
    _retryTimer = Timer(delay, () => unawaited(push()));
  }
}
