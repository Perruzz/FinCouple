import 'dart:ui' show ImageFilter;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/app_lock.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

/// Sovrappone la schermata di sblocco biometrico quando l'app è bloccata e
/// una copertura sfocata quando non è in primo piano (anteprima nel
/// selettore delle app recenti).
class LockGate extends ConsumerWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockProvider);
    final obscured = lock.locked || lock.covered;
    return PopScope(
      canPop: !lock.locked,
      child: Stack(
        children: [
          ExcludeSemantics(
            excluding: obscured,
            child: AbsorbPointer(
              absorbing: obscured,
              child: FocusScope(
                canRequestFocus: !obscured,
                child: child,
              ),
            ),
          ),
          if (lock.locked)
            const Positioned.fill(child: _LockScreen())
          else if (lock.covered)
            const Positioned.fill(child: _PrivacyCover()),
        ],
      ),
    );
  }
}

/// Copertura senza interazioni: nasconde i dati finché l'app torna attiva.
class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: ColoredBox(
        color: context.colors.surface.withValues(alpha: 0.98),
        child: Center(
          child: Icon(AppIcons.lock, size: 48, color: context.colors.primary),
        ),
      ),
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
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final badge = Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: context.fin.heroGradient),
      ),
      child: Icon(AppIcons.lock, size: 44, color: context.colors.primary),
    );
    return Material(
      color: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          color: context.colors.surface.withValues(alpha: 0.96),
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reducedMotion)
                    badge
                  else
                    badge
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scaleXY(
                          end: 1.05,
                          duration: 1400.ms,
                          curve: Curves.easeInOut,
                        ),
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.lockTitle,
                    style: context.text.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      _failed
                          ? context.l10n.lockFailed
                          : context.l10n.lockPrompt,
                      textAlign: TextAlign.center,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.fin.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _busy ? null : _unlock,
                    icon: const Icon(AppIcons.fingerprint),
                    label: Text(
                      _busy ? context.l10n.lockVerifying : context.l10n.lockUnlock,
                    ),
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
