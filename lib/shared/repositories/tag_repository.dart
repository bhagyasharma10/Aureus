import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class TagRepository {
  TagRepository(this._database);

  final AppDatabase _database;

  Future<List<Tag>> getAllTags() {
    return (_database.select(_database.tags)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<Tag?> findByName(String name) {
    return (_database.select(_database.tags)
          ..where((t) => t.name.equals(name)))
        .getSingleOrNull();
  }

  /// Returns the existing Tag row for [name] (case-sensitive match), or
  /// creates one using [id]. The caller supplies [id] rather than this
  /// repository generating one — repositories never generate UUIDs
  /// (that's a controller/provider responsibility) per the project's
  /// established Task/Finance repository pattern.
  Future<Tag> getOrCreate({required String id, required String name}) async {
    final existing = await findByName(name);
    if (existing != null) return existing;

    await _database.into(_database.tags).insert(
          TagsCompanion.insert(id: id, name: name, createdAt: DateTime.now()),
        );

    return (await findByName(name))!;
  }

  Future<void> deleteTag(String id) async {
    await (_database.delete(_database.tags)..where((t) => t.id.equals(id)))
        .go();

    await (_database.delete(_database.entityTags)
          ..where((et) => et.tagId.equals(id)))
        .go();
  }

  // ---------------- Entity <-> Tag links ----------------

  Future<List<Tag>> tagsForEntity({
    required String entityType,
    required String entityId,
  }) async {
    final links = await (_database.select(_database.entityTags)
          ..where((et) =>
              et.entityType.equals(entityType) & et.entityId.equals(entityId)))
        .get();

    if (links.isEmpty) return [];

    final tagIds = links.map((l) => l.tagId).toList();

    return (_database.select(_database.tags)..where((t) => t.id.isIn(tagIds)))
        .get();
  }

  Future<void> addTagToEntity({
    required String linkId,
    required String entityType,
    required String entityId,
    required String tagId,
  }) async {
    final existing = await (_database.select(_database.entityTags)
          ..where((et) =>
              et.entityType.equals(entityType) &
              et.entityId.equals(entityId) &
              et.tagId.equals(tagId)))
        .getSingleOrNull();

    if (existing != null) return;

    await _database.into(_database.entityTags).insert(
          EntityTagsCompanion.insert(
            id: linkId,
            entityType: entityType,
            entityId: entityId,
            tagId: tagId,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> removeTagFromEntity({
    required String entityType,
    required String entityId,
    required String tagId,
  }) async {
    await (_database.delete(_database.entityTags)
          ..where((et) =>
              et.entityType.equals(entityType) &
              et.entityId.equals(entityId) &
              et.tagId.equals(tagId)))
        .go();
  }
}