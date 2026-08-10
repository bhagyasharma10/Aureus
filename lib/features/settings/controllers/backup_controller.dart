import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/backup_provider.dart';

final backupControllerProvider = Provider<BackupController>((ref) {
  return BackupController(ref);
});

/// Coordinates the Export/Import UI flow around BackupRepository. File
/// selection (save/open dialogs) lives here, keeping BackupRepository
/// free of UI-adjacent concerns -- it only knows how to build/read the
/// archive bytes.
class BackupController {
  BackupController(this.ref);

  final Ref ref;

  Future<String?> exportBackup() async {
    final bytes =
        await ref.read(backupRepositoryProvider).createBackupArchive();

    final timestamp =
        DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;

    return FilePicker.platform.saveFile(
      dialogTitle: 'Save Aureus Backup',
      fileName: 'aureus_backup_$timestamp.zip',
      bytes: bytes,
    );
  }

  /// Returns true if a file was selected and successfully restored.
  Future<bool> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return false;

    final bytes = result.files.single.bytes;
    if (bytes == null) {
      throw Exception('Unable to read the selected backup file.');
    }

    await ref.read(backupRepositoryProvider).restoreBackupArchive(bytes);
    return true;
  }
}