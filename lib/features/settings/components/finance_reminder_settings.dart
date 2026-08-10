import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/notification_provider.dart';
import '../../../shared/providers/preference_provider.dart';

const _weekdayLabels = {
  DateTime.monday: 'Monday',
  DateTime.tuesday: 'Tuesday',
  DateTime.wednesday: 'Wednesday',
  DateTime.thursday: 'Thursday',
  DateTime.friday: 'Friday',
  DateTime.saturday: 'Saturday',
  DateTime.sunday: 'Sunday',
};

/// Weekly Finance reminder configuration (Chat 12). Persisted via
/// PreferenceRepository; actual scheduling happens through
/// NotificationScheduler -- see its doc comment for the Windows
/// limitation this inherits.
class FinanceReminderSettings extends ConsumerStatefulWidget {
  const FinanceReminderSettings({super.key});

  @override
  ConsumerState<FinanceReminderSettings> createState() =>
      _FinanceReminderSettingsState();
}

class _FinanceReminderSettingsState
    extends ConsumerState<FinanceReminderSettings> {
  Future<void> _apply() async {
    final prefs = ref.read(preferenceRepositoryProvider);
    if (prefs.getFinanceReminderEnabled()) {
      await ref
          .read(notificationSchedulerProvider)
          .scheduleWeeklyFinanceReminder();
    } else {
      await ref
          .read(notificationSchedulerProvider)
          .cancelWeeklyFinanceReminder();
    }
  }

  Future<void> _pickTime() async {
    final prefs = ref.read(preferenceRepositoryProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: prefs.getFinanceReminderHour(),
        minute: prefs.getFinanceReminderMinute(),
      ),
    );

    if (picked == null) return;

    await prefs.setFinanceReminderTime(picked.hour, picked.minute);
    setState(() {});
    await _apply();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferenceRepositoryProvider);
    final enabled = prefs.getFinanceReminderEnabled();
    final weekday = prefs.getFinanceReminderWeekday();
    final hour = prefs.getFinanceReminderHour();
    final minute = prefs.getFinanceReminderMinute();
    final timeLabel = TimeOfDay(hour: hour, minute: minute).format(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Weekly Finance reminder'),
          subtitle: const Text(
            'A gentle nudge to log spending, once a week.',
          ),
          value: enabled,
          onChanged: (value) async {
            await prefs.setFinanceReminderEnabled(value);
            setState(() {});
            await _apply();
          },
        ),
        if (enabled) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: weekday,
                  decoration: const InputDecoration(labelText: 'Day'),
                  items: _weekdayLabels.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) async {
                    if (value == null) return;
                    await prefs.setFinanceReminderWeekday(value);
                    setState(() {});
                    await _apply();
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_outlined),
                label: Text(timeLabel),
              ),
            ],
          ),
        ],
      ],
    );
  }
}