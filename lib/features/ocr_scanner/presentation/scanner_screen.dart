import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/services/app_lock.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/sheets.dart';
import '../data/ocr_service.dart';

/// Scanner scontrini: scatto o galleria → ritaglio → OCR on-device.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _processing = false;

  Future<void> _scan(ImageSource source) async {
    await Haptics.light();
    if (!mounted) return;
    final colors = context.colors;
    final lock = ProviderScope.containerOf(context).read(appLockProvider.notifier);
    setState(() => _processing = true);
    try {
      // Fotocamera, galleria e ritaglio mettono l'app in pausa: al ritorno
      // non deve scattare il blocco biometrico.
      final result = await lock.suspendWhile(
        () => OcrService.instance.scan(
          source,
          toolbarColor: colors.surface,
          onToolbar: colors.onSurface,
          accent: colors.primary,
        ),
      );
      if (!mounted) return;
      setState(() => _processing = false);
      if (result == null) return;
      await Haptics.success();
      if (mounted) context.pushReplacement('/scanner/review', extra: result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _processing = false);
      showSnack(context, context.l10n.scanFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.txScanReceipt),
        actions: [
          IconButton(
            tooltip: context.l10n.scanArchive,
            onPressed: () => context.push('/receipts'),
            icon: const AppIcon(AppIcons.duoArchive, size: 22),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _processing ? const _Processing() : _Choice(onScan: _scan),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.onScan});

  final ValueChanged<ImageSource> onScan;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scanLine = Container(
      height: 3,
      margin: const EdgeInsets.symmetric(horizontal: 60),
      color: context.colors.primary,
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          height: 210,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: context.fin.heroGradient),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const IconBadge(icon: AppIcons.duoReceipt, size: 108, radius: 30),
              if (!reduceMotion)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: scanLine
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .moveY(
                          begin: 30,
                          end: 170,
                          duration: 1600.ms,
                          curve: Curves.easeInOut,
                        ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          context.l10n.scanHeadline,
          style: context.text.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.scanPrivacy,
          style: context.text.bodyMedium?.copyWith(
            color: context.fin.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        AppCard(
          onTap: () => onScan(ImageSource.camera),
          child: Row(
            children: [
              const IconBadge(icon: AppIcons.duoCamera, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.scanTakePhoto,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      context.l10n.scanTakePhotoHint,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          onTap: () => onScan(ImageSource.gallery),
          child: Row(
            children: [
              const IconBadge(icon: AppIcons.duoGallery, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.scanGallery,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      context.l10n.scanGalleryHint,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Processing extends StatelessWidget {
  const _Processing();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    const badge = IconBadge(icon: AppIcons.duoSearch, size: 84, radius: 24);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (reduceMotion)
            badge
          else
            badge
                .animate(onPlay: (c) => c.repeat())
                .rotate(
                  begin: -0.03,
                  end: 0.03,
                  duration: 500.ms,
                  curve: Curves.easeInOut,
                )
                .then()
                .rotate(begin: 0.03, end: -0.03, duration: 500.ms),
          const SizedBox(height: 16),
          Text(context.l10n.scanReading, style: context.text.titleMedium),
          const SizedBox(height: 6),
          Text(
            context.l10n.scanReadingHint,
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}
