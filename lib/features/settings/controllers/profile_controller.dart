import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../shared/providers/preference_provider.dart';

final profileControllerProvider = Provider<ProfileController>((ref) {
  return ProfileController(ref);
});

/// Profile display name + photo (Chat 11). Stored via SharedPreferences
/// through PreferenceRepository (Rule 22) -- there is no User entity in
/// this project to key a relational row against, matching the precedent
/// set by CategoryRepository and PreferenceRepository itself.
///
/// The photo file is copied into a dedicated `aureus_profile/` folder
/// under the app's documents directory (same pattern DocumentsController
/// uses for uploads) under a fixed name, so re-picking a photo simply
/// overwrites the previous one rather than accumulating orphaned files.
class ProfileController {
  ProfileController(this.ref);

  final Ref ref;

  Future<void> setDisplayName(String name) async {
    ref.read(profileNameProvider.notifier).setProfileName(name.trim());
  }

  Future<void> pickPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: false,
    );

    if (result == null || result.files.isEmpty) return;

    final picked = result.files.single;
    if (picked.path == null) {
      throw Exception('Selected image has no accessible path.');
    }

    final profileDir = await _profileDirectory();
    final extension = p.extension(picked.name).isEmpty
        ? '.png'
        : p.extension(picked.name);
    final destinationPath = p.join(profileDir.path, 'profile$extension');

    // Remove any previous photo first -- extension may differ between
    // picks (e.g. .jpg replaced by .png), which a plain overwrite of
    // the same filename wouldn't clean up.
    await _deleteExistingPhoto();

    await File(picked.path!).copy(destinationPath);

    ref
        .read(profilePhotoPathProvider.notifier)
        .setProfilePhotoPath(destinationPath);
  }

  Future<void> removePhoto() async {
    await _deleteExistingPhoto();
    ref.read(profilePhotoPathProvider.notifier).setProfilePhotoPath(null);
  }

  Future<void> _deleteExistingPhoto() async {
    final currentPath = ref.read(profilePhotoPathProvider);
    if (currentPath == null) return;

    final file = File(currentPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<Directory> _profileDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final profileDir = Directory(p.join(appDir.path, 'aureus_profile'));

    if (!await profileDir.exists()) {
      await profileDir.create(recursive: true);
    }

    return profileDir;
  }
}