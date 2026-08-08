import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/navigation_targets.dart';
import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_radius.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/preference_provider.dart';

/// First-run/every-run splash (Chat 11).
///
/// A branding + pacing moment, not a data-loading gate -- see the
/// master plan handoff note for why: SharedPreferences finishes loading
/// before runApp() even starts, so there's no real async work to cover
/// by the time this widget builds. Respects Reduced Motion by skipping
/// the fade/scale entrance and using a shorter hold.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final bool _reducedMotion;

  @override
  void initState() {
    super.initState();

    _reducedMotion = ref.read(reducedMotionProvider);

    _controller = AnimationController(
      vsync: this,
      duration: _reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 500),
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.92, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
    _scheduleNavigation();
  }

  Future<void> _scheduleNavigation() async {
    final holdDuration = _reducedMotion
        ? const Duration(milliseconds: 350)
        : const Duration(milliseconds: 900);

    await Future.delayed(holdDuration);
    if (!mounted) return;

    final prefs = ref.read(preferenceRepositoryProvider);
    final target = prefs.getHasCompletedOnboarding()
        ? resolvePostOnboardingLocation(prefs)
        : '/onboarding';

    context.go(target);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: AppRadius.card,
                  child: Image.asset(
                    'assets/icons/app_icon.png',
                    width: 96,
                    height: 96,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: AppRadius.card,
                      ),
                      child: const Icon(
                        Icons.auto_awesome_outlined,
                        size: 48,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Aureus',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}