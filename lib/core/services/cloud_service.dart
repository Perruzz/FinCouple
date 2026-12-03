import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/entities.dart';
import '../domain/enums.dart';
import '../domain/ids.dart';
import '../sync/firestore_codec.dart';

/// Risultato del pairing (creazione o unione a uno spazio di coppia).
@immutable
class PairingResult {
  const PairingResult({
    required this.coupleId,
    required this.partnerId,
    this.inviteCode,
    this.coupleName,
    this.couple,
    this.partners = const [],
  });

  final String coupleId;
  final String partnerId;
  final String? inviteCode;
  final String? coupleName;

  /// Coppia e profili appena scritti/letti su Firestore, da salvare subito in
  /// locale (il wizard li usa prima che il sync li scarichi).
  final Couple? couple;
  final List<Partner> partners;
}

/// Errore con un messaggio già pronto per l'utente.
class CloudException implements Exception {
  const CloudException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Archivio delle foto degli scontrini (Firebase Storage; sostituibile nei
/// test del SyncEngine).
abstract interface class ReceiptPhotoStore {
  Future<String> uploadReceipt({
    required File file,
    required String coupleId,
    required String receiptId,
  });

  Future<Uint8List> downloadReceipt(String storagePath);
}

/// Accesso a Firebase: inizializzazione, autenticazione Email/Password,
/// pairing della coppia e foto degli scontrini su Cloud Storage.
///
/// Firebase è opzionale: senza `google-services.json` /
/// `GoogleService-Info.plist` l'inizializzazione fallisce in modo silenzioso
/// e l'app resta utilizzabile in modalità Demo e Locale.
class CloudService implements ReceiptPhotoStore {
  CloudService._();

  static final CloudService instance = CloudService._();

  /// Preferenza impostata al logout: la cache offline di Firestore viene
  /// svuotata al successivo avvio (è consentito solo prima di usarla).
  static const clearCacheFlag = 'cloud.clear_cache_on_start';

  static const _timeout = Duration(seconds: 20);

  bool _available = false;
  String? _initError;

  /// Vero se Firebase è stato inizializzato con la configurazione nativa.
  bool get isAvailable => _available;

  /// Motivo per cui Firebase non è disponibile (diagnostica).
  String? get initError => _initError;

  /// ID del progetto Firebase configurato (es. `fincouple-bdb66`).
  String? get projectId => _available ? Firebase.app().options.projectId : null;

  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get firestore => FirebaseFirestore.instance;
  FirebaseStorage get storage => FirebaseStorage.instance;

  /// Inizializza Firebase (una sola volta, in `main()`), attivando la
  /// persistenza offline nativa di Cloud Firestore.
  Future<bool> initialize(SharedPreferences prefs) async {
    if (_available) return true;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      _initError = e.toString();
      debugPrint('Firebase non configurato (solo Demo/Locale): $e');
      return false;
    }
    final db = FirebaseFirestore.instance;
    try {
      db.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (e) {
      debugPrint('Impostazioni Firestore già applicate: $e');
    }
    if (prefs.getBool(clearCacheFlag) ?? false) {
      try {
        await db.clearPersistence();
      } catch (e) {
        debugPrint('Cache Firestore non svuotata: $e');
      }
      await prefs.remove(clearCacheFlag);
    }
    FirebaseStorage.instance
      ..setMaxUploadRetryTime(const Duration(seconds: 30))
      ..setMaxDownloadRetryTime(const Duration(seconds: 30));
    _available = true;
    return true;
  }

  // ---------------------------------------------------------------- auth
  User? get currentUser => _available ? auth.currentUser : null;

  /// Utente corrente e cambi di sessione (login/logout).
  Stream<User?> get authChanges =>
      _available ? auth.authStateChanges() : Stream<User?>.value(null);

  Future<User> signIn(String email, String password) async {
    _requireAvailable();
    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw const CloudException('Accesso non riuscito.');
    return user;
  }

  /// Registrazione: con Firebase l'utente risulta subito autenticato.
  Future<User> signUp(String email, String password) async {
    _requireAvailable();
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw const CloudException('Registrazione non riuscita.');
    return user;
  }

  Future<void> signOut(SharedPreferences prefs) async {
    if (!_available) return;
    await auth.signOut();
    await prefs.setBool(clearCacheFlag, true);
  }

  void _requireAvailable() {
    if (!_available) {
      throw const CloudException(
        'Firebase non è configurato in questa build (vedi README).',
      );
    }
  }

  User _requireUser() {
    _requireAvailable();
    final user = auth.currentUser;
    if (user == null) {
      throw const CloudException('Accedi prima con il tuo account.');
    }
    return user;
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _serverGet(
    DocumentReference<Map<String, dynamic>> ref,
  ) => ref.get(const GetOptions(source: Source.server)).timeout(_timeout);

  // ------------------------------------------------------------- pairing
  /// Coppia già associata all'account (login su un nuovo telefono).
  Future<PairingResult?> existingMembership() async {
    final user = currentUser;
    if (user == null) return null;
    final snap = await _serverGet(firestore.doc(FirestorePaths.user(user.uid)));
    final data = snap.data();
    final coupleId = data?['couple_id'];
    final partnerId = data?['partner_id'];
    if (coupleId is! String || partnerId is! String) return null;
    return PairingResult(coupleId: coupleId, partnerId: partnerId);
  }

  Future<void> _ensureNotPaired(User user) async {
    final snap = await _serverGet(firestore.doc(FirestorePaths.user(user.uid)));
    if (snap.exists) {
      throw const CloudException(
        'Questo account appartiene già a uno spazio di coppia.',
      );
    }
  }

  /// Codice invito libero (6 caratteri senza 0/O e 1/I).
  Future<String> _freeInviteCode() async {
    for (var attempt = 0; attempt < 6; attempt++) {
      final code = Ids.inviteCode();
      final snap = await _serverGet(firestore.doc(FirestorePaths.invite(code)));
      if (!snap.exists) return code;
    }
    throw const CloudException(
      'Impossibile generare il codice invito: riprova.',
    );
  }

  /// Partner A: crea lo spazio di coppia, il proprio profilo e il codice
  /// invito in un'unica scrittura atomica.
  Future<PairingResult> createCouple({
    required String coupleName,
    required String displayName,
    required String iconKey,
    required String coupleId,
    required String partnerId,
  }) async {
    final user = _requireUser();
    await _ensureNotPaired(user);
    final code = await _freeInviteCode();
    final now = DateTime.now();
    final couple = Couple(
      id: coupleId,
      name: coupleName.trim().isEmpty ? 'La nostra coppia' : coupleName.trim(),
      inviteCode: code,
      splitMode: SplitMode.proportional,
      splitRatioABp: 5000,
      safetyBufferBp: 1000,
      createdBy: user.uid,
      createdAt: now,
      updatedAt: now,
    );
    final partner = Partner(
      id: partnerId,
      coupleId: coupleId,
      userId: user.uid,
      displayName: displayName.trim(),
      iconKey: iconKey,
      colorIndex: 0,
      role: PartnerRole.a,
      createdAt: now,
      updatedAt: now,
    );

    final batch = firestore.batch()
      ..set(firestore.doc(FirestorePaths.couple(coupleId)), {
        ...couple.toJson(),
        FirestoreCodec.updatedAt: FieldValue.serverTimestamp(),
        FirestoreCodec.members: {user.uid: partnerId},
      })
      ..set(
        firestore.doc(
          '${FirestorePaths.collection(coupleId, FirestorePaths.partners)}/$partnerId',
        ),
        FirestoreCodec.encode(partner),
      )
      ..set(firestore.doc(FirestorePaths.invite(code)), {
        'couple_id': coupleId,
        'created_by': user.uid,
        'created_at': FieldValue.serverTimestamp(),
      })
      ..set(firestore.doc(FirestorePaths.user(user.uid)), {
        'couple_id': coupleId,
        'partner_id': partnerId,
        'created_at': FieldValue.serverTimestamp(),
      });
    await batch.commit().timeout(_timeout);

    return PairingResult(
      coupleId: coupleId,
      partnerId: partnerId,
      inviteCode: code,
      coupleName: couple.name,
      couple: couple,
      partners: [partner],
    );
  }

  /// Partner B: si unisce con il codice invito, crea il proprio profilo e
  /// consuma l'invito.
  Future<PairingResult> joinCouple({
    required String inviteCode,
    required String displayName,
    required String iconKey,
    required String partnerId,
  }) async {
    final user = _requireUser();
    final code = inviteCode.trim().toUpperCase();
    await _ensureNotPaired(user);

    final invite = await _serverGet(firestore.doc(FirestorePaths.invite(code)));
    final coupleId = invite.data()?['couple_id'];
    if (!invite.exists || coupleId is! String) {
      throw const CloudException('Codice invito non valido.');
    }

    final now = DateTime.now();
    final partner = Partner(
      id: partnerId,
      coupleId: coupleId,
      userId: user.uid,
      displayName: displayName.trim(),
      iconKey: iconKey,
      colorIndex: 1,
      role: PartnerRole.b,
      createdAt: now,
      updatedAt: now,
    );
    final coupleRef = firestore.doc(FirestorePaths.couple(coupleId));
    // `update` con FieldPath: aggiunge solo la propria chiave in members; le
    // regole verificano che join_code coincida con il codice invito attuale.
    final batch = firestore.batch()
      ..update(coupleRef, <Object, Object?>{
        FieldPath([FirestoreCodec.members, user.uid]): partnerId,
        'join_code': code,
        FirestoreCodec.updatedAt: FieldValue.serverTimestamp(),
      })
      ..set(
        coupleRef.collection(FirestorePaths.partners).doc(partnerId),
        FirestoreCodec.encode(partner),
      )
      ..set(firestore.doc(FirestorePaths.user(user.uid)), {
        'couple_id': coupleId,
        'partner_id': partnerId,
        'created_at': FieldValue.serverTimestamp(),
      })
      ..delete(firestore.doc(FirestorePaths.invite(code)));
    try {
      await batch.commit().timeout(_timeout);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const CloudException(
          'Impossibile unirsi: lo spazio di coppia è già completo oppure le '
          'regole di Firestore non sono pubblicate.',
        );
      }
      rethrow;
    }

    // Ora l'account è membro: legge coppia e profili.
    final coupleSnap = await _serverGet(coupleRef);
    final couple = Couple.fromJson(
      FirestoreCodec.decode(coupleSnap.data() ?? const {}),
    );
    final partnersSnap = await coupleRef
        .collection(FirestorePaths.partners)
        .get(const GetOptions(source: Source.server))
        .timeout(_timeout);
    final partners = [
      for (final doc in partnersSnap.docs)
        Partner.fromJson(FirestoreCodec.decode(doc.data())),
    ];

    return PairingResult(
      coupleId: coupleId,
      partnerId: partnerId,
      coupleName: couple.name,
      couple: couple,
      partners: partners,
    );
  }

  /// Genera un nuovo codice invito (il precedente smette di funzionare).
  Future<String> regenerateInviteCode(String coupleId) async {
    final user = _requireUser();
    final coupleRef = firestore.doc(FirestorePaths.couple(coupleId));
    final current = await _serverGet(coupleRef);
    final oldCode = current.data()?['invite_code'];
    final code = await _freeInviteCode();

    final batch = firestore.batch()
      ..set(firestore.doc(FirestorePaths.invite(code)), {
        'couple_id': coupleId,
        'created_by': user.uid,
        'created_at': FieldValue.serverTimestamp(),
      })
      ..update(coupleRef, {
        'invite_code': code,
        FirestoreCodec.updatedAt: FieldValue.serverTimestamp(),
      });
    if (oldCode is String && oldCode != code) {
      final oldInvite = firestore.doc(FirestorePaths.invite(oldCode));
      if ((await _serverGet(oldInvite)).exists) batch.delete(oldInvite);
    }
    await batch.commit().timeout(_timeout);
    return code;
  }

  // ------------------------------------------------------------- storage
  /// Carica la foto compressa dello scontrino nella cartella della coppia.
  @override
  Future<String> uploadReceipt({
    required File file,
    required String coupleId,
    required String receiptId,
  }) async {
    final user = _requireUser();
    final path = FirestorePaths.receiptPhoto(coupleId, receiptId);
    await storage
        .ref(path)
        .putFile(
          file,
          SettableMetadata(
            contentType: 'image/jpeg',
            customMetadata: {'owner_uid': user.uid},
          ),
        );
    return path;
  }

  @override
  Future<Uint8List> downloadReceipt(String storagePath) async {
    _requireAvailable();
    final data = await storage.ref(storagePath).getData();
    if (data == null) throw const CloudException('Foto non disponibile.');
    return data;
  }

  // --------------------------------------------------------------- errori
  /// Messaggio d'errore leggibile per l'utente.
  static String describeError(Object error) {
    if (error is CloudException) return error.message;
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-credential' ||
        'invalid-login-credentials' ||
        'wrong-password' ||
        'user-not-found' => 'Email o password non corretti.',
        'email-already-in-use' => 'Questa email è già registrata: accedi.',
        'invalid-email' => 'Indirizzo email non valido.',
        'weak-password' => 'Password troppo debole: usa almeno 6 caratteri.',
        'user-disabled' => 'Questo account è stato disattivato.',
        'too-many-requests' => 'Troppi tentativi: riprova tra qualche minuto.',
        'network-request-failed' =>
          'Connessione assente: riprova quando sei online.',
        'operation-not-allowed' =>
          'Accesso con email e password non attivo: abilitalo in Firebase '
              'Console → Authentication.',
        _ => error.message ?? 'Errore di autenticazione (${error.code}).',
      };
    }
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' =>
          'Operazione non consentita dalle regole di sicurezza di Firebase.',
        'unavailable' || 'deadline-exceeded' =>
          'Connessione assente: riprova quando sei online.',
        'unauthenticated' => 'Sessione scaduta: accedi di nuovo.',
        'not-found' =>
          'Dati non trovati: verifica di aver creato il database Firestore.',
        'failed-precondition' =>
          error.message ?? 'Database Firestore non pronto (vedi README).',
        _ => error.message ?? 'Errore Firebase (${error.code}).',
      };
    }
    if (error is TimeoutException || error is SocketException) {
      return 'Connessione assente: riprova quando sei online.';
    }
    return error.toString();
  }
}
