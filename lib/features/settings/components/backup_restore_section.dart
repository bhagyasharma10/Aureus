import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_spacing.dart';
import '../controllers/backup_controller.dart';

/// Full local export/import (Chat 12) -- lets a user move their entire
/// Aureus install to a new device via a single .zip file. See
/// BackupRepository's doc comment for exactly what is included, and
/// why import requires a restart rather than a live data swap.
class BackupRestoreSection extends ConsumerStatefulWidget {
  const BackupRestoreSection({super.key});

  @override
  ConsumerState<BackupRestoreSection> createState() =>
      _BackupRestoreSectionState();
}

class _BackupRestoreSectionState extends ConsumerState<BackupRestoreSection> {
  bool _exporting = false;
  bool _importing = false;

  Future<void> _export() async {
    setState(() => _exporting = true);

    try {
      final path = await ref.read(backupControllerProvider).exportBackup();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path == null ? 'Export cancelled.' : 'Backup saved to $path',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to create backup: $error')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _import() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Import Backup'),
          content: const Text(
            'This replaces your current tasks, finances, academic '
            'records, documents, and settings with the contents of the '
            'backup file. This cannot be undone.\n\n'
            'Aureus must be restarted after import for the changes to '
            'take effect.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Choose Backup File'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() => _importing = true);

    try {
      final imported =
          await ref.read(backupControllerProvider).importBackup();

      if (!mounted) return;

      if (imported) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              title: const Text('Import Complete'),
              content: const Text(
                'Your data has been restored. Please close and reopen '
                'Aureus now for the changes to take effect.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to import backup: $error')),
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: _exporting ? null : _export,
              icon: _exporting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file_outlined),
              label: const Text('Export Backup'),
            ),
            OutlinedButton.icon(
              onPressed: _importing ? null : _import,
              icon: _importing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined),
              label: const Text('Import Backup'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Export creates a single file with everything Aureus stores '
          'locally. Use it to move to a new device.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}