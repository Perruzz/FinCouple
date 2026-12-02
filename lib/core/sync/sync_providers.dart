import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/enums.dart';
import '../providers/core_providers.dart';
import '../services/cloud_service.dart';
import 'sync_engine.dart';

part 'sync_providers.g.dart';

/// Utente Supabase corrente (null se non autenticato o cloud non configurato).
@Riverpod(keepAlive: true)
Stream<User?> cloudUser(Ref ref) async* {
  final cloud = CloudService.instance;
  yield cloud.currentUser;
  if (!cloud.isInitialized) return;
  await for (final state in cloud.authChanges) {
    yield state.session?.user;
  }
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
    final user = ref.watch(cloudUserProvider).value;

    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(_engine?.dispose());
      _engine = null;
    });

    if (mode != DataMode.cloud ||
        coupleId == null ||
        user == null ||
        !CloudService.instance.isInitialized) {
      return SyncStatus.initial;
    }

    final engine = SyncEngine(
      db: ref.watch(appDatabaseProvider),
      client: CloudService.instance.client,
      coupleId: coupleId,
      prefs: ref.watch(sharedPreferencesProvider),
    );
    _engine = engine;
    _subscription = engine.statusStream.listen((status) => state = status);
    ref.listen(localWriteSignalProvider, (_, _) => engine.schedulePush());
    Future<void>.microtask(engine.start);
    return const SyncStatus(
      phase: SyncPhase.syncing,
      message: 'Connessione a Supabase…',
    );
  }

  bool get isActive => _engine != null;

  Future<void> syncNow() async => _engine?.syncNow();

  /// Esegue subito il push (es. dopo il pairing) e attende il risultato.
  Future<void> flush() async => _engine?.push();

  /// Scarica tutto (usato subito dopo l'unione a una coppia esistente).
  Future<void> pull() async => _engine?.pullAll();
}
