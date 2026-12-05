
import 'package:drift/drift.dart';

class PlacePhotos extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get placeId => integer()();

  TextColumn get filePath => text()();

  BoolColumn get isCover =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get addedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
