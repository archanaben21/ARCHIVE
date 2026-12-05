
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'memories_table.dart';
import 'memory_photos_table.dart';
import 'collections_table.dart';
import 'collection_memories_table.dart';
import 'notes_table.dart';

part 'archive_database.g.dart';

@DriftDatabase(
  tables: [
    Memories,
    MemoryPhotos,
    Collections,
    CollectionMemories,
    Notes,
  ],
)
class ArchiveDatabase extends _$ArchiveDatabase {
  ArchiveDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(memoryPhotos);
          }

          if (from < 3) {
            await m.createTable(collections);
            await m.createTable(collectionMemories);
          }

          if (from < 4) {
            await m.createTable(notes);
          }
        },
      );

  // MEMORY OPERATIONS

  Future<int> insertMemory(MemoriesCompanion memory) {
    return into(memories).insert(memory);
  }

  Future<List<Memory>> getAllMemories() {
    return select(memories).get();
  }

  Future<bool> updateMemory(
    int id,
    MemoriesCompanion memory,
  ) {
    return (update(memories)..where((m) => m.id.equals(id)))
        .write(memory)
        .then((rowsUpdated) => rowsUpdated > 0);
  }

  Future<bool> deleteMemory(int id) async {
    return transaction(() async {
      await (delete(collectionMemories)
            ..where((item) => item.memoryId.equals(id)))
          .go();

      await (delete(memoryPhotos)
            ..where((photo) => photo.memoryId.equals(id)))
          .go();

      final rowsDeleted = await (delete(memories)
            ..where((memory) => memory.id.equals(id)))
          .go();

      return rowsDeleted > 0;
    });
  }

  // PHOTO OPERATIONS

  Future<int> insertPhoto({
    required int memoryId,
    required String filePath,
  }) {
    return into(memoryPhotos).insert(
      MemoryPhotosCompanion.insert(
        memoryId: memoryId,
        filePath: filePath,
      ),
    );
  }

  Future<List<MemoryPhoto>> getPhotosForMemory(int memoryId) {
    return (select(memoryPhotos)
          ..where((photo) => photo.memoryId.equals(memoryId))
          ..orderBy([
            (photo) => OrderingTerm.desc(photo.addedAt),
          ]))
        .get();
  }

  Future<bool> deletePhotoRecord(int photoId) {
    return (delete(memoryPhotos)
          ..where((photo) => photo.id.equals(photoId)))
        .go()
        .then((rowsDeleted) => rowsDeleted > 0);
  }

  // COLLECTION OPERATIONS

  Future<int> insertCollection({
    required String name,
    required String description,
  }) {
    return into(collections).insert(
      CollectionsCompanion.insert(
        name: name,
        description: description,
      ),
    );
  }

  Future<List<Collection>> getAllCollections() {
    return (select(collections)
          ..orderBy([
            (collection) =>
                OrderingTerm.desc(collection.createdAt),
          ]))
        .get();
  }

  Future<bool> updateCollection(
    int id, {
    required String name,
    required String description,
  }) {
    return (update(collections)
          ..where((collection) => collection.id.equals(id)))
        .write(
      CollectionsCompanion(
        name: Value(name),
        description: Value(description),
      ),
    ).then((rowsUpdated) => rowsUpdated > 0);
  }

  Future<bool> deleteCollection(int id) async {
    return transaction(() async {
      await (delete(collectionMemories)
            ..where((item) => item.collectionId.equals(id)))
          .go();

      final rowsDeleted = await (delete(collections)
            ..where((collection) => collection.id.equals(id)))
          .go();

      return rowsDeleted > 0;
    });
  }

  // COLLECTION-MEMORY OPERATIONS

  Future<void> addMemoryToCollection({
    required int collectionId,
    required int memoryId,
  }) async {
    await into(collectionMemories).insert(
      CollectionMemoriesCompanion.insert(
        collectionId: collectionId,
        memoryId: memoryId,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> removeMemoryFromCollection({
    required int collectionId,
    required int memoryId,
  }) async {
    await (delete(collectionMemories)
          ..where(
            (item) =>
                item.collectionId.equals(collectionId) &
                item.memoryId.equals(memoryId),
          ))
        .go();
  }

  Future<List<Memory>> getMemoriesForCollection(
    int collectionId,
  ) async {
    final query = select(memories).join([
      innerJoin(
        collectionMemories,
        collectionMemories.memoryId.equalsExp(memories.id),
      ),
    ])
      ..where(
        collectionMemories.collectionId.equals(collectionId),
      )
      ..orderBy([
        OrderingTerm.desc(memories.date),
      ]);

    final rows = await query.get();

    return rows.map((row) => row.readTable(memories)).toList();
  }

  Future<int> getCollectionMemoryCount(int collectionId) async {
    final count = countAll();

    final query = selectOnly(collectionMemories)
      ..addColumns([count])
      ..where(
        collectionMemories.collectionId.equals(collectionId),
      );

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }

  // NOTES OPERATIONS

  Future<int> insertNote({
    required String title,
    required String content,
  }) {
    return into(notes).insert(
      NotesCompanion.insert(
        title: title,
        content: content,
      ),
    );
  }

  Future<List<Note>> getAllNotes() {
    return (select(notes)
          ..orderBy([
            (note) => OrderingTerm.desc(note.updatedAt),
          ]))
        .get();
  }

  Future<bool> updateNote(
    int id, {
    required String title,
    required String content,
  }) {
    return (update(notes)..where((note) => note.id.equals(id)))
        .write(
      NotesCompanion(
        title: Value(title),
        content: Value(content),
        updatedAt: Value(DateTime.now()),
      ),
    ).then((rowsUpdated) => rowsUpdated > 0);
  }

  Future<bool> deleteNote(int id) {
    return (delete(notes)..where((note) => note.id.equals(id)))
        .go()
        .then((rowsDeleted) => rowsDeleted > 0);
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(
      p.join(directory.path, 'archive.sqlite'),
    );

    return NativeDatabase.createInBackground(file);
  });
}
