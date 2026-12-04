import 'package:pub_semver/pub_semver.dart';

import 'app_version.dart';

/// Una release pubblicata su GitHub (`/releases/latest`).
class AppRelease {
  const AppRelease({
    required this.tagName,
    required this.version,
    required this.name,
    required this.notes,
    required this.htmlUrl,
    this.apkUrl,
    this.publishedAt,
  });

  /// Tag Git della release, es. `v1.1.0`.
  final String tagName;
  final Version version;

  /// Titolo della release (es. "FinCouple v1.1.0").
  final String name;

  /// Note di rilascio (Markdown del campo `body`).
  final String notes;

  /// Pagina della release su GitHub.
  final String htmlUrl;

  /// Link diretto all'APK allegato alla release, se presente.
  final String? apkUrl;
  final DateTime? publishedAt;

  /// Etichetta della versione, es. `v1.1.0`.
  String get label => AppVersion.label(version);

  /// Dove scaricare l'aggiornamento: l'APK su Android (se allegato),
  /// altrimenti la pagina della release.
  String downloadUrl({required bool android}) =>
      android && apkUrl != null ? apkUrl! : htmlUrl;

  /// Interpreta la risposta di `GET /repos/{owner}/{repo}/releases/latest`.
  /// Restituisce null per bozze, pre-release o tag non semantici.
  static AppRelease? fromGitHub(Map<String, dynamic> json) {
    final tag = json['tag_name'];
    if (tag is! String) return null;
    if (json['draft'] == true || json['prerelease'] == true) return null;
    final version = AppVersion.tryParse(tag);
    if (version == null) return null;
    final htmlUrl = json['html_url'];
    String? apkUrl;
    final assets = json['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is! Map) continue;
        final name = asset['name'];
        final url = asset['browser_download_url'];
        if (name is String &&
            url is String &&
            url.startsWith('https://') &&
            name.toLowerCase().endsWith('.apk')) {
          apkUrl = url;
          break;
        }
      }
    }
    final title = json['name'];
    final body = json['body'];
    final published = json['published_at'];
    return AppRelease(
      tagName: tag,
      version: version,
      name: title is String && title.trim().isNotEmpty
          ? title.trim()
          : 'FinCouple ${AppVersion.label(version)}',
      notes: body is String ? body.trim() : '',
      htmlUrl: htmlUrl is String && htmlUrl.startsWith('https://')
          ? htmlUrl
          : 'https://github.com/Perruzz/FinCouple/releases/tag/$tag',
      apkUrl: apkUrl,
      publishedAt: published is String ? DateTime.tryParse(published) : null,
    );
  }

  /// Copia locale (SharedPreferences) per mostrare banner e dettagli offline.
  Map<String, dynamic> toJson() => {
    'tag_name': tagName,
    'name': name,
    'body': notes,
    'html_url': htmlUrl,
    'published_at': publishedAt?.toUtc().toIso8601String(),
    'assets': [
      if (apkUrl != null)
        {'name': 'FinCouple.apk', 'browser_download_url': apkUrl},
    ],
  };
}
