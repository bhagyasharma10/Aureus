import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/preference_provider.dart';
import '../models/onboarding_step_data.dart';

/// First-run onboarding wizard (Chat 11).
///
/// Shown once, gated by a redirect in appRouterProvider that checks
/// PreferenceRepository.getHasCompletedOnboarding(). Deliberately
/// doesn't try to auto-open creation dialogs on other pages -- each
/// action button just navigates there and lets the existing page UI
/// (already built in prior chats) handle creation, keeping this wizard
/// decoupled from every module's dialog implementation.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  static const _steps = [
    OnboardingStepData(
      icon: Icons.auto_awesome_outlined,
      title: 'Welcome to Aureus',
      description:
          'Your life, organized in one calm place. Tasks, finances, '
          'academics, and documents -- all in a single workspace, '
          'fully offline.',
    ),
    OnboardingStepData(
      icon: Icons.dashboard_outlined,
      title: 'One dashboard, everything in view',
      description:
          "Aureus never buries what matters. Open it and you'll "
          'immediately see what deserves attention today.',
    ),
    OnboardingStepData(
      icon: Icons.task_alt_outlined,
      title: 'Start with a task',
      description: 'Capture something you need to get done.',
      actionLabel: 'Add my first task',
      actionPath: '/tasks',
    ),
    OnboardingStepData(
      icon: Icons.account_balance_wallet_outlined,
      title: 'Track your money',
      description: 'Add an account to start recording income and spending.',
      actionLabel: 'Add my first account',
      actionPath: '/finance',
    ),
    OnboardingStepData(
      icon: Icons.school_outlined,
      title: 'Keep your studies on track',
      description: 'Add a course to build out your academic schedule.',
      actionLabel: 'Add my first course',
      actionPath: '/academic',
    ),
  ];

  void _finish({String? redirectPath}) {
    ref.read(preferenceRepositoryProvider).setHasCompletedOnboarding(true);
    context.go(redirectPath ?? '/');
  }

  void _next() {
    if (_index == _steps.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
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
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: TextButton(
                  onPressed: () => _finish(),
                  child: const Text('Skip'),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _steps.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.12),
                          child: Icon(
                            step.icon,
                            size: 48,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          step.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          step.description,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (step.actionLabel != null) ...[
                          const SizedBox(height: AppSpacing.xl),
                          OutlinedButton(
                            onPressed: () =>
                                _finish(redirectPath: step.actionPath),
                            child: Text(step.actionLabel!),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Row(
                    children: List.generate(
                      _steps.length,
                      (dotIndex) => Container(
                        margin: const EdgeInsets.only(right: 6),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dotIndex == _index
                              ? AppColors.primary
                              : AppColors.primary.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _next,
                    child: Text(
                      _index == _steps.length - 1 ? 'Get Started' : 'Next',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}