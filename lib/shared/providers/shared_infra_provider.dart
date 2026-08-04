import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../repositories/attachment_repository.dart';
import '../repositories/note_repository.dart';
import '../repositories/tag_repository.dart';

const _uuid = Uuid();

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  return TagRepository(ref.watch(databaseProvider));
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository(ref.watch(databaseProvider));
});

final attachmentRepositoryProvider = Provider<AttachmentRepository>((ref) {
  return AttachmentRepository(ref.watch(databaseProvider));
});

/// All tags in the system, alphabetical â€” feeds TagSelector's
/// autocomplete/creation UI.
final allTagsProvider = FutureProvider<List<Tag>>((ref) {
  return ref.watch(tagRepositoryProvider).getAllTags();
});

/// Tags currently attached to one entity.
final entityTagsProvider = FutureProvider.family<List<Tag>,
    ({String entityType, String entityId})>((ref, key) {
  return ref.watch(tagRepositoryProvider).tagsForEntity(
        entityType: key.entityType,
        entityId: key.entityId,
      );
});

/// Notes attached to one entity, newest first.
final entityNotesProvider = FutureProvider.family<List<Note>,
    ({String entityType, String entityId})>((ref, key) {
  return ref.watch(noteRepositoryProvider).notesForEntity(
        entityType: key.entityType,
        entityId: key.entityId,
      );
});

/// Attachments referencing one entity, newest first.
final entityAttachmentsProvider = FutureProvider.family<List<Attachment>,
    ({String entityType, String entityId})>((ref, key) {
  return ref.watch(attachmentRepositoryProvider).attachmentsForEntity(
        entityType: key.entityType,
        entityId: key.entityId,
      );
});

/// Standalone documents managed by Documents OS, newest first.
final standaloneDocumentsProvider = FutureProvider<List<Attachment>>((ref) {
  return ref.watch(attachmentRepositoryProvider).getStandaloneDocuments();
});

/// Coordinates Tag/Note writes so widgets never touch a repository
/// directly (Rule 2) and every write invalidates the correct
/// family-provider key.
class SharedInfraController {
  SharedInfraController(this.ref);

  final Ref ref;

  Future<void> addTag({
    required String entityType,
    required String entityId,
    required String tagName,
  }) async {
    final trimmed = tagName.trim();
    if (trimmed.isEmpty) return;

    final tagRepo = ref.read(tagRepositoryProvider);

    final tag = await tagRepo.getOrCreate(id: _uuid.v4(), name: trimmed);

    await tagRepo.addTagToEntity(
      linkId: _uuid.v4(),
      entityType: entityType,
      entityId: entityId,
      tagId: tag.id,
    );

    ref.invalidate(allTagsProvider);
    ref.invalidate(
      entityTagsProvider((entityType: entityType, entityId: entityId)),
    );
  }

  Future<void> removeTag({
    required String entityType,
    required String entityId,
    required String tagId,
  }) async {
    await ref.read(tagRepositoryProvider).removeTagFromEntity(
          entityType: entityType,
          entityId: entityId,
          tagId: tagId,
        );

    ref.invalidate(
      entityTagsProvider((entityType: entityType, entityId: entityId)),
    );
  }

  Future<void> addNote({
    required String entityType,
    required String entityId,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();

    await ref.read(noteRepositoryProvider).insertNote(
          NotesCompanion.insert(
            id: _uuid.v4(),
            content: trimmed,
            entityType: entityType,
            entityId: entityId,
            createdAt: now,
            updatedAt: now,
          ),
        );

    ref.invalidate(
      entityNotesProvider((entityType: entityType, entityId: entityId)),
    );
  }

  Future<void> deleteNote({
    required String entityType,
    required String entityId,
    required String noteId,
  }) async {
    await ref.read(noteRepositoryProvider).deleteNote(noteId);

    ref.invalidate(
      entityNotesProvider((entityType: entityType, entityId: entityId)),
    );
  }
}

final sharedInfraControllerProvider = Provider<SharedInfraController>((ref) {
  return SharedInfraController(ref);
});