import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local/app_database.dart';
import '../data/repositories/finance_repository.dart';
import '../domain/enums.dart';
import '../l10n/l10n.dart';
import '../services/local_data_cleaner.dart';
import '../theme/pastel_palette.dart';

part 'core_providers.g.dart';

/// Istanza di SharedPreferences, inizializzata in `main()` prima di runApp.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) => throw UnimplementedError(
  'sharedPreferencesProvider va sovrascritto in main()',
);

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

// ===================================================================== sessione

/// Stato della sessione: modalità dati, coppia attiva e partner che guarda.
@immutable
class SessionState {
  const SessionState({
    required this.onboarded,
    required this.mode,
    this.coupleId,
    this.partnerId,
  });

  final bool onboarded;
  final DataMode mode;
  final String? coupleId;

  /// Partner che sta usando il dispositivo (in demo si può cambiare "vista").
  final String? partnerId;

  bool get isReady => onboarded && coupleId != null && partnerId != null;
  bool get isDemo => mode == DataMode.demo;
  bool get isCloud => mode == DataMode.cloud;

  SessionState copyWith({
    bool? onboarded,
    DataMode? mode,
    String? coupleId,
    String? partnerId,
  }) => SessionState(
    onboarded: onboarded ?? this.onboarded,
    mode: mode ?? this.mode,
    coupleId: coupleId ?? this.coupleId,
    partnerId: partnerId ?? this.partnerId,
  );

  @override
  bool operator ==(Object other) =>
      other is SessionState &&
      other.onboarded == onboarded &&
      other.mode == mode &&
      other.coupleId == coupleId &&
      other.partnerId == partnerId;

  @override
  int get hashCode => Object.hash(onboarded, mode, coupleId, partnerId);
}

@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  static const _kOnboarded = 'session.onboarded';
  static const _kMode = 'session.mode';
  static const _kCouple = 'session.couple_id';
  static const _kPartner = 'session.partner_id';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  SessionState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return SessionState(
      onboarded: prefs.getBool(_kOnboarded) ?? false,
      mode:
          DataMode.values.asNameMap()[prefs.getString(_kMode)] ?? DataMode.demo,
      coupleId: prefs.getString(_kCouple),
      partnerId: prefs.getString(_kPartner),
    );
  }

  /// Attiva una sessione dopo onboarding, demo o pairing cloud.
  Future<void> start({
    required DataMode mode,
    required String coupleId,
    required String partnerId,
  }) async {
    await _prefs.setString(_kMode, mode.name);
    await _prefs.setString(_kCouple, coupleId);
    await _prefs.setString(_kPartner, partnerId);
    await _prefs.setBool(_kOnboarded, true);
    state = SessionState(
      onboarded: true,
      mode: mode,
      coupleId: coupleId,
      partnerId: partnerId,
    );
  }

  /// Prepara una sessione cloud non ancora completata (pairing in corso).
  Future<void> prepare({
    required DataMode mode,
    required String coupleId,
    required String partnerId,
  }) async {
    await _prefs.setString(_kMode, mode.name);
    await _prefs.setString(_kCouple, coupleId);
    await _prefs.setString(_kPartner, partnerId);
    state = state.copyWith(
      mode: mode,
      coupleId: coupleId,
      partnerId: partnerId,
    );
  }

  /// In modalità demo/locale: guarda l'app con gli occhi dell'altro partner.
  Future<void> switchViewer(String partnerId) async {
    await _prefs.setString(_kPartner, partnerId);
    state = state.copyWith(partnerId: partnerId);
  }

  /// Termina la sessione (reset demo, logout cloud) e torna all'onboarding.
  Future<void> reset() async {
    await _prefs.remove(_kOnboarded);
    await _prefs.remove(_kCouple);
    await _prefs.remove(_kPartner);
    await _prefs.remove(_kMode);
    state = const SessionState(onboarded: false, mode: DataMode.demo);
  }
}

// ===================================================================== settings

@immutable
class AppSettings {
  const AppSettings({
    required this.palette,
    required this.themeMode,
    this.language = AppLanguage.system,
    required this.privacyMode,
    this.hideWidgetAmounts = false,
    required this.biometricLock,
    this.lockDelaySeconds = 0,
    required this.liquidityHorizonDays,
    required this.notificationsEnabled,
    required this.hapticsEnabled,
    this.lastAccountId,
    this.lastSharedAccountId,
    this.lastCategory,
  });

  final PastelPalette palette;
  final ThemeMode themeMode;

