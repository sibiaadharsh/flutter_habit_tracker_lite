import 'package:habit_tracker_lite/core/db/app_database.dart';
import 'package:habit_tracker_lite/core/db/daos.dart';
import 'package:habit_tracker_lite/core/models/enums.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/category_model.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';
import 'package:habit_tracker_lite/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:habit_tracker_lite/core/validation/validators.dart' as v;

class WalletRepositoryImpl implements WalletRepository {
  final CategoriesDao _categoriesDao;
  final TransactionsDao _transactionsDao;

  WalletRepositoryImpl(AppDatabase db)
      : _categoriesDao = CategoriesDao(db),
        _transactionsDao = TransactionsDao(db);

  @override
  Future<void> deleteCategory(String id) => _categoriesDao.deleteById(id);

  @override
  Future<void> deleteTransaction(String id) => _transactionsDao.deleteById(id);

  @override
  Future<List<CategoryModel>> getCategories() => _categoriesDao.getAll();

  @override
  Future<List<TransactionModel>> getAllTransactions() => _transactionsDao.getAll();

  @override
  Future<void> upsertCategory(CategoryModel category) async {
    if (!v.validateCategoryFields(name: category.name, monthlyBudget: category.monthlyBudget)) {
      throw ArgumentError('Invalid category fields');
    }
    final updated = category.copyWith(
      lastModifiedUtc: DateTime.now().toUtc(),
      syncStatus: SyncStatus.modified,
    );
    await _categoriesDao.upsert(updated);
  }

  @override
  Future<void> upsertTransaction(TransactionModel tx) async {
    if (!v.validateTransactionFields(
      dateUtc: tx.dateUtc,
      amount: tx.amount,
      mode: tx.mode,
      narration: tx.narration,
    )) {
      throw ArgumentError('Invalid transaction fields');
    }
    final updated = tx.copyWith(
      lastModifiedUtc: DateTime.now().toUtc(),
      syncStatus: SyncStatus.modified,
    );
    await _transactionsDao.upsert(updated);
  }

  @override
  Stream<List<CategoryModel>> watchCategories() => _categoriesDao.watchAll();

  @override
  Stream<List<TransactionModel>> watchTransactionsByMonth(int year, int month) =>
      _transactionsDao.watchByMonth(year, month);

  @override
  Future<void> markSynced({required String id, required bool isTransaction}) async {
    if (isTransaction) {
      final rows = await _transactionsDao.getAll();
      final match = rows.firstWhere((e) => e.id == id, orElse: () => throw StateError('tx not found'));
      await _transactionsDao.updateModel(match.copyWith(syncStatus: SyncStatus.synced));
    } else {
      final rows = await _categoriesDao.getAll();
      final match = rows.firstWhere((e) => e.id == id, orElse: () => throw StateError('category not found'));
      await _categoriesDao.updateModel(match.copyWith(syncStatus: SyncStatus.synced));
    }
  }
}
