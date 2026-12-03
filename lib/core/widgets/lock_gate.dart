import 'dart:ui' show ImageFilter;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/app_lock.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

/// Sovrappone la schermata di sblocco biometrico quando l'app è bloccata.
class LockGate extends ConsumerWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = ref.watch(appLockProvider);
    return Stack(
      children: [
        child,
        if (locked) const Positioned.fill(child: _LockScreen()),
      ],
    );
  }
}

class _LockScreen extends ConsumerStatefulWidget {
  const _LockScreen();

  @override
  ConsumerState<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<_LockScreen> {
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref.read(appLockProvider.notifier).unlock();
    if (!mounted) return;
    if (ok) {
      await Haptics.success();
    } else {
      await Haptics.error();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          color: context.colors.surface.withValues(alpha: 0.82),
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: context.fin.heroGradient,
                          ),
                        ),
                        child: Icon(
                          AppIcons.lock,
                          size: 44,
                          color: context.colors.primary,
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scaleXY(
                        end: 1.05,
                        duration: 1400.ms,
                        curve: Curves.easeInOut,
                      ),
                  const SizedBox(height: 24),
                  Text('FinCouple è protetta', style: context.text.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    _failed
                        ? 'Autenticazione non riuscita, riprova.'
                        : 'Sblocca con la biometria del telefono.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.fin.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _busy ? null : _unlock,
                    icon: const Icon(AppIcons.fingerprint),
                    label: Text(_busy ? 'Verifica in corso…' : 'Sblocca'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