  /// Lingua dell'interfaccia (Sistema / Italiano / Inglese).
  final AppLanguage language;

  /// "Privacy Occhio": gli importi sono offuscati finché non si tocca l'occhio.
  final bool privacyMode;

  /// Maschera sempre gli importi nei widget Home Screen (anche con Occhio spento).
  final bool hideWidgetAmounts;
  final bool biometricLock;

  /// Secondi in background dopo cui l'app si riblocca (0 = subito).
  final int lockDelaySeconds;

  /// Ritardi selezionabili per il blocco automatico.
  static const lockDelayOptions = [0, 30, 60, 300];

  Duration get relockDelay => Duration(seconds: lockDelaySeconds);

  /// Orizzonte dell'indicatore spese future (giorni).
  final int liquidityHorizonDays;
  final bool notificationsEnabled;
  final bool hapticsEnabled;

  /// Ultimo conto e macroarea usati nell'inserimento rapido.
  final String? lastAccountId;

  /// Ultimo conto usato per una spesa di coppia (di solito il cointestato).
  final String? lastSharedAccountId;
  final String? lastCategory;

  static const _keep = Object();

  AppSettings copyWith({
    PastelPalette? palette,
    ThemeMode? themeMode,
    AppLanguage? language,
    bool? privacyMode,
    bool? hideWidgetAmounts,
    bool? biometricLock,
    int? lockDelaySeconds,
    int? liquidityHorizonDays,
    bool? notificationsEnabled,
    bool? hapticsEnabled,
    Object? lastAccountId = _keep,
    Object? lastSharedAccountId = _keep,
    Object? lastCategory = _keep,
  }) => AppSettings(
    palette: palette ?? this.palette,
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
    privacyMode: privacyMode ?? this.privacyMode,
    hideWidgetAmounts: hideWidgetAmounts ?? this.hideWidgetAmounts,
    biometricLock: biometricLock ?? this.biometricLock,
    lockDelaySeconds: lockDelaySeconds ?? this.lockDelaySeconds,
    liquidityHorizonDays: liquidityHorizonDays ?? this.liquidityHorizonDays,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    lastAccountId: identical(lastAccountId, _keep)
        ? this.lastAccountId
        : lastAccountId as String?,
    lastSharedAccountId: identical(lastSharedAccountId, _keep)
        ? this.lastSharedAccountId
        : lastSharedAccountId as String?,
    lastCategory: identical(lastCategory, _keep)
        ? this.lastCategory
        : lastCategory as String?,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.palette == palette &&
      other.themeMode == themeMode &&
      other.language == language &&
      other.privacyMode == privacyMode &&
      other.hideWidgetAmounts == hideWidgetAmounts &&
      other.biometricLock == biometricLock &&
      other.lockDelaySeconds == lockDelaySeconds &&
      other.liquidityHorizonDays == liquidityHorizonDays &&
      other.notificationsEnabled == notificationsEnabled &&
      other.hapticsEnabled == hapticsEnabled &&
      other.lastAccountId == lastAccountId &&
      other.lastSharedAccountId == lastSharedAccountId &&
      other.lastCategory == lastCategory;

  @override
  int get hashCode => Object.hash(
    palette,
    themeMode,
    language,
    privacyMode,
    hideWidgetAmounts,
    biometricLock,
    lockDelaySeconds,
    liquidityHorizonDays,
    notificationsEnabled,
    hapticsEnabled,
    lastAccountId,
    lastSharedAccountId,
    lastCategory,
  );
}

@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  static const _kPalette = 'settings.palette';
  static const _kThemeMode = 'settings.theme_mode';

