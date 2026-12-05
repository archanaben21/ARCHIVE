
import 'package:drift/drift.dart';

class Memories extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text()();

  TextColumn get description => text()();

  DateTimeColumn get date => dateTime()();

  IntColumn get placeId => integer().nullable()();
}
