import 'package:drift/drift.dart';
import 'package:habit_tracker_lite/core/db/app_database.dart';
import 'package:habit_tracker_lite/features/wallet/data/mappers/mappers.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/category_model.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';

part 'daos.g.dart';

@DriftAccessor(tables: [Categories])
class CategoriesDao extends DatabaseAccessor<AppDatabase> with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  Future<List<CategoryModel>> getAll() async => (await select(categories).get()).map((e) => e.toModel()).toList();
  Stream<List<CategoryModel>> watchAll() => select(categories).watch().map((rows) => rows.map((e) => e.toModel()).toList());

  Future<void> upsert(CategoryModel model) async {
    await into(categories).insertOnConflictUpdate(model.toInsertCompanion());
  }

  Future<void> updateModel(CategoryModel model) async {
    await (update(categories)..where((tbl) => tbl.id.equals(model.id))).write(model.toUpdateCompanion());
  }

  Future<void> deleteById(String id) async {
    await (delete(categories)..where((tbl) => tbl.id.equals(id))).go();
  }
}

@DriftAccessor(tables: [Transactions])
class TransactionsDao extends DatabaseAccessor<AppDatabase> with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  Future<List<TransactionModel>> getAll() async => (await select(transactions).get()).map((e) => e.toModel()).toList();
  Future<TransactionModel?> getById(String id) async {
    final row = await (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row?.toModel();
  }
  Stream<List<TransactionModel>> watchByMonth(int year, int month) {
    final start = DateTime.utc(year, month, 1);
    final end = DateTime.utc(month == 12 ? year + 1 : year, month == 12 ? 1 : month + 1, 1);
    final q = (select(transactions)
          ..where((t) => t.dateUtc.isBiggerOrEqualValue(start) & t.dateUtc.isSmallerThanValue(end))
          ..orderBy([(t) => OrderingTerm.desc(t.dateUtc)]))
        .watch();
    return q.map((rows) => rows.map((e) => e.toModel()).toList());
  }

  Future<void> upsert(TransactionModel model) async {
    await into(transactions).insertOnConflictUpdate(model.toInsertCompanion());
  }

  Future<void> updateModel(TransactionModel model) async {
    await (update(transactions)..where((tbl) => tbl.id.equals(model.id))).write(model.toUpdateCompanion());
  }

  Future<void> deleteById(String id) async {
    await (delete(transactions)..where((tbl) => tbl.id.equals(id))).go();
  }
}
