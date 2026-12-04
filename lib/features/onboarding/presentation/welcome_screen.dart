import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../settings/presentation/language_settings_screen.dart';

/// Benvenuto con tre slide animate sui pilastri dell'app.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slideCount = 3;

  List<(IconData, String, String)> _slides(AppLocalizations l10n) => [
    (AppIcons.duoUsers, l10n.welcomeSlide1Title, l10n.welcomeSlide1Body),
    (AppIcons.duoTarget, l10n.welcomeSlide2Title, l10n.welcomeSlide2Body),
    (AppIcons.duoReceipt, l10n.welcomeSlide3Title, l10n.welcomeSlide3Body),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    Haptics.light();
    if (_page < _slideCount - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go('/onboarding/mode');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slides = _slides(l10n);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              context.fin.heroGradient.first,
              context.colors.surfaceContainerLowest,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => showLanguagePicker(context),
                    icon: const Icon(AppIcons.language, size: 18),
                    label: Text(nativeLanguageName(L10n.locale)),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => context.go('/onboarding/mode'),
                    child: Text(l10n.welcomeSkip),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: slides.length,
                  onPageChanged: (p) => setState(() => _page = p),
                  itemBuilder: (context, i) {
                    final (icon, title, body) = slides[i];
                    final reduceMotion = MediaQuery.disableAnimationsOf(
                      context,
                    );
                    final emblem = Container(
                      width: 164,
                      height: 164,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colors.surface.withValues(alpha: 0.7),
                        boxShadow: [
                          BoxShadow(
                            color: context.fin.cardShadow,
                            blurRadius: 40,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(
                        icon,
                        size: 82,
                        color: BadgeTint.foreground(
                          context,
                          context.colors.primary,
                        ),
                        secondaryColor: context.colors.primary,
                        secondaryOpacity: 0.45,
                      ),
                    );
                    final heading = Text(
                      title,
                      style: context.text.headlineMedium,
                      textAlign: TextAlign.center,
                    );
                    final description = Text(
                      body,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.fin.textSecondary,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    );
                    return LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 16,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight - 32).clamp(
                              0.0,
                              double.infinity,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (reduceMotion)
                                emblem
                              else
                                emblem
                                    .animate(key: ValueKey(i))
                                    .scale(
                                      begin: const Offset(0.7, 0.7),
                                      duration: 600.ms,
                                      curve: Curves.easeOutBack,
                                    )
                                    .then()
                                    .shimmer(
                                      duration: 1200.ms,
                                      color: Colors.white24,
                                    ),
                              const SizedBox(height: 32),
                              if (reduceMotion)
                                heading
                              else
                                heading
                                    .animate(key: ValueKey('t$i'))
                                    .fadeIn(delay: 120.ms)
                                    .slideY(begin: 0.2, end: 0),
                              const SizedBox(height: 14),
                              if (reduceMotion)
                                description
                              else
                                description
                                    .animate(key: ValueKey('b$i'))
                                    .fadeIn(delay: 220.ms),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? context.colors.primary
                            : context.colors.outline,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(
                      _page == slides.length - 1
                          ? l10n.welcomeStart
                          : l10n.commonNext,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