  /// Chiave della lingua (letta anche dall'isolate dei controlli in background).
  static const kLanguage = L10n.preferenceKey;
  static const _kPrivacy = 'settings.privacy_mode';
  static const _kHideWidgetAmounts = 'settings.hide_widget_amounts';
  static const _kBiometric = 'settings.biometric_lock';
  static const _kLockDelay = 'settings.lock_delay';
  static const _kHorizon = 'settings.liquidity_horizon';
  static const _kNotifications = 'settings.notifications';
  static const _kHaptics = 'settings.haptics';
  static const _kLastAccount = 'settings.last_account';
  static const _kLastSharedAccount = 'settings.last_shared_account';
  static const _kLastCategory = 'settings.last_category';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      palette: PastelPalette.fromName(prefs.getString(_kPalette)),
      themeMode:
          ThemeMode.values.asNameMap()[prefs.getString(_kThemeMode)] ??
          ThemeMode.system,
      language: AppLanguage.fromStorage(prefs.getString(kLanguage)),
      privacyMode: prefs.getBool(_kPrivacy) ?? false,
      hideWidgetAmounts: prefs.getBool(_kHideWidgetAmounts) ?? false,
      biometricLock: prefs.getBool(_kBiometric) ?? false,
      lockDelaySeconds: prefs.getInt(_kLockDelay) ?? 0,
      liquidityHorizonDays: prefs.getInt(_kHorizon) ?? 30,
      notificationsEnabled: prefs.getBool(_kNotifications) ?? true,
      hapticsEnabled: prefs.getBool(_kHaptics) ?? true,
      lastAccountId: prefs.getString(_kLastAccount),
      lastSharedAccountId: prefs.getString(_kLastSharedAccount),
      lastCategory: prefs.getString(_kLastCategory),
    );
  }

  Future<void> setPalette(PastelPalette palette) async {
    state = state.copyWith(palette: palette);
    await _prefs.setString(_kPalette, palette.name);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_kThemeMode, mode.name);
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    await _prefs.setString(kLanguage, language.storageKey);
  }

  Future<void> togglePrivacy() async {
    state = state.copyWith(privacyMode: !state.privacyMode);
    await _prefs.setBool(_kPrivacy, state.privacyMode);
  }

  Future<void> setHideWidgetAmounts(bool hide) async {
    state = state.copyWith(hideWidgetAmounts: hide);
    await _prefs.setBool(_kHideWidgetAmounts, hide);
  }

  Future<void> setBiometricLock(bool enabled) async {
    state = state.copyWith(biometricLock: enabled);
    await _prefs.setBool(_kBiometric, enabled);
  }

  Future<void> setLockDelay(int seconds) async {
    state = state.copyWith(lockDelaySeconds: seconds);
    await _prefs.setInt(_kLockDelay, seconds);
  }

  Future<void> setLiquidityHorizon(int days) async {
    state = state.copyWith(liquidityHorizonDays: days);
    await _prefs.setInt(_kHorizon, days);
  }

  Future<void> setNotifications(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _prefs.setBool(_kNotifications, enabled);
  }

  Future<void> setHaptics(bool enabled) async {
    state = state.copyWith(hapticsEnabled: enabled);
    await _prefs.setBool(_kHaptics, enabled);
  }

  /// Ricorda conto e macroarea dell'ultimo inserimento: le spese di coppia
  /// hanno un conto a parte, così la prossima si apre già sul cointestato.
  Future<void> rememberQuickAdd({
    String? accountId,
    String? category,
    bool shared = false,
  }) async {
    state = state.copyWith(
      lastAccountId: !shared && accountId != null
          ? accountId
          : AppSettings._keep,
      lastSharedAccountId: shared && accountId != null
          ? accountId
          : AppSettings._keep,
      lastCategory: category ?? AppSettings._keep,
    );
    if (accountId != null) {
      await _prefs.setString(
        shared ? _kLastSharedAccount : _kLastAccount,
        accountId,
      );
    }
    if (category != null) await _prefs.setString(_kLastCategory, category);
  }

  /// Azzera la memoria dell'inserimento rapido (chiamata al reset locale).
  Future<void> clearQuickAddHistory() async {
    state = state.copyWith(
      lastAccountId: null,
      lastSharedAccountId: null,
      lastCategory: null,
    );
    await _prefs.remove(_kLastAccount);
    await _prefs.remove(_kLastSharedAccount);
    await _prefs.remove(_kLastCategory);
  }
}

// ===================================================================== repository

/// Callback registrata dal SyncEngine per essere avvisato delle scritture.
@Riverpod(keepAlive: true)
class LocalWriteSignal extends _$LocalWriteSignal {
  @override
  int build() => 0;

  void ping() => state++;
}

@Riverpod(keepAlive: true)
FinanceRepository financeRepository(Ref ref) {
  final mode = ref.watch(sessionControllerProvider.select((s) => s.mode));
  return FinanceRepository(
    ref.watch(appDatabaseProvider),
    enqueueForSync: mode == DataMode.cloud,
    onLocalWrite: () => ref.read(localWriteSignalProvider.notifier).ping(),
    // Ogni svuotamento del database azzera anche i cursori del SyncEngine.
    onWipe: () =>
        LocalDataCleaner.clearSyncState(ref.read(sharedPreferencesProvider)),
  );
}
