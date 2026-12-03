import 'dart:convert';

import 'package:fincouple/features/app_update/application/update_providers.dart';
import 'package:fincouple/features/app_update/data/update_checker_service.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Corpo JSON di `GET /repos/Perruzz/FinCouple/releases/latest`.
Map<String, dynamic> githubRelease(
  String tag, {
  String body = '## Novità\n- Icone vettoriali\n- **Aggiornamenti** automatici',
  bool withApk = false,
  bool prerelease = false,
}) => {
  'tag_name': tag,
  'name': 'FinCouple $tag',
  'body': body,
  'draft': false,
  'prerelease': prerelease,
  'html_url': 'https://github.com/Perruzz/FinCouple/releases/tag/$tag',
  'published_at': '2026-12-03T10:00:00Z',
  'assets': [
    {
      'name': 'source-notes.txt',
      'browser_download_url': 'https://example.invalid/notes.txt',
    },
    if (withApk)
      {
        'name': 'FinCouple-$tag.apk',
        'browser_download_url':
            'https://github.com/Perruzz/FinCouple/releases/download/$tag/FinCouple-$tag.apk',
      },
  ],
};

/// Client HTTP finto che risponde come l'API di GitHub e conta le richieste.
class FakeGitHub {
  FakeGitHub({this.latestTag, this.statusCode = 200, this.offline = false});

  /// Tag dell'ultima release (null = nessuna release, risposta 404).
  String? latestTag;
  int statusCode;
  bool offline;
  bool withApk = false;
  int requests = 0;

  late final http.Client client = MockClient((request) async {
    requests++;
    if (offline) throw http.ClientException('offline', request.url);
    if (latestTag == null) {
      return http.Response(jsonEncode({'message': 'Not Found'}), 404);
    }
    if (statusCode != 200) return http.Response('{}', statusCode);
    return http.Response.bytes(
      utf8.encode(jsonEncode(githubRelease(latestTag!, withApk: withApk))),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });

  UpdateCheckerService service(
    SharedPreferences prefs, {
    String installed = '1.0.0',
    DateTime Function()? clock,
  }) => UpdateCheckerService(
    client: client,
    prefs: prefs,
    installedVersion: installed,
    clock: clock,
  );
}

/// Override per avviare l'app nei test senza rete né notifiche di sistema.
List<Override> updateOverrides(
  SharedPreferences prefs,
  FakeGitHub github, {
  List<String>? alerts,
}) => [
  updateCheckerServiceProvider.overrideWith(
    (ref) async => github.service(prefs),
  ),
  updateAlertProvider.overrideWithValue(
    (release) async => alerts?.add(release.tagName),
  ),
];
