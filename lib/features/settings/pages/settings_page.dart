import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../core/theme/theme/theme_provider.dart';
import '../../../shared/providers/preference_provider.dart';
import '../components/landing_page_selector.dart';
import '../components/profile_section.dart';
import '../components/settings_section.dart';
import '../components/theme_mode_selector.dart';
import '../components/toggle_setting_tile.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final landingPage = ref.watch(defaultLandingPageProvider);
    final reducedMotion = ref.watch(reducedMotionProvider);
    final compactMode = ref.watch(compactModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SettingsSection(
              title: 'Profile',
              description: 'Your name and photo, shown within Aureus only.',
              children: [ProfileSection()],
            ),
            const SizedBox(height: AppSpacing.xl),
            SettingsSection(
              title: 'Appearance',
              description: 'Choose how Aureus looks on this device.',
              children: [
                ThemeModeSelector(
                  value: themeMode,
                  onChanged: (mode) =>
                      ref.read(themeModeProvider.notifier).setThemeMode(mode),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SettingsSection(
              title: 'Navigation',
              description:
                  'Choose which page opens when Aureus starts. Takes '
                  'effect the next time you open the app.',
              children: [
                LandingPageSelector(
                  value: landingPage,
                  onChanged: (path) => ref
                      .read(defaultLandingPageProvider.notifier)
                      .setDefaultLandingPage(path),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SettingsSection(
              title: 'Accessibility',
              description:
                  'These preferences are saved and restored every time '
                  'you open Aureus.',
              children: [
                ToggleSettingTile(
                  title: 'Reduced motion',
                  subtitle: 'Turns off page transition animations.',
                  value: reducedMotion,
                  onChanged: (value) => ref
                      .read(reducedMotionProvider.notifier)
                      .setReducedMotion(value),
                ),
                ToggleSettingTile(
                  title: 'Compact mode',
                  subtitle:
                      'Saved for a future update -- layouts do not use '
                      'this setting yet.',
                  value: compactMode,
                  onChanged: (value) => ref
                      .read(compactModeProvider.notifier)
                      .setCompactMode(value),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}