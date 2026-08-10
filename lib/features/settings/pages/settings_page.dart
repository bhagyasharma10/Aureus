import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../core/theme/theme/theme_provider.dart';
import '../../../shared/providers/notification_provider.dart';
import '../../../shared/providers/preference_provider.dart';
import '../../../shared/utils/compact_layout.dart';
import '../../dashboard/widgets/aureus_header.dart';
import '../components/backup_restore_section.dart';
import '../components/finance_reminder_settings.dart';
import '../components/landing_page_selector.dart';
import '../components/profile_section.dart';
import '../components/settings_section.dart';
import '../components/theme_mode_selector.dart';
import '../components/toggle_setting_tile.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _requestingPermission = false;

  Future<void> _requestNotificationPermission() async {
    setState(() => _requestingPermission = true);

    final granted =
        await ref.read(notificationServiceProvider).requestPermission();

    if (!mounted) return;

    setState(() => _requestingPermission = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Notifications enabled.'
              : 'Notifications were not enabled. Reminders will not '
                  'appear until this is allowed in your device settings.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final landingPage = ref.watch(defaultLandingPageProvider);
    final reducedMotion = ref.watch(reducedMotionProvider);
    final compactMode = ref.watch(compactModeProvider);

    return Scaffold(
      appBar: const AureusHeader(title: 'Settings'),
      body: SingleChildScrollView(
        padding: pagePadding(compact: compactMode),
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
                  subtitle:
                      'Turns off page transition and splash animations.',
                  value: reducedMotion,
                  onChanged: (value) => ref
                      .read(reducedMotionProvider.notifier)
                      .setReducedMotion(value),
                ),
                ToggleSettingTile(
                  title: 'Compact mode',
                  subtitle: 'Reduces spacing throughout Aureus.',
                  value: compactMode,
                  onChanged: (value) => ref
                      .read(compactModeProvider.notifier)
                      .setCompactMode(value),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SettingsSection(
              title: 'Notifications',
              description:
                  'Due-date reminders for Tasks and Academic events, and '
                  'the weekly Finance reminder below. Notifications '
                  'currently work on Android only -- Windows has no '
                  'system support for this yet.',
              children: [
                OutlinedButton.icon(
                  onPressed: _requestingPermission
                      ? null
                      : _requestNotificationPermission,
                  icon: _requestingPermission
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.notifications_outlined),
                  label: const Text('Enable Notifications'),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                const FinanceReminderSettings(),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const SettingsSection(
              title: 'Backup & Restore',
              description:
                  'Move your data to a new device, or keep a local copy.',
              children: [BackupRestoreSection()],
            ),
          ],
        ),
      ),
    );
  }
}