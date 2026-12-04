
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'memories_table.dart';


part 'archive_database.g.dart';

@DriftDatabase(tables: [Memories])
class ArchiveDatabase extends _$ArchiveDatabase {
  ArchiveDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<int> insertMemory(MemoriesCompanion memory) {
    return into(memories).insert(memory);
  }

  Future<List<Memory>> getAllMemories() {
    return select(memories).get();
  }

  Future<bool> deleteMemory(int id) {
    return (delete(memories)..where((m) => m.id.equals(id)))
        .go()
        .then((rowsDeleted) => rowsDeleted > 0);
  }
  Future<bool> updateMemory(int id, MemoriesCompanion memory) {
    return (update(memories)..where((m) => m.id.equals(id)))
        .write(memory)
        .then((rowsUpdated) => rowsUpdated > 0);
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
