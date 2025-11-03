import 'package:drift/drift.dart';
import 'package:habit_tracker_lite/core/models/enums.dart';
import 'package:habit_tracker_lite/core/db/connection/connection.dart';

part 'app_database.g.dart';

class Categories extends Table {
  TextColumn get id => text()(); // uuid
  TextColumn get name => text()();
  RealColumn get monthlyBudget => real().nullable()();
  BoolColumn get alertEnabled => boolean().withDefault(const Constant(false))();
  IntColumn get syncStatus => intEnum<SyncStatus>()();
  DateTimeColumn get lastModifiedUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Transactions extends Table {
  TextColumn get id => text()(); // uuid
  DateTimeColumn get dateUtc => dateTime()();
  RealColumn get amount => real()();
  IntColumn get type => intEnum<TransactionType>()();
  TextColumn get mode => text()();
  TextColumn get reference => text().nullable()();
  TextColumn get narration => text()();
  TextColumn get categoryId => text().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();
  IntColumn get syncStatus => intEnum<SyncStatus>()();
  DateTimeColumn get lastModifiedUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Categories, Transactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(openConnection());
  static AppDatabase? _instance;
  factory AppDatabase() => _instance ??= AppDatabase._internal();

  @override
  int get schemaVersion => 1;
}
