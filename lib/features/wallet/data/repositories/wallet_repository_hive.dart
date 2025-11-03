import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:habit_tracker_lite/core/db/hive/hive_service.dart';
import 'package:habit_tracker_lite/core/models/enums.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/category_model.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';
import 'package:habit_tracker_lite/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:habit_tracker_lite/core/validation/validators.dart' as v;

class WalletRepositoryHive implements WalletRepository {
  WalletRepositoryHive();

  Box<Map> get _catBox => HiveService.categories;
  Box<Map> get _txBox => HiveService.transactions;

  // Deferred impl used before Hive open completes
  static WalletRepository defer(Ref ref) => _DeferredWalletRepository(ref);

  // Helpers
  CategoryModel _catFrom(Map value) => CategoryModel.fromJson(Map<String, dynamic>.from(value));
  TransactionModel _txFrom(Map value) => TransactionModel.fromJson(Map<String, dynamic>.from(value));

  @override
  Future<void> deleteCategory(String id) async {
    await _catBox.delete(id);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _txBox.delete(id);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    return _catBox.values.map(_catFrom).toList();
  }

  @override
  Future<List<TransactionModel>> getAllTransactions() async {
    return _txBox.values.map(_txFrom).toList();
  }

  @override
  Future<void> upsertCategory(CategoryModel category) async {
    if (!v.validateCategoryFields(name: category.name, monthlyBudget: category.monthlyBudget)) {
      throw ArgumentError('Invalid category fields');
    }
    final updated = category.copyWith(
      lastModifiedUtc: DateTime.now().toUtc(),
      syncStatus: SyncStatus.modified,
    );
    await _catBox.put(updated.id, updated.toJson());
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
    await _txBox.put(updated.id, updated.toJson());
  }

  @override
  Stream<List<CategoryModel>> watchCategories() {
    final controller = StreamController<List<CategoryModel>>.broadcast();
    void emit() => controller.add(_catBox.values.map(_catFrom).toList());
    controller.onListen = emit;
    final sub = _catBox.watch().listen((_) => emit());
    controller.onCancel = () => sub.cancel();
    return controller.stream;
  }

  @override
  Stream<List<TransactionModel>> watchTransactionsByMonth(int year, int month) {
    final controller = StreamController<List<TransactionModel>>.broadcast();
    DateTime start = DateTime.utc(year, month, 1);
    DateTime end = DateTime.utc(month == 12 ? year + 1 : year, month == 12 ? 1 : month + 1, 1);

    List<TransactionModel> filter() {
      final all = _txBox.values.map(_txFrom).toList();
      all.sort((a, b) => b.dateUtc.compareTo(a.dateUtc));
      return all.where((t) => (t.dateUtc.isAtSameMomentAs(start) || t.dateUtc.isAfter(start)) && t.dateUtc.isBefore(end)).toList();
    }

    void emit() => controller.add(filter());
    controller.onListen = emit;
    final sub = _txBox.watch().listen((_) => emit());
    controller.onCancel = () => sub.cancel();
    return controller.stream;
  }

  @override
  Future<void> markSynced({required String id, required bool isTransaction}) async {
    if (isTransaction) {
      final map = _txBox.get(id);
      if (map != null) {
        final tx = _txFrom(map);
        await _txBox.put(id, tx.copyWith(syncStatus: SyncStatus.synced).toJson());
      }
    } else {
      final map = _catBox.get(id);
      if (map != null) {
        final c = _catFrom(map);
        await _catBox.put(id, c.copyWith(syncStatus: SyncStatus.synced).toJson());
      }
    }
  }
}

class _DeferredWalletRepository implements WalletRepository {
  _DeferredWalletRepository(Ref ref);
  Never _throw() => throw StateError('Database not initialized yet');

  @override
  Future<void> deleteCategory(String id) => Future.error(_throw());
  @override
  Future<void> deleteTransaction(String id) => Future.error(_throw());
  @override
  Future<List<CategoryModel>> getCategories() => Future.error(_throw());
  @override
  Future<List<TransactionModel>> getAllTransactions() => Future.error(_throw());
  @override
  Future<void> markSynced({required String id, required bool isTransaction}) => Future.error(_throw());
  @override
  Future<void> upsertCategory(CategoryModel category) => Future.error(_throw());
  @override
  Future<void> upsertTransaction(TransactionModel tx) => Future.error(_throw());
  @override
  Stream<List<CategoryModel>> watchCategories() => Stream.error(_throw());
  @override
  Stream<List<TransactionModel>> watchTransactionsByMonth(int year, int month) => Stream.error(_throw());
}
