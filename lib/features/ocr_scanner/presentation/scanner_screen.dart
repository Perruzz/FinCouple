import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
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
    setState(() => _processing = true);
    try {
      final result = await OcrService.instance.scan(
        source,
        toolbarColor: colors.surface,
        onToolbar: colors.onSurface,
        accent: colors.primary,
      );
      if (!mounted) return;
      setState(() => _processing = false);
      if (result == null) return;
      await Haptics.success();
      if (mounted) context.pushReplacement('/scanner/review', extra: result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _processing = false);
      showSnack(context, 'Scansione non riuscita: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scansiona scontrino'),
        actions: [
          IconButton(
            tooltip: 'Archivio',
            onPressed: () => context.push('/receipts'),
            icon: const Icon(Icons.inventory_2_rounded),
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
              const Text('🧾', style: TextStyle(fontSize: 92)),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.topCenter,
                  child:
                      Container(
                            height: 3,
                            margin: const EdgeInsets.symmetric(horizontal: 60),
                            color: context.colors.primary,
                          )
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
          'Totale, data, esercente e macroarea in un attimo',
          style: context.text.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Il riconoscimento del testo avviene interamente sul telefono con Google ML Kit: gratuito e privato. Potrai sempre correggere i dati prima di salvare.',
          style: context.text.bodyMedium?.copyWith(
            color: context.fin.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        AppCard(
          onTap: () => onScan(ImageSource.camera),
          child: Row(
            children: [
              Icon(
                Icons.photo_camera_rounded,
                size: 30,
                color: context.colors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Scatta una foto', style: context.text.titleSmall),
                    Text(
                      'Appoggia lo scontrino su una superficie scura e ben illuminata',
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
              Icon(
                Icons.photo_library_rounded,
                size: 30,
                color: context.colors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scegli dalla galleria',
                      style: context.text.titleSmall,
                    ),
                    Text(
                      'Anche screenshot di fatture e ricevute online',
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 64))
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
          Text('Leggo lo scontrino…', style: context.text.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Estraggo totale, data ed esercente',
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}
