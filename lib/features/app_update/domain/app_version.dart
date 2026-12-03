import 'package:pub_semver/pub_semver.dart';

/// Confronto semantico (SemVer 2.0) tra il tag di una release GitHub e la
/// versione installata dell'app.
///
/// - accetta il prefisso `v` dei tag (`v1.1.0`) e le versioni abbreviate
///   (`1.2` → `1.2.0`);
/// - ignora i metadati di build (`1.0.0+7` equivale a `1.0.0`), che su
///   Android/iOS sono solo il numero progressivo della build;
/// - una pre-release (`1.1.0-beta.1`) precede la versione finale `1.1.0`.
abstract final class AppVersion {
  static final _short = RegExp(r'^(\d+)(?:\.(\d+))?(?:\.(\d+))?(.*)$');

  /// Interpreta `raw` (es. `v1.1.0`, `1.0.0+1`, ` V2 `); null se non valida.
  static Version? tryParse(String? raw) {
    if (raw == null) return null;
    var value = raw.trim();
    if (value.startsWith('v') || value.startsWith('V')) {
      value = value.substring(1);
    }
    final match = _short.firstMatch(value);
    if (match == null) return null;
    final normalized =
        '${match.group(1)}.${match.group(2) ?? '0'}.${match.group(3) ?? '0'}'
        '${match.group(4) ?? ''}';
    try {
      return Version.parse(normalized);
    } on FormatException {
      return null;
    }
  }

  /// La stessa versione senza metadati di build.
  static Version withoutBuild(Version version) => Version(
    version.major,
    version.minor,
    version.patch,
    pre: version.preRelease.isEmpty ? null : version.preRelease.join('.'),
  );

  /// Confronto semantico: negativo se `a` < `b`, zero se equivalenti.
  static int compare(Version a, Version b) =>
      withoutBuild(a).compareTo(withoutBuild(b));

  /// true se `remote` (tag GitHub) è più recente di `installed`.
  /// Valori non interpretabili non segnalano mai un aggiornamento.
  static bool isNewer(String? remote, String? installed) {
    final r = tryParse(remote);
    final i = tryParse(installed);
    if (r == null || i == null) return false;
    return compare(r, i) > 0;
  }

  /// Etichetta leggibile, es. `v1.1.0` o `v1.1.0-beta.1`.
  static String label(Version version) => 'v${withoutBuild(version)}';
}
