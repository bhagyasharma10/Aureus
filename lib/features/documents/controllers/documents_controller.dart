import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/constants/activity_constants.dart';
import '../../../shared/providers/activity_provider.dart';
import '../../../shared/providers/folder_provider.dart';
import '../../../shared/providers/shared_infra_provider.dart';

final documentsControllerProvider = Provider<DocumentsController>((ref) {
  return DocumentsController(ref);
});

/// Documents OS v1 reuses the shared Attachments table rather than a
/// dedicated Document table â€” a "standalone document" is an Attachment
/// row whose entityType is DOCUMENT and whose entityId equals its own
/// id. Folders are flat (no nesting).
class DocumentsController {
  DocumentsController(this.ref);

  final Ref ref;

  final Uuid _uuid = const Uuid();

  // ---------------- Documents ----------------

  /// Opens the OS file picker, copies the chosen file into Aureus'
  /// application-documents folder, and records it as an Attachment.
  /// Files are stored under an internal UUID name until the user
  /// renames the document, at which point the file on disk is renamed
  /// to match (see [renameDocument]).
  Future<bool> pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(withData: false);

    if (result == null || result.files.isEmpty) return false;

    final picked = result.files.single;

    if (picked.path == null) {
      throw Exception('Selected file has no accessible path.');
    }

    final sourceFile = File(picked.path!);
    final documentsDir = await _documentsDirectory();

    final id = _uuid.v4();
    final extension = p.extension(picked.name);
    final destinationPath =
        p.join(documentsDir.path, '$id$extension');

    await sourceFile.copy(destinationPath);

    await ref.read(attachmentRepositoryProvider).insertAttachment(
          AttachmentsCompanion.insert(
            id: id,
            entityType: EntityTypes.document,
            entityId: id,
            fileName: picked.name,
            filePath: destinationPath,
            fileSize: Value(picked.size),
            mimeType: Value(_guessMimeType(extension)),
            createdAt: DateTime.now(),
          ),
        );

    await logActivity(
      ref,
      entityType: EntityTypes.document,
      entityId: id,
      action: ActivityActions.documentUploaded,
      message: "Document '${picked.name}' uploaded",
    );

    _refreshDocuments();

    return true;
  }

  /// Opens a document with the OS's default handler for its file type.
  Future<void> openDocument(Attachment attachment) async {
    final file = File(attachment.filePath);

    if (!await file.exists()) {
      throw Exception('This file is missing from disk and cannot be opened.');
    }

    final opened = await launchUrl(Uri.file(attachment.filePath));

    if (!opened) {
      throw Exception('No application is registered to open this file.');
    }
  }

  /// Renames both the display name and the physical file on disk.
  Future<void> renameDocument({
    required Attachment attachment,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == attachment.fileName) return;

    final documentsDir = await _documentsDirectory();
    final originalExtension = p.extension(attachment.filePath);

    final hasExtension = p.extension(trimmed).isNotEmpty;
    final baseName =
        hasExtension ? p.basenameWithoutExtension(trimmed) : trimmed;
    final extension = hasExtension ? p.extension(trimmed) : originalExtension;

    var candidatePath = p.join(documentsDir.path, '$baseName$extension');
    var suffix = 2;

    while (candidatePath != attachment.filePath &&
        await File(candidatePath).exists()) {
      candidatePath =
          p.join(documentsDir.path, '$baseName ($suffix)$extension');
      suffix++;
    }

    if (candidatePath != attachment.filePath) {
      final file = File(attachment.filePath);
      if (await file.exists()) {
        await file.rename(candidatePath);
      }
    }

    final displayName = p.basename(candidatePath);

    final updated = attachment.copyWith(
      fileName: displayName,
      filePath: candidatePath,
    );

    await ref.read(attachmentRepositoryProvider).updateAttachment(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.document,
      entityId: attachment.id,
      action: ActivityActions.documentRenamed,
      message: "Document renamed to '$displayName'",
    );

    _refreshDocuments();
  }

  Future<void> moveDocument({
    required Attachment attachment,
    required String? folderId,
  }) async {
    final updated = attachment.copyWith(folderId: Value(folderId));

    await ref.read(attachmentRepositoryProvider).updateAttachment(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.document,
      entityId: attachment.id,
      action: ActivityActions.documentMoved,
      message: "Document '${attachment.fileName}' moved",
    );

    _refreshDocuments();
  }

  Future<void> deleteDocument(Attachment attachment) async {
    await ref
        .read(attachmentRepositoryProvider)
        .deleteAttachment(attachment.id);

    try {
      final file = File(attachment.filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignored: metadata deletion already succeeded above.
    }

    await logActivity(
      ref,
      entityType: EntityTypes.document,
      entityId: attachment.id,
      action: ActivityActions.documentDeleted,
      message: "Document '${attachment.fileName}' deleted",
    );

    _refreshDocuments();
  }

  // ---------------- Folders ----------------

  Future<void> createFolder(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final id = _uuid.v4();
    final now = DateTime.now();

    await ref.read(folderRepositoryProvider).insertFolder(
          FoldersCompanion.insert(
            id: id,
            name: trimmed,
            createdAt: now,
            updatedAt: now,
          ),
        );

    await logActivity(
      ref,
      entityType: EntityTypes.folder,
      entityId: id,
      action: ActivityActions.folderCreated,
      message: "Folder '$trimmed' created",
    );

    ref.invalidate(foldersProvider);
  }

  Future<void> renameFolder({
    required Folder folder,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final updated = folder.copyWith(name: trimmed, updatedAt: DateTime.now());

    await ref.read(folderRepositoryProvider).updateFolder(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.folder,
      entityId: folder.id,
      action: ActivityActions.folderRenamed,
      message: "Folder renamed to '$trimmed'",
    );

    ref.invalidate(foldersProvider);
  }

  /// Deleting a folder never deletes the documents inside it â€” they
  /// return to "All Documents" (folderId = null).
  Future<void> deleteFolder(Folder folder) async {
    await ref.read(attachmentRepositoryProvider).clearFolder(folder.id);
    await ref.read(folderRepositoryProvider).deleteFolder(folder.id);

    await logActivity(
      ref,
      entityType: EntityTypes.folder,
      entityId: folder.id,
      action: ActivityActions.folderDeleted,
      message: "Folder '${folder.name}' deleted",
    );

    if (ref.read(selectedFolderProvider) == folder.id) {
      ref.read(selectedFolderProvider.notifier).select(null);
    }

    ref.invalidate(foldersProvider);
    _refreshDocuments();
  }

  // ---------------- Helpers ----------------

  Future<Directory> _documentsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final documentsDir = Directory(p.join(appDir.path, 'aureus_documents'));

    if (!await documentsDir.exists()) {
      await documentsDir.create(recursive: true);
    }

    return documentsDir;
  }

  String? _guessMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case '.pdf':
        return 'application/pdf';
      case '.png':
        return 'image/png';
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.doc':
      case '.docx':
        return 'application/msword';
      case '.xls':
      case '.xlsx':
        return 'application/vnd.ms-excel';
      case '.txt':
        return 'text/plain';
      default:
        return null;
    }
  }

  void _refreshDocuments() {
    ref.invalidate(standaloneDocumentsProvider);
    ref.invalidate(recentActivityProvider);
  }
}