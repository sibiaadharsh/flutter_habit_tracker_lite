import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_lite/core/di/providers.dart' as core_providers;
import 'package:habit_tracker_lite/features/wallet/data/models/category_model.dart';
import 'package:habit_tracker_lite/features/wallet/data/models/transaction_model.dart';
import 'package:habit_tracker_lite/core/models/enums.dart';

final categoriesStreamProvider = StreamProvider.autoDispose<List<CategoryModel>>((ref) {
  final ready = ref.watch(core_providers.hiveReadyProvider);
  return ready.when(
    data: (_) => ref.read(core_providers.walletRepositoryProvider).watchCategories(),
    loading: () => Stream.value(const <CategoryModel>[]),
    error: (_, __) => Stream.value(const <CategoryModel>[]),
  );
});

final categoriesMapProvider = StreamProvider.autoDispose<Map<String, CategoryModel>>((ref) {
  final ready = ref.watch(core_providers.hiveReadyProvider);
  return ready.when(
    data: (_) => ref
        .read(core_providers.walletRepositoryProvider)
        .watchCategories()
        .map((list) => {for (final c in list) c.id: c}),
    loading: () => Stream.value(const <String, CategoryModel>{}),
    error: (_, __) => Stream.value(const <String, CategoryModel>{}),
  );
});

final transactionsByMonthProvider =
    StreamProvider.autoDispose.family<List<TransactionModel>, ({int year, int month})>((ref, args) {
  final ready = ref.watch(core_providers.hiveReadyProvider);
  return ready.when(
    data: (_) => ref.read(core_providers.walletRepositoryProvider).watchTransactionsByMonth(args.year, args.month),
    loading: () => Stream.value(const <TransactionModel>[]),
    error: (_, __) => Stream.value(const <TransactionModel>[]),
  );
});

final monthlySummaryProvider = StreamProvider.autoDispose<({double income, double expense, double balance})>((ref) {
  final ready = ref.watch(core_providers.hiveReadyProvider);
  final now = DateTime.now().toUtc();
  return ready.when(
    data: (_) => ref.read(core_providers.walletRepositoryProvider).watchTransactionsByMonth(now.year, now.month).map((txs) {
      double income = 0, expense = 0;
      for (final t in txs) {
        if (t.type == TransactionType.credit) {
          income += t.amount;
        } else {
          expense += t.amount;
        }
      }
      return (income: income, expense: expense, balance: income - expense);
    }),
    loading: () => Stream.value((income: 0.0, expense: 0.0, balance: 0.0)),
    error: (_, __) => Stream.value((income: 0.0, expense: 0.0, balance: 0.0)),
  );
});
