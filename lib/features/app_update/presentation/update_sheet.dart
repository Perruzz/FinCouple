import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/bouncy_tap.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/sheets.dart';
import '../application/update_providers.dart';
import '../domain/app_release.dart';

/// Bottom sheet "Nuova versione disponibile": numero di versione, note di
/// rilascio (dal campo `body` della release GitHub) e download.
Future<void> showUpdateSheet(
  BuildContext context, {
  required AppRelease release,
  required String installedLabel,
}) {
  return showAppSheet<void>(
    context,
    builder: (context) =>
        _UpdateSheet(release: release, installedLabel: installedLabel),
  );
}

class _UpdateSheet extends StatelessWidget {
  const _UpdateSheet({required this.release, required this.installedLabel});

  final AppRelease release;
  final String installedLabel;

  Future<void> _download(BuildContext context) async {
    await Haptics.medium();
    final url = Uri.parse(release.downloadUrl(android: isAndroid));
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!context.mounted) return;
    if (opened) {
      Navigator.of(context).pop();
    } else {
      showSnack(
        context,
        'Impossibile aprire il browser: visita ${release.htmlUrl}',
        icon: AppIcons.warning,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final published = release.publishedAt?.toLocal();
    final directApk = isAndroid && release.apkUrl != null;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Row(
              children: [
                const IconBadge(icon: AppIcons.duoRocket, size: 52)
                    .animate()
                    .scale(
                      begin: const Offset(0.6, 0.6),
                      duration: 500.ms,
                      curve: Curves.easeOutBack,
                    )
                    .then()
                    .moveY(begin: 0, end: -3, duration: 400.ms)
                    .then()
                    .moveY(begin: -3, end: 0, duration: 400.ms),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nuova versione disponibile',
                        style: context.text.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusPill(
                            installedLabel,
                            color: context.fin.textSecondary,
                          ),
                          Icon(
                            AppIcons.forward,
                            size: 14,
                            color: context.fin.textSecondary,
                          ),
                          StatusPill(
                            release.label,
                            color: context.colors.primary,
                            icon: AppIcons.duoSparkle,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (published != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Text(
                'Pubblicata il ${Dates.dayYear(published)} · ${release.name}',
                style: context.text.bodySmall,
              ),
            ),
          const SizedBox(height: 14),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.42,
              ),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: context.fin.surfaceMuted,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ReleaseNotes(markdown: release.notes),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: BouncyTap(
              pressedScale: 0.97,
              child: FilledButton.icon(
                onPressed: () => _download(context),
                icon: const Icon(AppIcons.download),
                label: const Text('Scarica aggiornamento su GitHub'),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
            child: Text(
              directApk
                  ? 'Scarica l\'APK e aprilo per installare sopra la versione attuale: i dati restano sul telefono.'
                  : 'Si apre la pagina della release su GitHub con le istruzioni di installazione.',
              style: context.text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Più tardi'),
          ),
        ],
      ),
    );
  }
}

/// Rendering leggero del Markdown delle note di rilascio GitHub: titoli,
/// elenchi puntati, grassetto e codice in linea (senza dipendenze).
class ReleaseNotes extends StatelessWidget {
  const ReleaseNotes({super.key, required this.markdown});

  final String markdown;

  static final _heading = RegExp(r'^(#{1,6})\s+(.*)$');
  static final _bullet = RegExp(r'^\s*[-*+]\s+(.*)$');
  static final _numbered = RegExp(r'^\s*(\d+)[.)]\s+(.*)$');
  static final _inline = RegExp(r'\*\*(.+?)\*\*|__(.+?)__|`([^`]+)`');
  static final _link = RegExp(r'\[([^\]]+)\]\([^)]+\)');

  @override
  Widget build(BuildContext context) {
    final text = markdown.trim();
    if (text.isEmpty) {
      return Text(
        'Nessuna nota di rilascio per questa versione.',
        style: context.text.bodyMedium?.copyWith(
          color: context.fin.textSecondary,
        ),
      );
    }
    final children = <Widget>[];
    for (final raw in text.split('\n')) {
      final line = raw.replaceAll(_link, r'$1').trimRight();
      if (line.trim().isEmpty) {
        if (children.isNotEmpty) children.add(const SizedBox(height: 6));
        continue;
      }
      final heading = _heading.firstMatch(line);
      if (heading != null) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Text.rich(
              _spans(context, heading.group(2)!),
              style: heading.group(1)!.length <= 2
                  ? context.text.titleMedium
                  : context.text.titleSmall,
            ),
          ),
        );
        continue;
      }
      final bullet = _bullet.firstMatch(line);
      final numbered = _numbered.firstMatch(line);
      if (bullet != null || numbered != null) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: numbered != null
                      ? Text(
                          '${numbered.group(1)}.',
                          style: context.text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.colors.primary,
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: LegendDot(
                            color: context.colors.primary,
                            size: 7,
                          ),
                        ),
                ),
                Expanded(
                  child: Text.rich(
                    _spans(context, bullet?.group(1) ?? numbered!.group(2)!),
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text.rich(
            _spans(context, line),
            style: context.text.bodyMedium,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  TextSpan _spans(BuildContext context, String text) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _inline.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      final bold = m.group(1) ?? m.group(2);
      if (bold != null) {
        spans.add(
          TextSpan(
            text: bold,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: m.group(3),
            style: TextStyle(
              fontFamily: 'monospace',
              backgroundColor: context.colors.surface,
            ),
          ),
        );
      }
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return TextSpan(children: spans);
  }
}
