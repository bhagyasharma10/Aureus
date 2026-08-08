import 'package:flutter/material.dart';

class OnboardingStepData {
  const OnboardingStepData({
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.actionPath,
  });

  final IconData icon;
  final String title;
  final String description;

  /// If set, shows a secondary button that jumps straight to that
  /// feature page once onboarding finishes -- the "guided setup"
  /// pattern from the frozen Dashboard spec's Empty Dashboard behaviour.
  final String? actionLabel;
  final String? actionPath;
}