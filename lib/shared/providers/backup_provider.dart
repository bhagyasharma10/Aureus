import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/backup_repository.dart';
import 'category_provider.dart';

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(sharedPreferencesProvider));
});