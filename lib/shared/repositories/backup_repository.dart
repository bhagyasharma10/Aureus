import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Full local export/import for moving an Aureus install to a new
/// device (Chat 12).
///
/// The backup archive contains:
/// - aureus.sqlite -- the entire Drift database (Tasks, Finance,
///   Academic, shared infrastructure -- everything).
/// - aureus_documents/ -- every uploaded Document OS file.
/// - aureus_profile/ -- the profile photo, if one is set.
/// - preferences.json -- every `pref_`-prefixed SharedPreferences key
///   (Settings, onboarding flag, Profile name) plus the Finance
///   category list.
///
/// NOT included: nothing else exists to include -- Aureus has no
/// other persistence layer.
///
/// Import overwrites in place and requires an app restart (see
/// BackupRestoreSection) rather than attempting a live swap of the
/// running Drift connection -- safer, and consistent with this
/// project's "don't oversell what a feature actually does" precedent
/// from the Chat 11 splash screen.
class BackupRepository {
  BackupRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _dbFileName = 'aureus.sqlite';
  static const _documentsDirName = 'aureus_documents';
  static const _profileDirName = 'aureus_profile';
  static const _preferencesFileName = 'preferences.json';

  static const _exportedPreferenceKeys = ['finance_categories'];

  bool _isExportedPreferenceKey(String key) {
    return key.startsWith('pref_') || _exportedPreferenceKeys.contains(key);
  }

  Future<Uint8List> createBackupArchive() async {
    final appDir = await getApplicationDocumentsDirectory();
    final archive = Archive();

    final dbFile = File(p.join(appDir.path, _dbFileName));
    if (await dbFile.exists()) {
      final bytes = await dbFile.readAsBytes();
      archive.addFile(ArchiveFile(_dbFileName, bytes.length, bytes));
    }

    await _addDirectory(
      archive,
      Directory(p.join(appDir.path, _documentsDirName)),
      _documentsDirName,
    );
    await _addDirectory(
      archive,
      Directory(p.join(appDir.path, _profileDirName)),
      _profileDirName,
    );

    final prefsMap = <String, dynamic>{};
    for (final key in _prefs.getKeys()) {
      if (_isExportedPreferenceKey(key)) {
        prefsMap[key] = _prefs.get(key);
      }
    }
    final prefsBytes = utf8.encode(jsonEncode(prefsMap));
    archive.addFile(
      ArchiveFile(_preferencesFileName, prefsBytes.length, prefsBytes),
    );

    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded!);
  }

  Future<void> _addDirectory(
    Archive archive,
    Directory dir,
    String archivePrefix,
  ) async {
    if (!await dir.exists()) return;

    await for (final entity in dir.list(recursive: true)) {
      if (entity is! File) continue;

      final relativePath = p.relative(entity.path, from: dir.path);
      final bytes = await entity.readAsBytes();
      archive.addFile(
        ArchiveFile('$archivePrefix/$relativePath', bytes.length, bytes),
      );
    }
  }

  Future<void> restoreBackupArchive(Uint8List zipBytes) async {
    final appDir = await getApplicationDocumentsDirectory();
    final archive = ZipDecoder().decodeBytes(zipBytes);

    if (archive.findFile(_dbFileName) == null) {
      throw Exception(
        'This file does not look like an Aureus backup '
        '(missing $_dbFileName).',
      );
    }

    for (final file in archive) {
      if (!file.isFile) continue;

      final content = file.content as List<int>;

      if (file.name == _preferencesFileName) {
        final data =
            jsonDecode(utf8.decode(content)) as Map<String, dynamic>;
        for (final entry in data.entries) {
          await _restorePreference(entry.key, entry.value);
        }
        continue;
      }

      final outFile = File(p.join(appDir.path, file.name));
      await outFile.create(recursive: true);
      await outFile.writeAsBytes(content);
    }
  }

  Future<void> _restorePreference(String key, dynamic value) async {
    if (value is bool) {
      await _prefs.setBool(key, value);
    } else if (value is int) {
      await _prefs.setInt(key, value);
    } else if (value is double) {
      await _prefs.setDouble(key, value);
    } else if (value is String) {
      await _prefs.setString(key, value);
    } else if (value is List) {
      await _prefs.setStringList(
        key,
        value.map((e) => e.toString()).toList(),
      );
    }
  }
}