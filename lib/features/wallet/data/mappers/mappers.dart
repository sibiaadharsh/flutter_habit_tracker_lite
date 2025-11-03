import 'package:drift/drift.dart';
import 'package:habit_tracker_lite/core/db/app_database.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/category_model.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';

// Drift data classes are Transaction and Category (generated in app_database.g.dart)
extension TransactionRowX on Transaction {
  TransactionModel toModel() => TransactionModel(
        id: id,
        dateUtc: dateUtc,
        amount: amount,
        type: type,
        mode: mode,
        reference: reference,
        narration: narration,
        categoryId: categoryId,
        syncStatus: syncStatus,
        lastModifiedUtc: lastModifiedUtc,
      );
}

extension CategoryRowX on Category {
  CategoryModel toModel() => CategoryModel(
        id: id,
        name: name,
        monthlyBudget: monthlyBudget,
        alertEnabled: alertEnabled,
        syncStatus: syncStatus,
        lastModifiedUtc: lastModifiedUtc,
      );
}

extension TransactionModelX on TransactionModel {
  TransactionsCompanion toInsertCompanion() => TransactionsCompanion.insert(
        id: id,
        dateUtc: dateUtc,
        amount: amount,
        type: type,
        mode: mode,
        reference: const Value.absent(),
        narration: narration,
        categoryId: const Value.absent(),
        syncStatus: syncStatus,
        lastModifiedUtc: lastModifiedUtc,
      ).copyWith(
        reference: Value(reference),
        categoryId: Value(categoryId),
      );

  TransactionsCompanion toUpdateCompanion() => TransactionsCompanion(
        id: Value(id),
        dateUtc: Value(dateUtc),
        amount: Value(amount),
        type: Value(type),
        mode: Value(mode),
        reference: Value(reference),
        narration: Value(narration),
        categoryId: Value(categoryId),
        syncStatus: Value(syncStatus),
        lastModifiedUtc: Value(lastModifiedUtc),
      );
}

extension CategoryModelX on CategoryModel {
  CategoriesCompanion toInsertCompanion() => CategoriesCompanion.insert(
        id: id,
        name: name,
        monthlyBudget: const Value.absent(),
        alertEnabled: const Value.absent(),
        syncStatus: syncStatus,
        lastModifiedUtc: lastModifiedUtc,
      ).copyWith(
        monthlyBudget: Value(monthlyBudget),
        alertEnabled: Value(alertEnabled),
      );

  CategoriesCompanion toUpdateCompanion() => CategoriesCompanion(
        id: Value(id),
        name: Value(name),
        monthlyBudget: Value(monthlyBudget),
        alertEnabled: Value(alertEnabled),
        syncStatus: Value(syncStatus),
        lastModifiedUtc: Value(lastModifiedUtc),
      );
}
