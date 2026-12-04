
import 'package:drift/drift.dart';

import 'memories_table.dart';

class MemoryPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get memoryId => integer()();

  TextColumn get filePath => text()();

  DateTimeColumn get addedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
