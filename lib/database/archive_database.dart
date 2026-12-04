
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'memories_table.dart';
import 'memory_photos_table.dart';

part 'archive_database.g.dart';

@DriftDatabase(tables: [Memories, MemoryPhotos])
class ArchiveDatabase extends _$ArchiveDatabase {
  ArchiveDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(memoryPhotos);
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
          ..orderBy([(photo) => OrderingTerm.desc(photo.addedAt)]))
        .get();
  }

  Future<bool> deletePhotoRecord(int photoId) {
    return (delete(memoryPhotos)
          ..where((photo) => photo.id.equals(photoId)))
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
