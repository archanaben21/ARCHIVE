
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
import 'places_table.dart';
import 'place_photos_table.dart';
import 'interests_table.dart';

part 'archive_database.g.dart';

@DriftDatabase(
  tables: [
    Memories,
    MemoryPhotos,
    Collections,
    CollectionMemories,
    Notes,
    Places,
    PlacePhotos,
    Interests,
  ],
)
class ArchiveDatabase extends _$ArchiveDatabase {
  ArchiveDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 9;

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

          if (from < 5) {
            await m.createTable(places);
          }

          if (from < 6) {
            await m.createTable(placePhotos);
          }

          if (from < 7) {
            await m.addColumn(memories, memories.placeId);
          }

          if (from < 8) {
            await m.createTable(interests);
          }

          if (from < 9) {
            await m.addColumn(memoryPhotos, memoryPhotos.isCover);
          }
        },
      );

  // SEARCH OPERATIONS

  Future<List<Memory>> searchMemories(String query) {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return Future.value([]);
    }

    final searchTerm = '%$trimmedQuery%';

    return (select(memories)
          ..where(
            (memory) =>
                memory.title.like(searchTerm) |
                memory.description.like(searchTerm),
          )
          ..orderBy([
            (memory) => OrderingTerm.desc(memory.date),
          ]))
        .get();
  }

  Future<List<Note>> searchNotes(String query) {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return Future.value([]);
    }

    final searchTerm = '%$trimmedQuery%';

    return (select(notes)
          ..where(
            (note) =>
                note.title.like(searchTerm) |
                note.content.like(searchTerm),
          )
          ..orderBy([
            (note) => OrderingTerm.desc(note.updatedAt),
          ]))
        .get();
  }

  Future<List<Place>> searchPlaces(String query) {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return Future.value([]);
    }

    final searchTerm = '%$trimmedQuery%';

    return (select(places)
          ..where(
            (place) =>
                place.name.like(searchTerm) |
                place.description.like(searchTerm) |
                place.address.like(searchTerm),
          )
          ..orderBy([
            (place) => OrderingTerm.desc(place.createdAt),
          ]))
        .get();
  }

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

  // MEMORIES LINKED TO A PLACE

  Future<List<Memory>> getMemoriesForPlace(int placeId) {
    return (select(memories)
          ..where((memory) => memory.placeId.equals(placeId))
          ..orderBy([
            (memory) => OrderingTerm.desc(memory.date),
          ]))
        .get();
  }

  // MEMORY PHOTO OPERATIONS

  Future<int> insertPhoto({
    required int memoryId,
    required String filePath,
    bool isCover = false,
  }) async {
    return transaction(() async {
      if (isCover) {
        await (update(memoryPhotos)
              ..where((photo) => photo.memoryId.equals(memoryId)))
            .write(
          const MemoryPhotosCompanion(
            isCover: Value(false),
          ),
        );
      }

      return into(memoryPhotos).insert(
        MemoryPhotosCompanion.insert(
          memoryId: memoryId,
          filePath: filePath,
          isCover: Value(isCover),
        ),
      );
    });
  }

  Future<List<MemoryPhoto>> getPhotosForMemory(int memoryId) {
    return (select(memoryPhotos)
          ..where((photo) => photo.memoryId.equals(memoryId))
          ..orderBy([
            (photo) => OrderingTerm.desc(photo.addedAt),
          ]))
        .get();
  }

  Future<MemoryPhoto?> getCoverPhotoForMemory(int memoryId) {
    return (select(memoryPhotos)
          ..where(
            (photo) =>
                photo.memoryId.equals(memoryId) &
                photo.isCover.equals(true),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  Future<bool> setMemoryCoverPhoto({
    required int memoryId,
    required int photoId,
  }) async {
    return transaction(() async {
      final selectedPhoto = await (select(memoryPhotos)
            ..where(
              (photo) =>
                  photo.id.equals(photoId) &
                  photo.memoryId.equals(memoryId),
            ))
          .getSingleOrNull();

      if (selectedPhoto == null) return false;

      await (update(memoryPhotos)
            ..where((photo) => photo.memoryId.equals(memoryId)))
          .write(
        const MemoryPhotosCompanion(
          isCover: Value(false),
        ),
      );

      await (update(memoryPhotos)
            ..where((photo) => photo.id.equals(photoId)))
          .write(
        const MemoryPhotosCompanion(
          isCover: Value(true),
        ),
      );

      return true;
    });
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
            (collection) => OrderingTerm.desc(collection.createdAt),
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

  // PLACES OPERATIONS

  Future<int> insertPlace({
    required String name,
    required String description,
    required String address,
    double? latitude,
    double? longitude,
  }) {
    return into(places).insert(
      PlacesCompanion.insert(
        name: name,
        description: description,
        address: Value(address),
        latitude: Value(latitude),
        longitude: Value(longitude),
      ),
    );
  }

  Future<List<Place>> getAllPlaces() {
    return (select(places)
          ..orderBy([
            (place) => OrderingTerm.desc(place.createdAt),
          ]))
        .get();
  }

  Future<bool> updatePlace(
    int id, {
    required String name,
    required String description,
    required String address,
    double? latitude,
    double? longitude,
  }) {
    return (update(places)..where((place) => place.id.equals(id)))
        .write(
      PlacesCompanion(
        name: Value(name),
        description: Value(description),
        address: Value(address),
        latitude: Value(latitude),
        longitude: Value(longitude),
        updatedAt: Value(DateTime.now()),
      ),
    ).then((rowsUpdated) => rowsUpdated > 0);
  }

  Future<bool> deletePlace(int id) async {
    return transaction(() async {
      await (update(memories)
            ..where((memory) => memory.placeId.equals(id)))
          .write(
        const MemoriesCompanion(
          placeId: Value(null),
        ),
      );

      await (delete(placePhotos)
            ..where((photo) => photo.placeId.equals(id)))
          .go();

      final rowsDeleted = await (delete(places)
            ..where((place) => place.id.equals(id)))
          .go();

      return rowsDeleted > 0;
    });
  }

  // PLACE PHOTO OPERATIONS

  Future<int> insertPlacePhoto({
    required int placeId,
    required String filePath,
    bool isCover = false,
  }) async {
    return transaction(() async {
      if (isCover) {
        await (update(placePhotos)
              ..where((photo) => photo.placeId.equals(placeId)))
            .write(
          const PlacePhotosCompanion(
            isCover: Value(false),
          ),
        );
      }

      return into(placePhotos).insert(
        PlacePhotosCompanion.insert(
          placeId: placeId,
          filePath: filePath,
          isCover: Value(isCover),
        ),
      );
    });
  }

  Future<List<PlacePhoto>> getPhotosForPlace(int placeId) {
    return (select(placePhotos)
          ..where((photo) => photo.placeId.equals(placeId))
          ..orderBy([
            (photo) => OrderingTerm.desc(photo.addedAt),
          ]))
        .get();
  }

  Future<PlacePhoto?> getCoverPhotoForPlace(int placeId) {
    return (select(placePhotos)
          ..where(
            (photo) =>
                photo.placeId.equals(placeId) &
                photo.isCover.equals(true),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  Future<bool> setCoverPhoto({
    required int placeId,
    required int photoId,
  }) async {
    return transaction(() async {
      final selectedPhoto = await (select(placePhotos)
            ..where(
              (photo) =>
                  photo.id.equals(photoId) &
                  photo.placeId.equals(placeId),
            ))
          .getSingleOrNull();

      if (selectedPhoto == null) return false;

      await (update(placePhotos)
            ..where((photo) => photo.placeId.equals(placeId)))
          .write(
        const PlacePhotosCompanion(
          isCover: Value(false),
        ),
      );

      await (update(placePhotos)
            ..where((photo) => photo.id.equals(photoId)))
          .write(
        const PlacePhotosCompanion(
          isCover: Value(true),
        ),
      );

      return true;
    });
  }

  Future<bool> deletePlacePhotoRecord(int photoId) {
    return (delete(placePhotos)
          ..where((photo) => photo.id.equals(photoId)))
        .go()
        .then((rowsDeleted) => rowsDeleted > 0);
  }

  // INTERESTS OPERATIONS

  Future<int> insertInterest({
    required String name,
    required String description,
  }) {
    return into(interests).insert(
      InterestsCompanion.insert(
        name: name,
        description: description,
      ),
    );
  }

  Future<List<Interest>> getAllInterests() {
    return (select(interests)
          ..orderBy([
            (interest) => OrderingTerm.desc(interest.createdAt),
          ]))
        .get();
  }

  Future<bool> updateInterest(
    int id, {
    required String name,
    required String description,
  }) {
    return (update(interests)..where((interest) => interest.id.equals(id)))
        .write(
      InterestsCompanion(
        name: Value(name),
        description: Value(description),
        updatedAt: Value(DateTime.now()),
      ),
    ).then((rowsUpdated) => rowsUpdated > 0);
  }

  Future<bool> deleteInterest(int id) {
    return (delete(interests)..where((interest) => interest.id.equals(id)))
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
