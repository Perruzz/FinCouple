import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/enums.dart';
import '../l10n/l10n.dart';
import '../providers/core_providers.dart';
import '../providers/data_providers.dart';
import '../services/cloud_service.dart';
import 'sync_engine.dart';

part 'sync_providers.g.dart';

/// Utente Firebase corrente (null se non autenticato o Firebase non
/// configurato in questa build).
@Riverpod(keepAlive: true)
Stream<User?> cloudUser(Ref ref) async* {
  final cloud = CloudService.instance;
  if (!cloud.isAvailable) {
    yield null;
    return;
  }
  yield cloud.currentUser;
  yield* cloud.authChanges;
}

/// Avvia e gestisce il SyncEngine quando la sessione è in modalità cloud.
@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  SyncEngine? _engine;
  StreamSubscription<SyncStatus>? _subscription;

  @override
  SyncStatus build() {
    final mode = ref.watch(sessionControllerProvider.select((s) => s.mode));
    final coupleId = ref.watch(
      sessionControllerProvider.select((s) => s.coupleId),
    );
    final partnerId = ref.watch(
      sessionControllerProvider.select((s) => s.partnerId),
    );
    // Solo l'uid: un nuovo oggetto User dello stesso account non riavvia il sync.
    final uid = ref.watch(cloudUserProvider.select((u) => u.value?.uid));

    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(_engine?.dispose());
      _subscription = null;
      _engine = null;
    });

    final cloud = CloudService.instance;
    if (mode != DataMode.cloud ||
        coupleId == null ||
        partnerId == null ||
        uid == null ||
        !cloud.isAvailable) {
      return SyncStatus.initial;
    }

    final engine = SyncEngine(
      db: ref.watch(appDatabaseProvider),
      firestore: cloud.firestore,
      coupleId: coupleId,
      partnerId: partnerId,
      prefs: ref.watch(sharedPreferencesProvider),
      photos: cloud,
    );
    _engine = engine;
    _subscription = engine.statusStream.listen((status) => state = status);
    ref.listen(localWriteSignalProvider, (_, _) => engine.schedulePush());
    // Nuove quotazioni: il saldo pubblicato dei Conti Titoli si aggiorna.
    ref.listen(marketQuotesProvider, (_, _) => engine.scheduleBalanceRefresh());
    Future<void>.microtask(engine.start);
    return SyncStatus(
      phase: SyncPhase.syncing,
      message: L10n.current.syncConnecting,
    );
  }

  bool get isActive => _engine != null;

  /// Ferma il motore (prima di svuotare il database locale): nessun listener
  /// può più scrivere finché la sessione non riparte.
  Future<void> shutdown() async {
    final engine = _engine;
    _engine = null;
    await _subscription?.cancel();
    _subscription = null;
    await engine?.dispose();
    state = SyncStatus.initial;
  }

  /// "Sincronizza ora": con [full] riapre anche i listener in tempo reale.
  Future<void> syncNow({bool full = false}) async =>
      _engine?.syncNow(full: full);
}

/// Modifiche locali in coda per Firebase (outbox): servono per avvisare prima
/// di un logout o di un reset che le farebbe perdere.
final pendingChangesProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(financeRepositoryProvider).watchPendingCount(),
);
