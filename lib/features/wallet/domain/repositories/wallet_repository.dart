import 'package:habit_tracker_lite/features/wallet/data/models/category_model.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';

abstract class WalletRepository {
  // Categories
  Stream<List<CategoryModel>> watchCategories();
  Future<List<CategoryModel>> getCategories();
  Future<void> upsertCategory(CategoryModel category);
  Future<void> deleteCategory(String id);

  // Transactions
  Stream<List<TransactionModel>> watchTransactionsByMonth(int year, int month);
  Future<List<TransactionModel>> getAllTransactions();
  Future<void> upsertTransaction(TransactionModel tx);
  Future<void> deleteTransaction(String id);

  // Sync helpers
  Future<void> markSynced({required String id, required bool isTransaction});
}
