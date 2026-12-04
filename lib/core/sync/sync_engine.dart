import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:drift/drift.dart' hide Query;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local/app_database.dart';
import '../domain/entities/entities.dart';
import '../domain/finance_data.dart';
import '../domain/portfolio.dart';
import '../l10n/l10n.dart';
import '../services/cloud_service.dart';
import '../utils/dates.dart';
import 'firestore_codec.dart';
import 'sync_visibility.dart';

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

  static const initial = SyncStatus(phase: SyncPhase.idle);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncStatus &&
          phase == other.phase &&
          pending == other.pending &&
          lastSyncAt == other.lastSyncAt &&
          message == other.message &&
          realtimeConnected == other.realtimeConnected;

  @override
  int get hashCode =>
      Object.hash(phase, pending, lastSyncAt, message, realtimeConnected);
}

typedef _Json = Map<String, dynamic>;

/// Query Firestore ascoltata in tempo reale.
class _Listener {
  _Listener({
    required this.key,
    required this.table,
    required this.build,
    required this.cursorBased,
    this.pathAccountId,
    this.mirror = false,
  });

  /// Identificativo stabile (usato anche per il cursore salvato).
  final String key;

  /// Tabella locale aggiornata dai documenti ricevuti.
  final String table;
  final Query<_Json> Function() build;

  /// Vero per le collezioni lette in modo incrementale (`updated_at` maggiore
  /// del cursore); falso per le query "complete", riconciliate con il locale.
  final bool cursorBased;

  /// Conto del percorso `accounts/{id}/transactions`.
  final String? pathAccountId;

  /// Vero per `shared_transactions`.
  final bool mirror;

  StreamSubscription<QuerySnapshot<_Json>>? sub;
  bool ready = false;
  bool synced = false;
  bool failed = false;

  /// Documenti attualmente nel risultato (solo query complete).
  Set<String> ids = const {};

  Future<void> cancel() async {
    await sub?.cancel();
    sub = null;
  }
}

/// Scrittura avviata verso Firestore e come annullarne gli effetti locali se
/// il server la rifiuta.
class _Write {
  const _Write(this.commit, {this.rollback});

  final Future<void> commit;
  final Future<void> Function()? rollback;
}

