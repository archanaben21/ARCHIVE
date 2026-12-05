import 'package:drift/drift.dart';

class CollectionMemories extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get collectionId => integer()();

  IntColumn get memoryId => integer()();

  DateTimeColumn get addedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {collectionId, memoryId},
      ];
}