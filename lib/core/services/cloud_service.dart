import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Configurazione Supabase: URL del progetto + chiave pubblica (anon /
/// publishable). Può arrivare dal build (`--dart-define-from-file=.env`)
/// oppure essere inserita direttamente nell'app (Impostazioni → Cloud).
@immutable
class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.anonKey});

  final String url;
  final String anonKey;

  static const _kUrl = 'cloud.supabase_url';
  static const _kKey = 'cloud.supabase_key';

  static const SupabaseConfig fromEnvironment = SupabaseConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  bool get isValid {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        uri.hasScheme &&
        uri.host.isNotEmpty &&
        anonKey.trim().length > 20;
  }

  /// Le chiavi salvate nell'app hanno la precedenza su quelle di build.
  static SupabaseConfig resolve(SharedPreferences prefs) {
    final saved = SupabaseConfig(
      url: prefs.getString(_kUrl) ?? '',
      anonKey: prefs.getString(_kKey) ?? '',
    );
    if (saved.isValid) return saved;
    return fromEnvironment;
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setString(_kUrl, url.trim());
    await prefs.setString(_kKey, anonKey.trim());
  }

  static Future<void> clear(SharedPreferences prefs) async {
    await prefs.remove(_kUrl);
    await prefs.remove(_kKey);
  }
}

/// Risultato delle RPC di pairing.
@immutable
class PairingResult {
  const PairingResult({
    required this.coupleId,
    required this.partnerId,
    this.inviteCode,
    this.coupleName,
  });

  final String coupleId;
  final String partnerId;
  final String? inviteCode;
  final String? coupleName;
}

/// Accesso a Supabase: inizializzazione, autenticazione, pairing e Storage.
class CloudService {
  CloudService._();

  static final CloudService instance = CloudService._();

  bool _initialized = false;
  SupabaseConfig? _activeConfig;

  bool get isInitialized => _initialized;
  SupabaseConfig? get activeConfig => _activeConfig;

  SupabaseClient get client {
    if (!_initialized) throw StateError('Supabase non è configurato');
    return Supabase.instance.client;
  }

  /// Inizializza il client (una sola volta per esecuzione dell'app).
  /// Restituisce false se è già attiva una configurazione diversa: in quel
  /// caso serve riavviare l'app.
  Future<bool> initialize(SupabaseConfig config) async {
    if (!config.isValid) return false;
    if (_initialized) {
      return _activeConfig?.url == config.url &&
          _activeConfig?.anonKey == config.anonKey;
    }
    await Supabase.initialize(
      url: config.url.trim(),
      publishableKey: config.anonKey.trim(),
      debug: false,
    );
    _initialized = true;
    _activeConfig = config;
    return true;
  }

  // ---------------------------------------------------------------- auth
  User? get currentUser => _initialized ? client.auth.currentUser : null;

  Stream<AuthState> get authChanges => _initialized
      ? client.auth.onAuthStateChange
      : const Stream<AuthState>.empty();

  Future<User> signIn(String email, String password) async {
    final res = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user == null) throw const AuthException('Accesso non riuscito');
    return user;
  }

  /// Registrazione: se il progetto richiede la conferma email, `session` è nulla.
  Future<AuthResponse> signUp(String email, String password) =>
      client.auth.signUp(email: email.trim(), password: password);

  Future<void> signOut() async {
    if (_initialized) await client.auth.signOut();
  }

  // ------------------------------------------------------------- pairing
  /// Coppia già associata all'utente corrente (login su un nuovo telefono).
  Future<PairingResult?> existingMembership() async {
    final uid = currentUser?.id;
    if (uid == null) return null;
    final rows = await client
        .from('partners')
        .select('id, couple_id')
        .eq('user_id', uid)
        .isFilter('deleted_at', null)
        .limit(1);
    if (rows.isEmpty) return null;
    final row = rows.first;
    return PairingResult(
      coupleId: row['couple_id'] as String,
      partnerId: row['id'] as String,
    );
  }

  Future<PairingResult> createCouple({
    required String coupleName,
    required String displayName,
    required String emoji,
    required String coupleId,
    required String partnerId,
  }) async {
    final res = await client.rpc<Map<String, dynamic>>(
      'create_couple',
      params: {
        'p_couple_name': coupleName,
        'p_display_name': displayName,
        'p_emoji': emoji,
        'p_couple_id': coupleId,
        'p_partner_id': partnerId,
      },
    );
    return PairingResult(
      coupleId: res['couple_id'] as String,
      partnerId: res['partner_id'] as String,
      inviteCode: res['invite_code'] as String?,
    );
  }

  Future<PairingResult> joinCouple({
    required String inviteCode,
    required String displayName,
    required String emoji,
    required String partnerId,
  }) async {
    final res = await client.rpc<Map<String, dynamic>>(
      'join_couple',
      params: {
        'p_invite_code': inviteCode.trim().toUpperCase(),
        'p_display_name': displayName,
        'p_emoji': emoji,
        'p_partner_id': partnerId,
      },
    );
    return PairingResult(
      coupleId: res['couple_id'] as String,
      partnerId: res['partner_id'] as String,
      coupleName: res['couple_name'] as String?,
    );
  }

  Future<String> regenerateInviteCode(String coupleId) async => client
      .rpc<String>('regenerate_invite_code', params: {'p_couple_id': coupleId});

  // ------------------------------------------------------------- storage
  static const receiptsBucket = 'receipts';

  Future<String> uploadReceipt({
    required File file,
    required String coupleId,
    required String receiptId,
  }) async {
    final path = '$coupleId/$receiptId.jpg';
    await client.storage
        .from(receiptsBucket)
        .upload(
          path,
          file,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
    return path;
  }

  Future<Uint8List> downloadReceipt(String storagePath) =>
      client.storage.from(receiptsBucket).download(storagePath);

  /// Messaggio d'errore leggibile per l'utente.
  static String describeError(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login')) {
        return 'Email o password non corretti.';
      }
      if (msg.contains('already registered')) {
        return 'Questa email è già registrata: accedi.';
      }
      if (msg.contains('email not confirmed')) {
        return 'Conferma prima l\'email che ti abbiamo inviato.';
      }
      return error.message;
    }
    if (error is PostgrestException) return error.message;
    if (error is SocketException) {
      return 'Connessione assente: riprova quando sei online.';
    }
    return error.toString();
  }
}
