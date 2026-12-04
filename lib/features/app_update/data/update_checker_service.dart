import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/l10n.dart';
import '../domain/app_release.dart';
import '../domain/app_version.dart';

/// Esito di un controllo degli aggiornamenti.
enum UpdateCheckStatus {
  /// Su GitHub c'è una release più recente della versione installata.
  updateAvailable,

  /// La versione installata è la più recente.
  upToDate,

  /// Il repository non ha ancora release pubblicate.
  noReleases,

  /// Offline, timeout, rate limit o risposta inattesa (gestito in silenzio).
  failed,
}

class UpdateCheckResult {
  const UpdateCheckResult(
    this.status, {
    required this.checkedAt,
    this.release,
    this.message,
  });

  final UpdateCheckStatus status;
  final DateTime checkedAt;

  /// Ultima release pubblicata (presente se il controllo è riuscito).
  final AppRelease? release;

  /// Motivo dell'errore, leggibile dall'utente.
  final String? message;

  bool get hasUpdate => status == UpdateCheckStatus.updateAvailable;
}

/// Controlla le GitHub Releases di `Perruzz/FinCouple` e ricorda localmente
/// l'ultimo controllo e l'ultima versione notificata.
///
/// Non lancia mai eccezioni: offline, timeout, rate limit (60 richieste/ora
/// senza token) o assenza di release producono un esito silenzioso.
class UpdateCheckerService {
  UpdateCheckerService({
    required this._client,
    required this._prefs,
    required this.installedVersion,
    DateTime Function()? clock,
    this.timeout = const Duration(seconds: 8),
  }) : _clock = clock ?? DateTime.now;

  final http.Client _client;
  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  /// Versione installata (da `package_info_plus`, es. `1.0.0`).
  final String installedVersion;
  final Duration timeout;

  static const repository = 'Perruzz/FinCouple';
  static final Uri latestReleaseUri = Uri.https(
    'api.github.com',
    '/repos/$repository/releases/latest',
  );
  static const releasesPage = 'https://github.com/$repository/releases';

  /// Intervallo del controllo automatico.
  static const checkInterval = Duration(hours: 24);

  static const kLastCheck = 'update.last_check';
  static const kLastNotifiedTag = 'update.last_notified_tag';
  static const kLatestRelease = 'update.latest_release';
  static const kAutoCheck = 'update.auto_check';
  static const kDismissedTag = 'update.dismissed_tag';

  DateTime? get lastCheck {
    final raw = _prefs.getString(kLastCheck);
    return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
  }

  /// Controllo automatico (avvio, ritorno in primo piano, task giornaliero).
  bool get autoCheckEnabled => _prefs.getBool(kAutoCheck) ?? true;

  Future<void> setAutoCheck(bool enabled) =>
      _prefs.setBool(kAutoCheck, enabled);

  /// Sono passate almeno 24 ore dall'ultimo controllo riuscito?
  bool get isCheckDue {
    final last = lastCheck;
    if (last == null) return true;
    final elapsed = _clock().difference(last);
    // Orologio spostato all'indietro: meglio ricontrollare.
    return elapsed.isNegative || elapsed >= checkInterval;
  }

  String? get lastNotifiedTag => _prefs.getString(kLastNotifiedTag);

  /// Tag per cui l'utente ha chiuso il banner in Home.
  String? get dismissedTag => _prefs.getString(kDismissedTag);

  Future<void> dismiss(AppRelease release) =>
      _prefs.setString(kDismissedTag, release.tagName);

  /// La release non è ancora stata notificata o ignorata su questo dispositivo?
  bool shouldNotify(AppRelease release) =>
      release.tagName != lastNotifiedTag &&
      release.tagName != dismissedTag &&
      AppVersion.isNewer(release.tagName, installedVersion);

  Future<void> markNotified(AppRelease release) =>
      _prefs.setString(kLastNotifiedTag, release.tagName);

  /// Aggiornamento disponibile già scaricato da un controllo precedente
  /// (anche dal task in background), valido solo se più recente
  /// della versione installata.
  AppRelease? get cachedUpdate {
    final raw = _prefs.getString(kLatestRelease);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      final release = AppRelease.fromGitHub(json);
      if (release == null ||
          !AppVersion.isNewer(release.tagName, installedVersion)) {
        return null;
      }
      return release;
    } on FormatException {
      return null;
    }
  }

  /// Interroga `releases/latest` e confronta il tag con la versione locale.
  Future<UpdateCheckResult> check() async {
    final now = _clock();
    try {
      final response = await _client
          .get(
            latestReleaseUri,
            headers: {
              'Accept': 'application/vnd.github+json',
              'X-GitHub-Api-Version': '2022-11-28',
              'User-Agent': 'FinCouple-App',
            },
          )
          .timeout(timeout);
      switch (response.statusCode) {
        case 200:
          final json = jsonDecode(utf8.decode(response.bodyBytes));
          final release = json is Map<String, dynamic>
              ? AppRelease.fromGitHub(json)
              : null;
          await _markChecked(now);
          if (release == null) {
            await _prefs.remove(kLatestRelease);
            return UpdateCheckResult(
              UpdateCheckStatus.noReleases,
              checkedAt: now,
            );
          }
          if (AppVersion.isNewer(release.tagName, installedVersion)) {
            await _prefs.setString(
              kLatestRelease,
              jsonEncode(release.toJson()),
            );
            return UpdateCheckResult(
              UpdateCheckStatus.updateAvailable,
              checkedAt: now,
              release: release,
            );
          }
          await _prefs.remove(kLatestRelease);
          return UpdateCheckResult(
            UpdateCheckStatus.upToDate,
            checkedAt: now,
            release: release,
          );
        case 404:
          // Nessuna release pubblicata (o repository non raggiungibile).
          await _markChecked(now);
          await _prefs.remove(kLatestRelease);
          return UpdateCheckResult(
            UpdateCheckStatus.noReleases,
            checkedAt: now,
          );
        case 403:
        case 429:
          // Rate limit di GitHub: si riprova al prossimo intervallo.
          await _markChecked(now);
          return UpdateCheckResult(
            UpdateCheckStatus.failed,
            checkedAt: now,
            message: L10n.current.updateErrorRateLimit,
          );
        default:
          return UpdateCheckResult(
            UpdateCheckStatus.failed,
            checkedAt: now,
            message: L10n.current.updateErrorStatus(response.statusCode),
          );
      }
    } on TimeoutException {
      return UpdateCheckResult(
        UpdateCheckStatus.failed,
        checkedAt: now,
        message: L10n.current.updateErrorTimeout,
      );
    } on FormatException {
      return UpdateCheckResult(
        UpdateCheckStatus.failed,
        checkedAt: now,
        message: L10n.current.updateErrorInvalid,
      );
    } catch (_) {
      // SocketException, ClientException, handshake TLS…: quasi sempre offline.
      return UpdateCheckResult(
        UpdateCheckStatus.failed,
        checkedAt: now,
        message: L10n.current.updateErrorOffline,
      );
    }
  }

  Future<void> _markChecked(DateTime at) =>
      _prefs.setString(kLastCheck, at.toUtc().toIso8601String());
}
