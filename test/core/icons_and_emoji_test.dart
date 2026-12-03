import 'dart:io';

import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/icon_keys.dart';
import 'package:fincouple/core/domain/macroarea.dart';
import 'package:fincouple/core/theme/app_icons.dart';
import 'package:fincouple/core/theme/phosphor_glyphs.dart';
import 'package:flutter_test/flutter_test.dart';

/// Emoji e simboli pittografici (incluse bandiere, keycap e selettore
/// di variante U+FE0F). Le frecce tipografiche (→) non sono emoji.
const _emojiPattern =
    r'[\p{Extended_Pictographic}\u{FE0F}\u{20E3}\u{1F1E6}-\u{1F1FF}]';
final _emoji = RegExp(_emojiPattern, unicode: true);

void main() {
  test('nessuna emoji nel codice dell\'app (lib/)', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_emoji.hasMatch(lines[i])) {
          offenders.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  group('Chiavi icona (avatar e obiettivi)', () {
    test('le emoji salvate dalle versioni precedenti vengono convertite', () {
      expect(IconKeys.normalizeAvatar('\u{1F338}'), IconKeys.flower);
      expect(IconKeys.normalizeAvatar('\u{1F9D4}'), IconKeys.smiley);
      expect(IconKeys.normalizeAvatar('\u{2B50}\u{FE0F}'), IconKeys.star);
      expect(IconKeys.normalizeGoal('\u{1F697}'), IconKeys.car);
      expect(IconKeys.normalizeGoal('\u{2708}\u{FE0F}'), IconKeys.airplane);
      expect(IconKeys.normalizeGoal('\u{1F6DF}'), IconKeys.lifebuoy);
    });

    test('chiavi nuove restano invariate, quelle ignote usano il fallback', () {
      expect(IconKeys.normalizeAvatar(IconKeys.cat), IconKeys.cat);
      expect(IconKeys.normalizeAvatar('sconosciuta'), IconKeys.smiley);
      expect(IconKeys.normalizeAvatar(null), IconKeys.smiley);
      expect(
        IconKeys.normalizeGoal('???', fallback: GoalKind.travel.iconKey),
        IconKeys.airplane,
      );
    });

    test('ogni opzione dei selettori ha un glifo dedicato', () {
      final avatars = {
        for (final key in IconKeys.avatarOptions) AppIcons.avatar(key),
      };
      expect(avatars, hasLength(IconKeys.avatarOptions.length));
      final goals = {
        for (final key in IconKeys.goalOptions) AppIcons.goal(key),
      };
      expect(goals, hasLength(IconKeys.goalOptions.length));
      for (final kind in GoalKind.values) {
        expect(IconKeys.goalOptions, contains(kind.iconKey));
      }
    });

    test('le icone duotone hanno il livello di riempimento', () {
      final duotone = [
        for (final m in Macroarea.values) m.icon,
        for (final t in AccountType.values) t.icon,
        for (final key in IconKeys.avatarOptions) AppIcons.avatar(key),
        for (final key in IconKeys.goalOptions) AppIcons.goal(key),
      ];
      for (final icon in duotone) {
        expect(icon.fontFamily, PhDuotone.family);
        expect(PhDuotone.secondaryOf(icon), isNotNull);
      }
      expect(PhDuotone.secondaryOf(AppIcons.add), isNull);
    });
  });
}