/// Motore di sincronizzazione offline-first con Cloud Firestore.
///
/// * **Locale prima di tutto** — la UI legge solo il database drift; ogni
///   scrittura locale finisce nell'outbox e il motore la pubblica su Firestore
///   (che la mette in coda anche offline, grazie alla persistenza nativa).
/// * **Tempo reale** — listener Firestore sulle collezioni della coppia.
///   Movimenti, profili ed entrate sono letti in modo incrementale con un
///   cursore su `updated_at` (timestamp del server), così un nuovo avvio
///   scarica solo le modifiche.
/// * **Privacy "Mio, Tuo, Nostro"** — i movimenti vivono sotto il proprio
///   conto (`accounts/{id}/transactions`) e il partner ascolta solo i conti
///   che vede per intero; le regole di sicurezza bloccano il resto. I
///   movimenti che devono restare visibili a entrambi (spese di coppia,
///   pareggi, giroconti, obiettivi) sono copiati in `shared_transactions`.
/// * **Saldo attuale** — il telefono del proprietario pubblica il saldo dei
///   propri conti (`balance_cache_cents`, titoli inclusi al prezzo di
///   mercato), mostrato al partner per i conti "Solo saldo".
/// * **Conto Titoli** — le posizioni vivono sotto il proprio conto
///   (`accounts/{id}/holdings`) con la stessa privacy dei movimenti.
/// * **Conflitti** — last-write-wins; una riga con modifiche locali non
///   ancora inviate non viene sovrascritta finché il push non va a buon fine.
/// * **Riconciliazione** — le copie locali di dati diventati invisibili (es.
///   conto reso "Privato") vengono eliminate dal telefono del partner.
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.firestore,
    required this.coupleId,
    required this.partnerId,
    required this.prefs,
    this.photos,
    this.reconcileDelay = const Duration(milliseconds: 1200),
    this.offlineGrace = const Duration(seconds: 10),
    this.debounce = const Duration(milliseconds: 700),
  });

  final AppDatabase db;
  final FirebaseFirestore firestore;
  final String coupleId;

  /// Partner che usa questo telefono.
  final String partnerId;
  final SharedPreferences prefs;
  final ReceiptPhotoStore? photos;
  final Duration reconcileDelay;
  final Duration offlineGrace;

  /// Attesa prima di inviare le scritture locali (raggruppa le modifiche).
  final Duration debounce;

  /// Ordine di invio: i conti precedono i movimenti (le regole li leggono).
  static const pushOrder = [
    'couples',
    'partners',
    'accounts',
    'holdings',
    'incomes',
    'income_confirmations',
    'goals',
    'category_budgets',
    'recurring_rules',
    'scheduled_expenses',
    'transactions',
    'receipts',
    'wishlist_items',
  ];

  /// Tabelle lette con query complete e quindi riconciliate.
  static const _reconciledTables = {
    'accounts',
    'holdings',
    'goals',
    'category_budgets',
    'recurring_rules',
    'scheduled_expenses',
    'receipts',
    'wishlist_items',
  };

  final _statusController = StreamController<SyncStatus>.broadcast();
  late SyncStatus _status = SyncStatus(
    phase: SyncPhase.syncing,
    message: L10n.current.syncConnecting,
  );

  final _listeners = <String, _Listener>{};
  StreamSubscription<DocumentSnapshot<_Json>>? _coupleSub;
  bool _coupleReady = false;

  /// "tabella/id" → id massimo dell'outbox già inviato e in attesa di conferma.
  final _inFlight = <String, int>{};
  final _commits = <Future<void>>{};

  /// Conti di cui questo telefono legge tutti i movimenti.
  Set<String> _fullAccess = {};
  String? _otherPartnerId;

  Future<void> _queue = Future<void>.value();
  Future<void> _uploads = Future<void>.value();
  Timer? _debounce;
  Timer? _reconcileTimer;
  Timer? _balanceTimer;
  Timer? _offlineTimer;
  Timer? _retryTimer;
  Timer? _listenRetryTimer;
  int _retryAttempt = 0;
  int _listenAttempt = 0;
  bool _connected = false;
  bool _offlineVisible = false;
  bool _initialSyncDone = false;
  bool _needsPush = false;
  bool _started = false;
  bool _disposed = false;
  String? _listenError;
  String? _writeError;
  int _pending = 0;
  DateTime? _lastSyncAt;

  Stream<SyncStatus> get statusStream => _statusController.stream;
  SyncStatus get status => _status;

  DocumentReference<_Json> get _coupleRef =>
      firestore.doc(FirestorePaths.couple(coupleId));

  CollectionReference<_Json> _col(String table) => _coupleRef.collection(table);

  DocumentReference<_Json> _txDoc(String accountId, String txId) => firestore
      .doc(FirestorePaths.accountTransaction(coupleId, accountId, txId));

  DocumentReference<_Json> _holdingDoc(String accountId, String holdingId) =>
      firestore.doc(
        FirestorePaths.accountHolding(coupleId, accountId, holdingId),
      );

  DocumentReference<_Json> _sharedDoc(String txId) =>
      firestore.doc(FirestorePaths.sharedTransaction(coupleId, txId));

  String _cursorKey(String listenerKey) =>
      'sync.$coupleId.$partnerId.cursor.$listenerKey';

  String get _uploadsKey => 'sync.$coupleId.$partnerId.pending_uploads';

  String get _rejectedKey => 'sync.$coupleId.$partnerId.rejected';

  /// Tabelle introdotte da v1.2.0+: se il server le rifiuta perché le regole
  /// Firestore non sono ancora state aggiornate, le righe vengono ripubblicate
  /// al successivo avvio o "Sincronizza ora".
  static const _retryWhenRulesChange = {
    'holdings',
    'income_confirmations',
    'category_budgets',
  };

  /// Ultima pubblicazione del saldo dei conti con titoli (vedi
  /// [_refreshBalances]).
  final _balancePublishedAt = <String, DateTime>{};

  // ============================================================ ciclo di vita
  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    _emitStatus();
    _offlineTimer = Timer(offlineGrace, () {
      _offlineVisible = true;
      _emitStatus();
    });
    await _run(() async {
      _otherPartnerId = await _loadOtherPartner();
      await _requeueRejected();
      _pending = await _pendingCount();
    });
    _listenCouple();
    _startStaticListeners();
    await _run(_refreshAccountListeners);
    await push();
    unawaited(_retryPendingUploads());
    _scheduleBalanceRefresh();
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final timer in [
      _debounce,
      _reconcileTimer,
      _balanceTimer,
      _offlineTimer,
      _retryTimer,
      _listenRetryTimer,
    ]) {
      timer?.cancel();
    }
    await _coupleSub?.cancel();
    _coupleSub = null;
    for (final l in _listeners.values) {
      await l.cancel();
    }
    _listeners.clear();
    await _statusController.close();
  }

  /// Da chiamare dopo ogni scrittura locale (con debounce).
  void schedulePush() {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(debounce, () => unawaited(push()));
    _scheduleBalanceRefresh();
  }

  /// Sincronizzazione manuale ("Sincronizza ora"): invia le modifiche in coda
  /// e, con [full] o dopo un errore, riapre tutti i listener.
  Future<void> syncNow({bool full = false}) async {
    if (_disposed) return;
    _writeError = null;
    if (full ||
        _listenError != null ||
        _listeners.values.any((l) => l.failed)) {
      await _restartListeners(resetCursors: full);
    }
    await _run(_requeueRejected);
    await push();
    unawaited(_retryPendingUploads());
    _scheduleBalanceRefresh();
    _emitStatus();
  }

  /// Attende che le modifiche locali siano confermate dal server e che gli
  /// snapshot ricevuti siano stati applicati (test e diagnostica).
  @visibleForTesting
  Future<void> flush() async {
    await push();
    while (_commits.isNotEmpty) {
      await Future.wait(_commits.toList());
    }
    await _uploads;
    await _queue;
  }

  /// Esegue i task che toccano il database uno alla volta, nell'ordine.
  Future<void> _run(Future<void> Function() task) {
    final next = _queue.then((_) async {
      if (_disposed) return;
      try {
        await task();
      } catch (e, st) {
        debugPrint('Sync: errore interno $e\n$st');
      }
    });
    _queue = next;
    return next;
  }

  // ================================================================== stato
  void _emitStatus() {
    if (_disposed) return;
    final SyncPhase phase;
    String? message;
    if (_listenError != null) {
      phase = SyncPhase.error;
      message = _listenError;
    } else if (!_connected) {
      if (_offlineVisible) {
        phase = SyncPhase.offline;
        message = _pending > 0
            ? L10n.current.syncOfflinePending
            : L10n.current.syncOfflineIdle;
      } else {
        phase = SyncPhase.syncing;
        message = L10n.current.syncConnecting;
      }
    } else if (!_initialSyncDone) {
      phase = SyncPhase.syncing;
      message = L10n.current.syncInProgress;
    } else if (_inFlight.isNotEmpty) {
      phase = SyncPhase.syncing;
      message = L10n.current.syncSending;
    } else if (_writeError != null) {
      phase = SyncPhase.error;
      message = _writeError;
    } else {
      phase = SyncPhase.idle;
    }
    final next = SyncStatus(
      phase: phase,
      pending: _pending,
      lastSyncAt: _lastSyncAt,
      message: message,
      realtimeConnected: _connected,
    );
    if (next == _status) return;
    _status = next;
    _statusController.add(_status);
  }

  void _setConnected(bool connected) {
    if (connected == _connected) return;
    _connected = connected;
    _offlineTimer?.cancel();
    if (connected) {
      _offlineVisible = false;
    } else {
      // Breve tolleranza per non far lampeggiare il banner a ogni micro-disconnessione.
      _offlineTimer = Timer(const Duration(seconds: 4), () {
        _offlineVisible = true;
        _emitStatus();
      });
    }
    _emitStatus();
  }

  void _markSynced() {
    _lastSyncAt = DateTime.now();
    if (!_initialSyncDone &&
        _coupleReady &&
        _listeners.values.every((l) => l.ready || l.failed)) {
      _initialSyncDone = true;
    }
    if (_coupleSub != null && _listeners.values.every((l) => !l.failed)) {
      _listenAttempt = 0;
    }
    _emitStatus();
  }

  // ============================================================== listener
  void _listenCouple() {
    _coupleSub = _coupleRef
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snap) => unawaited(_run(() => _onCoupleSnapshot(snap))),
          onError: (Object e) => _onListenError('couple', e),
        );
  }

  Future<void> _onCoupleSnapshot(DocumentSnapshot<_Json> snap) async {
    _setConnected(!snap.metadata.isFromCache);
    if (snap.metadata.isFromCache || snap.metadata.hasPendingWrites) return;
    final data = snap.data();
    if (data == null) return;
    _coupleReady = true;
    await applyRemote('couples', FirestoreCodec.decode(data));
    _markSynced();
  }

  void _startStaticListeners() {
    _cursorListener(
      FirestorePaths.partners,
      'partners',
      _col(FirestorePaths.partners),
    );
    _cursorListener('incomes', 'incomes', _col('incomes'));
    _cursorListener(
      FirestorePaths.incomeConfirmations,
      'income_confirmations',
      _col(FirestorePaths.incomeConfirmations),
    );
    _cursorListener(
      FirestorePaths.sharedTransactions,
      'transactions',
      _col(FirestorePaths.sharedTransactions),
      mirror: true,
    );

    // Conti: i propri (anche privati) e quelli del partner non privati.
    final accounts = _col(FirestorePaths.accounts);
    _fullListener(
      'accounts:mine',
      'accounts',
      () => accounts.where('owner_id', isEqualTo: partnerId),
    );
    _fullListener(
      'accounts:transparent',
      'accounts',
      () => accounts.where('visibility', isEqualTo: 'transparent'),
    );
    _fullListener(
      'accounts:balance_only',
      'accounts',
      () => accounts.where('visibility', isEqualTo: 'balance_only'),
    );

    // Obiettivi: propri, di coppia e quelli non privati del partner.
    final goals = _col('goals');
    _fullListener(
      'goals:mine',
      'goals',
      () => goals.where('owner_id', isEqualTo: partnerId),
    );
    _fullListener(
      'goals:couple',
      'goals',
      () => goals.where('owner_id', isNull: true),
    );
    _fullListener(
      'goals:public',
      'goals',
      () => goals.where('is_private', isEqualTo: false),
    );

    // Soglie per macroarea: proprie, di coppia e quelle non private del partner.
    final budgets = _col(FirestorePaths.categoryBudgets);
    _fullListener(
      'category_budgets:mine',
      'category_budgets',
      () => budgets.where('owner_id', isEqualTo: partnerId),
    );
    _fullListener(
      'category_budgets:couple',
      'category_budgets',
      () => budgets.where('owner_id', isNull: true),
    );
    _fullListener(
      'category_budgets:public',
      'category_budgets',
      () => budgets.where('is_private', isEqualTo: false),
    );

    // Ricorrenze e spese programmate: proprie, di coppia, condivise e (vedi
    // _refreshAccountListeners) quelle dei conti visibili per intero.
    for (final table in const ['recurring_rules', 'scheduled_expenses']) {
      final col = _col(table);
      _fullListener(
        '$table:mine',
        table,
        () => col.where('owner_id', isEqualTo: partnerId),
      );
      _fullListener(
        '$table:couple',
        table,
        () => col.where('owner_id', isNull: true),
      );
      _fullListener(
        '$table:shared',
        table,
        () => col.where('is_shared', isEqualTo: true),
      );
    }

    final receipts = _col('receipts');
    _fullListener(
      'receipts:mine',
      'receipts',
      () => receipts.where('owner_id', isEqualTo: partnerId),
    );
    _fullListener(
      'receipts:shared',
      'receipts',
      () => receipts.where(FirestoreCodec.partnerVisible, isEqualTo: true),
    );

    // Wishlist: le idee regalo per me restano nascoste.
    final wishlist = _col('wishlist_items');
    _fullListener(
      'wishlist_items:open',
      'wishlist_items',
      () => wishlist.where('for_partner_id', isNull: true),
    );
    _fullListener(
      'wishlist_items:mine',
      'wishlist_items',
      () => wishlist.where('added_by', isEqualTo: partnerId),
    );
    _syncPartnerListeners();
  }

  /// Elementi pensati per l'altro partner (visibili a me).
  void _syncPartnerListeners() {
    final other = _otherPartnerId;
    const prefix = 'wishlist_items:for:';
    for (final key in _listeners.keys.toList()) {
      if (key.startsWith(prefix) && key != '$prefix$other') _stopListener(key);
    }
    if (other == null || _listeners.containsKey('$prefix$other')) return;
    _fullListener(
      '$prefix$other',
      'wishlist_items',
      () => _col('wishlist_items').where('for_partner_id', isEqualTo: other),
    );
  }

  String _txKey(String accountId) => 'tx:$accountId';

  /// Avvia/ferma i listener legati ai conti visibili per intero (movimenti,
  /// ricorrenze e spese programmate del conto). Un conto diventato "Solo
  /// saldo" o "Privato" perde i suoi movimenti locali, tranne quelli
  /// condivisi.
  Future<void> _refreshAccountListeners() async {
    if (_disposed) return;
    final accounts = await (db.select(db.accounts)
          ..where((a) => a.coupleId.equals(coupleId) & a.deletedAt.isNull()))
        .get();
    final full = {
      for (final a in accounts)
        if (SyncVisibility.hasFullAccess(a, partnerId)) a.id,
    };
    final lost = _fullAccess.difference(full);
    final gained = full.difference(_fullAccess);
    _fullAccess = full;

    for (final id in lost) {
      _stopListener(_txKey(id));
      _stopListener('recurring_rules:acc:$id');
      _stopListener('scheduled_expenses:acc:$id');
      _stopListener('holdings:acc:$id');
      // Se l'accesso tornerà, i movimenti verranno riscaricati da zero.
      await prefs.remove(_cursorKey(_txKey(id)));
      await _dropTransactionsOf(id);
      await _dropHoldingsOf(id);
    }
    for (final id in gained) {
      _cursorListener(
        _txKey(id),
        'transactions',
        _col(FirestorePaths.accounts)
            .doc(id)
            .collection(FirestorePaths.transactions),
        pathAccountId: id,
      );
      for (final table in const ['recurring_rules', 'scheduled_expenses']) {
        _fullListener(
          '$table:acc:$id',
          table,
          () => _col(table).where('account_id', isEqualTo: id),
        );
      }
      _fullListener(
        'holdings:acc:$id',
        'holdings',
        () =>
            _col(FirestorePaths.accounts)
                .doc(id)
                .collection(FirestorePaths.holdings),
      );
    }
    if (lost.isNotEmpty) _scheduleReconcile();
  }

  void _cursorListener(
    String key,
    String table,
    Query<_Json> base, {
    String? pathAccountId,
    bool mirror = false,
  }) {
    _listen(
      _Listener(
        key: key,
        table: table,
        cursorBased: true,
        pathAccountId: pathAccountId,
        mirror: mirror,
        build: () {
          final cursor = FirestoreCodec.decodeCursor(
            prefs.getString(_cursorKey(key)),
          );
          return cursor == null
              ? base
              : base.where(
                  FirestoreCodec.updatedAt,
                  isGreaterThanOrEqualTo: cursor,
                );
        },
      ),
    );
  }

  void _fullListener(String key, String table, Query<_Json> Function() build) {
    _listen(
      _Listener(key: key, table: table, cursorBased: false, build: build),
    );
  }

  void _listen(_Listener listener) {
    if (_disposed) return;
    final previous = _listeners[listener.key];
    if (previous != null) unawaited(previous.cancel());
    _listeners[listener.key] = listener;
    _subscribe(listener);
  }

  void _subscribe(_Listener l) {
    l
      ..ready = false
      ..synced = false
      ..failed = false;
    l.sub = l
        .build()
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snap) => unawaited(_run(() => _onSnapshot(l, snap))),
          onError: (Object e) => _onListenError(l.key, e),
        );
  }

  void _stopListener(String key) {
    final l = _listeners.remove(key);
    if (l != null) unawaited(l.cancel());
  }

  Future<void> _onSnapshot(_Listener l, QuerySnapshot<_Json> snap) async {
    // Listener fermato o sostituito nel frattempo.
    if (!identical(_listeners[l.key], l)) return;
    // Gli snapshot dalla cache contengono solo dati già presenti in locale o
    // scritture di questo telefono: si applicano solo quelli del server.
    if (snap.metadata.isFromCache) return;

    final first = !l.synced;
    l
      ..synced = true
      ..ready = true
      ..failed = false;
    if (!l.cursorBased) l.ids = {for (final d in snap.docs) d.id};

    // Al primo snapshot dal server si rielaborano tutti i documenti: alcuni
    // potrebbero essere arrivati in cache senza essere stati applicati.
    final List<DocumentSnapshot<_Json>> docs = first
        ? snap.docs
        : [
            for (final change in snap.docChanges)
              if (change.type != DocumentChangeType.removed) change.doc,
          ];

    var cursor = l.cursorBased
        ? FirestoreCodec.decodeCursor(prefs.getString(_cursorKey(l.key)))
        : null;
    var changed = false;
    var skippedAny = false;
    for (final doc in docs) {
      if (doc.metadata.hasPendingWrites) continue;
      final data = doc.data();
      if (data == null) continue;
      final bool applied;
      if (l.table == 'transactions') {
        applied = await _applyTransactionDoc(
          data,
          pathAccountId: l.pathAccountId,
          mirror: l.mirror,
        );
      } else {
        applied = await applyRemote(l.table, FirestoreCodec.decode(data));
      }
      if (!applied) {
        skippedAny = true;
        continue;
      }
      changed = true;
      final stamp = data[FirestoreCodec.updatedAt];
      if (l.cursorBased &&
          !skippedAny &&
          stamp is Timestamp &&
          (cursor == null || stamp.compareTo(cursor) > 0)) {
        cursor = stamp;
      }
    }
    if (l.cursorBased && cursor != null && !skippedAny) {
      await prefs.setString(
        _cursorKey(l.key),
        FirestoreCodec.encodeCursor(cursor),
      );
    }
    if (changed) await _afterRemoteChange(l.table);
    if (!l.cursorBased) _scheduleReconcile();
    _markSynced();
  }

  Future<void> _afterRemoteChange(String table) async {
    switch (table) {
      case 'accounts':
        await _refreshAccountListeners();
        _scheduleBalanceRefresh();
      case 'transactions':
        _scheduleBalanceRefresh();
      case 'partners':
        _otherPartnerId = await _loadOtherPartner();
        _syncPartnerListeners();
    }
  }

  void _onListenError(String key, Object error) {
    unawaited(
      _run(() async {
        final denied =
            error is FirebaseException && error.code == 'permission-denied';
        final rulesMessage = L10n.current.syncRulesDenied;
        if (key == 'couple') {
          await _coupleSub?.cancel();
          _coupleSub = null;
          _listenError = denied
              ? rulesMessage
              : CloudService.describeError(error);
        } else {
          final l = _listeners[key];
          if (l == null) return;
          l
            ..failed = true
            ..ready = false;
          await l.cancel();
          // Un conto appena creato (non ancora sul server) o appena reso
          // privato dal partner: si riprova senza allarmare l'utente.
          final perAccount = key.startsWith('tx:') || key.contains(':acc:');
          if (!(perAccount && denied)) {
            debugPrint('Sync: ascolto di $key interrotto: $error');
            _listenError ??= denied
                ? rulesMessage
                : CloudService.describeError(error);
          }
        }
        _emitStatus();
        _scheduleListenerRetry();
      }),
    );
  }

  void _scheduleListenerRetry() {
    if (_disposed || (_listenRetryTimer?.isActive ?? false)) return;
    _listenAttempt = (_listenAttempt + 1).clamp(1, 5);
    _listenRetryTimer = Timer(
      Duration(seconds: 5 * (1 << (_listenAttempt - 1))),
      () => unawaited(_run(_resubscribeFailed)),
    );
  }

  Future<void> _resubscribeFailed() async {
    _listenError = null;
    if (_coupleSub == null) _listenCouple();
    for (final l in _listeners.values.where((l) => l.failed).toList()) {
      _subscribe(l);
    }
    _emitStatus();
  }

  Future<void> _restartListeners({bool resetCursors = false}) => _run(() async {
    await _coupleSub?.cancel();
    _coupleSub = null;
    _coupleReady = false;
    for (final l in _listeners.values) {
      await l.cancel();
    }
    _listeners.clear();
    _fullAccess = {};
    _listenError = null;
    _listenAttempt = 0;
    _listenRetryTimer?.cancel();
    _initialSyncDone = false;
    if (resetCursors) {
      final prefix = 'sync.$coupleId.$partnerId.cursor.';
      for (final key in prefs.getKeys().toList()) {
        if (key.startsWith(prefix)) await prefs.remove(key);
      }
    }
    _listenCouple();
    _startStaticListeners();
    await _refreshAccountListeners();
  });

  // ================================================================== pull
  /// Applica un documento remoto al database locale (se non ci sono modifiche
  /// locali in attesa per la stessa riga e se il documento non è più vecchio).
  /// Restituisce `false` se la riga è stata saltata per modifica locale pendente.
  Future<bool> applyRemote(
    String table,
    Map<String, dynamic> json, {
    bool force = false,
  }) async {
    final id = json['id'];
    if (id is! String) return true;
    if (!force && await _hasPending(table, id)) return false;

    final remoteUpdated = Dates.parseTimestamp(json['updated_at']);
    if (!force && remoteUpdated != null) {
      final localUpdated = await _localUpdatedAt(table, id);
      if (localUpdated != null && remoteUpdated.isBefore(localUpdated)) {
        return true;
      }
    }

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
      case 'category_budgets':
        await db
            .into(db.categoryBudgets)
            .insertOnConflictUpdate(
              CategoryBudget.fromJson(json).toInsertable(),
            );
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
        final local = await _getReceipt(id);
        // Conserva il percorso della foto se questo telefono la possiede.
        await db
            .into(db.receipts)
            .insertOnConflictUpdate(
              remote.copyWith(localPath: local?.localPath).toInsertable(),
            );
        // Salva lo stato pubblicato di `partner_visible` così anche dopo una
        // reinstallazione un cambio di privacy del conto revoca lo scontrino.
        await _writeRef(
          'receipts',
          id,
          partnerVisible: Json.toBool(json[FirestoreCodec.partnerVisible]),
        );
      case 'wishlist_items':
        await db
            .into(db.wishlistItems)
            .insertOnConflictUpdate(WishlistItem.fromJson(json).toInsertable());
      case 'holdings':
        await db
            .into(db.holdings)
            .insertOnConflictUpdate(Holding.fromJson(json).toInsertable());
      case 'income_confirmations':
        await db
            .into(db.incomeConfirmations)
            .insertOnConflictUpdate(
              IncomeConfirmation.fromJson(json).toInsertable(),
            );
    }
    return true;
  }

  /// Movimento ricevuto dal percorso di un conto ([pathAccountId]) o dalla
  /// copia condivisa ([mirror]), comprese lapidi e revoche.
  Future<bool> _applyTransactionDoc(
    Map<String, dynamic> data, {
    required String? pathAccountId,
    required bool mirror,
    bool force = false,
  }) async {
    final id = data['id'];
    if (id is! String) return true;
    final local = await _getTx(id);
    final pending = !force && await _hasPending('transactions', id);

    if (mirror) {
      if (data[FirestoreCodec.revoked] == true) {
        await _writeRef('transactions', id, partnerVisible: false);
        // Resta solo se questo telefono vede il conto di origine per intero.
        if (local != null &&
            !pending &&
            !_fullAccess.contains(local.accountId)) {
          await _deleteLocal('transactions', [id]);
        }
        return !pending;
      }
      await _writeRef('transactions', id, partnerVisible: true);
    } else {
      if (data[FirestoreCodec.tombstone] == true) {
        final ref = await _getRef('transactions', id);
        if (ref != null && ref.accountId == pathAccountId) {
          await _writeRef('transactions', id, accountId: null);
        }
        if (local != null && !pending && local.accountId == pathAccountId) {
          await _deleteLocal('transactions', [id]);
        }
        return !pending;
      }
      await _writeRef('transactions', id, accountId: pathAccountId);
    }

    if (pending) return false;
    final remote = FinTransaction.fromJson(FirestoreCodec.decode(data));
    if (!force && local != null && remote.updatedAt.isBefore(local.updatedAt)) {
      return true;
    }
    if (!force &&
        local != null &&
        local.accountId != remote.accountId &&
        !await _mayRewrite(data[FirestoreCodec.updatedBy], local)) {
      debugPrint('Sync: ignorata modifica non autorizzata del movimento $id');
      return true;
    }
    await db
        .into(db.transactions)
        .insertOnConflictUpdate(remote.toInsertable());
    return true;
  }

  /// Integrità: un documento con lo stesso id ma in un altro percorso può
  /// sostituire la copia locale solo se chi l'ha scritto poteva modificarla
  /// (stessa regola di firestore.rules sul documento originale).
  Future<bool> _mayRewrite(Object? writer, FinTransaction local) async {
    if (writer is! String) return false;
    if (writer == local.partnerId) return true;
    final account = await _getAccount(local.accountId);
    if (account == null) return false;
    return account.isJoint || account.ownerId == writer;
  }

  // ========================================================== riconciliazione
  void _scheduleReconcile() {
    if (_disposed) return;
    _reconcileTimer?.cancel();
    _reconcileTimer = Timer(reconcileDelay, () => unawaited(_run(_reconcile)));
  }

  /// Elimina le copie locali di documenti non più visibili, solo quando tutte
  /// le query della tabella hanno risposto dal server (mai su un errore).
  Future<void> _reconcile() async {
    for (final table in _reconciledTables) {
      final listeners = _listeners.values
          .where((l) => l.table == table && !l.cursorBased)
          .toList();
      if (listeners.isEmpty || listeners.any((l) => !l.ready || l.failed)) {
        continue;
      }
      final visible = {for (final l in listeners) ...l.ids};
      final pending = await _pendingIds(table);
      final stale = [
        for (final id in await _localIds(table))
          if (!visible.contains(id) && !pending.contains(id)) id,
      ];
      if (stale.isEmpty) continue;
      await _deleteLocal(table, stale);
      if (table == 'accounts') await _refreshAccountListeners();
    }
  }

  /// Accesso ai movimenti di un conto perso: restano solo quelli condivisi.
  Future<void> _dropTransactionsOf(String accountId) async {
    final rows = await (db.select(
      db.transactions,
    )..where((t) => t.accountId.equals(accountId))).get();
    if (rows.isEmpty) return;
    final pending = await _pendingIds('transactions');
    final shared = <String>{};
    for (final chunk in rows.map((t) => t.id).slices(500)) {
      final refs =
          await (db.select(db.remoteRefs)..where(
                (r) =>
                    r.entityTable.equals('transactions') &
                    r.rowId.isIn(chunk) &
                    r.partnerVisible.equals(true),
              ))
              .get();
      shared.addAll(refs.map((r) => r.rowId));
    }
    await _deleteLocal('transactions', [
      for (final t in rows)
        if (!pending.contains(t.id) && !shared.contains(t.id)) t.id,
    ]);
  }

  /// Accesso a un conto perso: le sue posizioni spariscono dal telefono.
  Future<void> _dropHoldingsOf(String accountId) async {
    final rows = await (db.select(
      db.holdings,
    )..where((h) => h.accountId.equals(accountId))).get();
    if (rows.isEmpty) return;
    final pending = await _pendingIds('holdings');
    await _deleteLocal('holdings', [
      for (final h in rows)
        if (!pending.contains(h.id)) h.id,
    ]);
  }

  TableInfo<Table, dynamic> _tableInfo(String table) =>
      db.allTables.firstWhere((t) => t.actualTableName == table);

  Future<List<String>> _localIds(String table) async {
    final info = _tableInfo(table);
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
    if (ids.isEmpty) return;
    final info = _tableInfo(table);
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

  // ================================================================== push
  Future<void> push() => _run(_push);

  Future<void> _push() async {
    _needsPush = false;
    final entries = await (db.select(
      db.outboxEntries,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    _pending = entries.length;
    final latest = <String, OutboxEntry>{};
    for (final e in entries) {
      latest['${e.entityTable}/${e.rowId}'] = e;
    }
    final rows = latest.values.toList()
      ..sort((a, b) {
        final order = _orderOf(a.entityTable)
            .compareTo(_orderOf(b.entityTable));
        return order != 0 ? order : a.id.compareTo(b.id);
      });

    var accountsInFlight = _inFlight.keys.any((k) => k.startsWith('accounts/'));
    for (final e in rows) {
      final key = '${e.entityTable}/${e.rowId}';
      // Non avviare una seconda scrittura concorrente sulla stessa riga:
      // quando quella in volo termina rilancerà il push per la versione nuova.
      if (_inFlight.containsKey(key)) continue;
      // Le regole di sicurezza leggono il documento del conto per autorizzare
      // movimenti e posizioni: finché ci sono conti in volo si attende la
      // loro conferma per evitare falsi `permission-denied`.
      if (accountsInFlight &&
          (e.entityTable == 'transactions' || e.entityTable == 'holdings')) {
        continue;
      }
      _Write? write;
      try {
        write = await _issueWrite(e.entityTable, e.rowId);
      } on ArgumentError catch (error) {
        // Dati non serializzabili: non potranno mai essere inviati.
        debugPrint('Sync: $key scartata: $error');
        await _completeOutbox(e.entityTable, e.rowId, e.id);
        continue;
      }
      if (write == null) {
        await _completeOutbox(e.entityTable, e.rowId, e.id);
        continue;
      }
      _inFlight[key] = e.id;
      if (e.entityTable == 'accounts') accountsInFlight = true;
      _track(write, e.entityTable, e.rowId, e.id);
    }
    _emitStatus();
    if (_needsPush && !_inFlight.keys.any((k) => k.startsWith('accounts/'))) {
      unawaited(push());
    }
  }

  int _orderOf(String table) {
    final index = pushOrder.indexOf(table);
    return index < 0 ? pushOrder.length : index;
  }

  /// Segue la conferma del server senza bloccare l'invio: offline Firestore
  /// tiene la scrittura in coda e la conferma arriva al ritorno della rete.
  void _track(_Write write, String table, String rowId, int outboxId) {
    final key = '$table/$rowId';
    late final Future<void> tracked;
    tracked = write.commit
        .then<void>(
          (_) async {
            _retryAttempt = 0;
            await _run(() async {
              await _completeOutbox(table, rowId, outboxId);
              if (table == 'accounts') await _refreshAccountListeners();
            });
            _lastSyncAt = DateTime.now();
          },
          onError: (Object error) async {
            if (_isPermanent(error)) {
              debugPrint('Sync: $key rifiutata dal server: $error');
              _writeError = L10n.current.syncRejected;
              await _rememberRejected(table, rowId, error);
              await _run(() async {
                await write.rollback?.call();
                await _completeOutbox(table, rowId, outboxId);
                await _restoreRemote(table, rowId);
              });
            } else {
              _scheduleRetry(error);
            }
          },
        )
        .whenComplete(() {
          final wasLatest = _inFlight[key] == outboxId;
          if (wasLatest) _inFlight.remove(key);
          _commits.remove(tracked);
          _emitStatus();
          // Se ci sono altre modifiche in coda (es. edit rapido sulla stessa
          // riga o movimenti/posizioni in attesa del conto), riprende il push.
          if (!_disposed && _pending > 0 && _inFlight.isEmpty) {
            unawaited(push());
          }
        });
    _commits.add(tracked);
  }

  static bool _isPermanent(Object error) {
    if (error is! FirebaseException) return true;
    return const {
      'permission-denied',
      'invalid-argument',
      'failed-precondition',
      'not-found',
      'already-exists',
      'out-of-range',
      'unimplemented',
      'data-loss',
    }.contains(error.code);
  }

  void _scheduleRetry(Object error) {
    if (_disposed) return;
    debugPrint('Sync: invio rimandato ($error)');
    _retryTimer?.cancel();
    _retryAttempt = (_retryAttempt + 1).clamp(1, 6);
    _retryTimer = Timer(
      Duration(seconds: 5 * (1 << (_retryAttempt - 1))),
      () => unawaited(push()),
    );
  }

  Future<void> _rememberRejected(
    String table,
    String rowId,
    Object error,
  ) async {
    if (!_retryWhenRulesChange.contains(table)) return;
    if (error is! FirebaseException || error.code != 'permission-denied') {
      return;
    }
    final entries = {...?prefs.getStringList(_rejectedKey), '$table/$rowId'};
    await prefs.setStringList(_rejectedKey, entries.toList());
  }

  /// Rimette in coda le righe rifiutate (regole Firestore non aggiornate).
  Future<void> _requeueRejected() async {
    final entries = prefs.getStringList(_rejectedKey);
    if (entries == null || entries.isEmpty) return;
    await prefs.remove(_rejectedKey);
    final idsByTable = <String, Set<String>>{};
    for (final entry in entries) {
      final slash = entry.indexOf('/');
      if (slash <= 0) continue;
      final table = entry.substring(0, slash);
      final id = entry.substring(slash + 1);
      if (!_retryWhenRulesChange.contains(table)) continue;
      final localIds = idsByTable[table] ??= (await _localIds(table)).toSet();
      if (localIds.contains(id)) await _enqueue(table, id);
    }
  }

  Future<void> _completeOutbox(String table, String rowId, int maxId) async {
    await (db.delete(db.outboxEntries)..where(
          (t) =>
              t.entityTable.equals(table) &
              t.rowId.equals(rowId) &
              t.id.isSmallerOrEqualValue(maxId),
        ))
        .go();
    _pending = await _pendingCount();
  }

  Future<void> _enqueue(String table, String id) async {
    await db
        .into(db.outboxEntries)
        .insert(
          OutboxEntriesCompanion.insert(
            entityTable: table,
            rowId: id,
            enqueuedAt: DateTime.now(),
          ),
        );
    _needsPush = true;
  }

  Future<_Write?> _issueWrite(String table, String id) async {
    final merge = SetOptions(merge: true);
    switch (table) {
      case 'couples':
        final c = await (db.select(
          db.couples,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (c == null || c.id != coupleId) return null;
        return _Write(_coupleRef.set(FirestoreCodec.encode(c), merge));
      case 'partners':
        final p = await (db.select(
          db.partners,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (p == null) return null;
        return _Write(
          _col(FirestorePaths.partners)
              .doc(id)
              .set(FirestoreCodec.encode(p), merge),
        );
      case 'accounts':
        final a = await _getAccount(id);
        if (a == null) return null;
        await _requeueDependents(accountId: id);
        return _Write(
          _col(FirestorePaths.accounts).doc(id).set({
            ...FirestoreCodec.encode(a),
            // Saldo attuale: è ciò che il partner vede sui conti "Solo saldo".
            'balance_cache_cents': a.balanceCacheCents,
          }, merge),
        );
      case 'incomes':
        final i = await (db.select(
          db.incomes,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (i == null) return null;
        return _Write(
          _col('incomes').doc(id).set(FirestoreCodec.encode(i), merge),
        );
      case 'goals':
        final g = await _getGoal(id);
        if (g == null) return null;
        await _requeueDependents(goalId: id);
        return _Write(
          _col('goals').doc(id).set(FirestoreCodec.encode(g), merge),
        );
      case 'category_budgets':
        final b = await (db.select(
          db.categoryBudgets,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (b == null) return null;
        return _Write(_col(table).doc(id).set(FirestoreCodec.encode(b), merge));
      case 'recurring_rules':
        final r = await (db.select(
          db.recurringRules,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (r == null) return null;
        return _Write(_col(table).doc(id).set(FirestoreCodec.encode(r), merge));
      case 'scheduled_expenses':
        final s = await (db.select(
          db.scheduledExpenses,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (s == null) return null;
        return _Write(_col(table).doc(id).set(FirestoreCodec.encode(s), merge));
      case 'wishlist_items':
        final w = await (db.select(
          db.wishlistItems,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (w == null) return null;
        return _Write(_col(table).doc(id).set(FirestoreCodec.encode(w), merge));
      case 'holdings':
        final h = await _getHolding(id);
        if (h == null) return null;
        return _Write(
          _holdingDoc(h.accountId, id).set(FirestoreCodec.encode(h), merge),
        );
      case 'income_confirmations':
        final c = await (db.select(
          db.incomeConfirmations,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (c == null) return null;
        return _Write(_col(table).doc(id).set(FirestoreCodec.encode(c), merge));
      case 'transactions':
        return _issueTransactionWrite(id);
      case 'receipts':
        return _issueReceiptWrite(id);
    }
    return null;
  }

  /// Un movimento vive sotto il proprio conto; se cambia conto il vecchio
  /// percorso riceve una lapide, se smette di essere condiviso la copia in
  /// `shared_transactions` viene revocata. Tutto in un'unica scrittura.
  Future<_Write?> _issueTransactionWrite(String id) async {
    final t = await _getTx(id);
    if (t == null) return null;
    final before = await _getRef('transactions', id);
    final shared = await _isCoupleVisible(t);
    final live = FirestoreCodec.transaction(t, updatedByPartner: partnerId);

    final batch = firestore.batch();
    final previous = before?.accountId;
    if (previous != null && previous != t.accountId) {
      batch.set(
        _txDoc(previous, id),
        FirestoreCodec.transactionTombstone(
          txId: id,
          coupleId: coupleId,
          accountId: previous,
          updatedByPartner: partnerId,
        ),
      );
    }
    batch.set(_txDoc(t.accountId, id), live);
    if (shared) {
      batch.set(_sharedDoc(id), live);
    } else if (before?.partnerVisible ?? false) {
      batch.set(
        _sharedDoc(id),
        FirestoreCodec.sharedRevocation(
          txId: id,
          coupleId: coupleId,
          updatedByPartner: partnerId,
          accountId: t.accountId,
        ),
      );
    }

    await _writeRef(
      'transactions',
      id,
      accountId: t.accountId,
      partnerVisible: shared,
    );
    await _requeueReceiptsOf([id]);
    return _Write(
      batch.commit(),
      rollback: () => _restoreRef('transactions', id, before),
    );
  }

  Future<_Write?> _issueReceiptWrite(String id) async {
    final r = await _getReceipt(id);
    if (r == null) return null;
    if (r.ownerId == partnerId &&
        r.storagePath == null &&
        r.localPath != null &&
        photos != null) {
      _queueUpload(id);
    }
    final before = await _getRef('receipts', id);
    final visible = await _isReceiptVisible(r);
    await _writeRef('receipts', id, partnerVisible: visible);
    return _Write(
      _col('receipts').doc(id).set({
        ...FirestoreCodec.encode(r),
        FirestoreCodec.partnerVisible: visible,
      }, SetOptions(merge: true)),
      rollback: () => _restoreRef('receipts', id, before),
    );
  }

  Future<bool> _isCoupleVisible(FinTransaction t) async {
    final target = t.toAccountId;
    final goal = t.goalId;
    return SyncVisibility.isCoupleVisible(
      t,
      source: await _getAccount(t.accountId),
      target: target == null ? null : await _getAccount(target),
      goal: goal == null ? null : await _getGoal(goal),
    );
  }

  Future<bool> _isReceiptVisible(Receipt r) async {
    final txId = r.transactionId;
    final tx = txId == null ? null : await _getTx(txId);
    if (tx == null) return false;
    final target = tx.toAccountId;
    final goal = tx.goalId;
    return SyncVisibility.isReceiptVisibleToPartner(
      r,
      tx: tx,
      source: await _getAccount(tx.accountId),
      target: target == null ? null : await _getAccount(target),
      goal: goal == null ? null : await _getGoal(goal),
    );
  }

  /// La privacy di un conto o di un obiettivo decide se giroconti e
  /// versamenti collegati (e i loro scontrini) restano visibili al partner:
  /// se lo stato pubblicato non è più corretto li rimette in coda.
  Future<void> _requeueDependents({String? accountId, String? goalId}) async {
    final query = db.select(db.transactions);
    if (accountId != null) {
      query.where((t) => t.toAccountId.equals(accountId));
    }
    if (goalId != null) query.where((t) => t.goalId.equals(goalId));
    final changed = <String>[];
    for (final t in await query.get()) {
      if (!await _canWriteTx(t)) continue;
      final ref = await _getRef('transactions', t.id);
      if (ref == null) continue; // mai pubblicato: è già nell'outbox
      if (await _isCoupleVisible(t) != ref.partnerVisible) {
        await _enqueue('transactions', t.id);
        changed.add(t.id);
      }
    }
    if (accountId != null) {
      final ids =
          await (db.select(db.transactions)..where(
                (t) =>
                    t.accountId.equals(accountId) |
                    t.toAccountId.equals(accountId),
              ))
              .map((t) => t.id)
              .get();
      await _requeueReceiptsOf(ids);
    } else {
      await _requeueReceiptsOf(changed);
    }
  }

  Future<void> _requeueReceiptsOf(List<String> txIds) async {
    for (final chunk in txIds.slices(500)) {
      final receipts =
          await (db.select(db.receipts)..where(
                (r) =>
                    r.transactionId.isIn(chunk) & r.ownerId.equals(partnerId),
              ))
              .get();
      for (final r in receipts) {
        final ref = await _getRef('receipts', r.id);
        if (ref == null) continue;
        if (await _isReceiptVisible(r) != ref.partnerVisible) {
          await _enqueue('receipts', r.id);
        }
      }
    }
  }

  Future<bool> _canWriteTx(FinTransaction t) async {
    if (t.partnerId == partnerId) return true;
    final account = await _getAccount(t.accountId);
    return account != null && (account.isJoint || account.ownerId == partnerId);
  }

  /// Dopo un rifiuto del server riporta la riga locale alla versione remota
  /// (se esiste ed è leggibile); altrimenti la lascia com'è.
  Future<void> _restoreRemote(String table, String id) async {
    try {
      final DocumentReference<_Json> ref;
      String? pathAccountId;
      if (table == 'transactions') {
        final remoteRef = await _getRef('transactions', id);
        pathAccountId = remoteRef?.accountId ?? (await _getTx(id))?.accountId;
        if (pathAccountId == null) return;
        ref = _txDoc(pathAccountId, id);
      } else if (table == 'couples') {
        ref = _coupleRef;
      } else if (table == 'holdings') {
        final h = await _getHolding(id);
        if (h == null) return;
        ref = _holdingDoc(h.accountId, id);
      } else {
        ref = _col(table).doc(id);
      }
      final snap = await ref.get(const GetOptions(source: Source.server));
      final data = snap.data();
      if (data == null) return;
      if (table == 'transactions') {
        await _applyTransactionDoc(
          data,
          pathAccountId: pathAccountId,
          mirror: false,
          force: true,
        );
      } else {
        await applyRemote(table, FirestoreCodec.decode(data), force: true);
      }
    } catch (e) {
      debugPrint('Sync: versione remota di $table/$id non disponibile: $e');
    }
  }

  // ================================================================= foto
  void _queueUpload(String receiptId) {
    final pending = {...?prefs.getStringList(_uploadsKey)};
    if (pending.add(receiptId)) {
      unawaited(prefs.setStringList(_uploadsKey, pending.toList()));
    }
    _uploads = _uploads
        .then((_) => _uploadPhoto(receiptId))
        .catchError((Object e) => debugPrint('Sync: upload interrotto: $e'));
  }

  Future<void> _retryPendingUploads() async {
    for (final id in prefs.getStringList(_uploadsKey) ?? const <String>[]) {
      _uploads = _uploads
          .then((_) => _uploadPhoto(id))
          .catchError((Object e) => debugPrint('Sync: upload interrotto: $e'));
    }
    await _uploads;
  }

  Future<void> _forgetUpload(String receiptId) async {
    final pending = prefs.getStringList(_uploadsKey) ?? const <String>[];
    if (!pending.contains(receiptId)) return;
    await prefs.setStringList(_uploadsKey, [
      for (final id in pending)
        if (id != receiptId) id,
    ]);
  }

  /// Carica la foto compressa su Storage, poi pubblica `storage_path`.
  /// Senza rete (o senza Storage attivo) la foto resta sul telefono e il
  /// caricamento viene ritentato alla sincronizzazione successiva.
  Future<void> _uploadPhoto(String receiptId) async {
    final store = photos;
    if (_disposed || store == null) return;
    final r = await _getReceipt(receiptId);
    final localPath = r?.localPath;
    if (r == null ||
        r.storagePath != null ||
        localPath == null ||
        r.ownerId != partnerId ||
        !File(localPath).existsSync()) {
      await _forgetUpload(receiptId);
      return;
    }
    try {
      final path = await store
          .uploadReceipt(
            file: File(localPath),
            coupleId: coupleId,
            receiptId: receiptId,
          )
          .timeout(const Duration(minutes: 2));
      await _run(() async {
        final current = await _getReceipt(receiptId);
        if (current == null) return;
        await db
            .into(db.receipts)
            .insertOnConflictUpdate(
              current.copyWith(storagePath: path).toInsertable(),
            );
        await _enqueue('receipts', receiptId);
      });
      await _forgetUpload(receiptId);
      schedulePush();
    } catch (e) {
      debugPrint(
        'Sync: foto dello scontrino $receiptId non caricata ($e): '
        'nuovo tentativo alla prossima sincronizzazione',
      );
    }
  }

  // ========================================================== saldo attuale
  /// Ricalcola il saldo pubblicato (es. dopo un aggiornamento delle quotazioni).
  void scheduleBalanceRefresh() => _scheduleBalanceRefresh();

  void _scheduleBalanceRefresh() {
    if (_disposed) return;
    _balanceTimer?.cancel();
    _balanceTimer = Timer(
      debounce * 2,
      () => unawaited(_run(_refreshBalances)),
    );
  }

  /// Pubblica il saldo attuale dei propri conti personali: il partner non
  /// può leggere i movimenti dei conti "Solo saldo" e usa questo valore.
  ///
  /// Per i Conti Titoli il saldo comprende il controvalore delle posizioni
  /// alle ultime quotazioni in cache. Siccome i prezzi cambiano di continuo,
  /// piccole oscillazioni (sotto € 10 o lo 0,2%) vengono ripubblicate al
  /// massimo ogni 30 minuti, per non scrivere su Firestore a ogni prezzo.
  Future<void> _refreshBalances() async {
    final mine =
        await (db.select(db.accounts)..where(
              (a) =>
                  a.coupleId.equals(coupleId) &
                  a.ownerId.equals(partnerId) &
                  a.isJoint.equals(false) &
                  a.deletedAt.isNull(),
            ))
            .get();
    if (mine.isEmpty) return;
    final ids = [for (final a in mine) a.id];
    final transactions =
        await (db.select(db.transactions)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  (t.accountId.isIn(ids) | t.toAccountId.isIn(ids)),
            ))
            .get();
    final balances = FinanceData.computeBalances(mine, transactions);
    final holdings = await (db.select(
      db.holdings,
    )..where((h) => h.accountId.isIn(ids) & h.deletedAt.isNull())).get();
    final byAccount = groupBy(holdings, (Holding h) => h.accountId);
    final quotes = byAccount.isEmpty
        ? const <String, MarketQuote>{}
        : {for (final q in await db.select(db.marketQuotes).get()) q.symbol: q};
    final now = DateTime.now();
    var changed = false;
    for (final a in mine) {
      final cash = balances[a.id];
      if (cash == null) continue;
      final positions = byAccount[a.id] ?? const <Holding>[];
      final balance = positions.isEmpty
          ? cash
          : cash + PortfolioMath.summarize(positions, quotes).valueCents;
      final cached = a.balanceCacheCents;
      if (balance == cached) continue;
      if (positions.isNotEmpty && cached != null) {
        final tolerance = math.max(1000, (balance.abs() * 0.002).round());
        final last = _balancePublishedAt[a.id];
        final recent =
            last != null && now.difference(last) < const Duration(minutes: 30);
        if ((balance - cached).abs() < tolerance && recent) continue;
      }
      _balancePublishedAt[a.id] = now;
      await db
          .into(db.accounts)
          .insertOnConflictUpdate(
            a
                .copyWith(balanceCacheCents: balance, updatedAt: DateTime.now())
                .toInsertable(),
          );
      await _enqueue('accounts', a.id);
      changed = true;
    }
    if (changed) {
      _debounce?.cancel();
      _debounce = Timer(debounce, () => unawaited(push()));
    }
  }

  // ================================================================ utilità
  Future<DateTime?> _localUpdatedAt(String table, String id) async {
    final info = db.allTables.firstWhereOrNull(
      (t) => t.actualTableName == table,
    );
    if (info == null) return null;
    final row = await db
        .customSelect(
          'SELECT updated_at FROM ${info.actualTableName} WHERE id = ? LIMIT 1',
          variables: [Variable.withString(id)],
          readsFrom: {info},
        )
        .getSingleOrNull();
    if (row == null) return null;
    return row.readNullable<DateTime>('updated_at');
  }

  Future<FinTransaction?> _getTx(String id) => (db.select(
    db.transactions,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Account?> _getAccount(String id) =>
      (db.select(db.accounts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Goal?> _getGoal(String id) =>
      (db.select(db.goals)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Holding?> _getHolding(String id) =>
      (db.select(db.holdings)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Receipt?> _getReceipt(String id) =>
      (db.select(db.receipts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<String?> _loadOtherPartner() async {
    final partners =
        await (db.select(db.partners)..where(
              (p) => p.coupleId.equals(coupleId) & p.id.equals(partnerId).not(),
            ))
            .get();
    return partners.firstOrNull?.id;
  }

  Future<RemoteRef?> _getRef(String table, String id) =>
      (db.select(db.remoteRefs)
            ..where((r) => r.entityTable.equals(table) & r.rowId.equals(id)))
          .getSingleOrNull();

  /// Aggiorna lo stato remoto di una riga; i parametri omessi restano
  /// invariati ([unset]).
  Future<void> _writeRef(
    String table,
    String id, {
    Object? accountId = unset,
    bool? partnerVisible,
  }) async {
    final current = await _getRef(table, id);
    await db
        .into(db.remoteRefs)
        .insertOnConflictUpdate(
          RemoteRefsCompanion.insert(
            entityTable: table,
            rowId: id,
            accountId: Value(
              identical(accountId, unset)
                  ? current?.accountId
                  : accountId as String?,
            ),
            partnerVisible: Value(
              partnerVisible ?? current?.partnerVisible ?? false,
            ),
          ),
        );
  }

  Future<void> _restoreRef(String table, String id, RemoteRef? before) async {
    if (before == null) {
      await (db.delete(
        db.remoteRefs,
      )..where((r) => r.entityTable.equals(table) & r.rowId.equals(id))).go();
    } else {
      await db.into(db.remoteRefs).insertOnConflictUpdate(before);
    }
  }

  Future<Set<String>> _pendingIds(String table) async =>
      (await (db.select(
            db.outboxEntries,
          )..where((t) => t.entityTable.equals(table))).get())
          .map((e) => e.rowId)
          .toSet();

  Future<bool> _hasPending(String table, String id) async =>
      (await (db.select(db.outboxEntries)
                ..where((t) => t.entityTable.equals(table) & t.rowId.equals(id))
                ..limit(1))
              .get())
          .isNotEmpty;

  Future<int> _pendingCount() async {
    final count = db.outboxEntries.id.count();
    final row = await (db.selectOnly(
      db.outboxEntries,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }
}
