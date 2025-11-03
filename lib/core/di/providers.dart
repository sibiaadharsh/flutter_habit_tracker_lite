import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:habit_tracker_lite/features/auth/data/auth_service.dart';
import 'package:habit_tracker_lite/core/db/hive/hive_service.dart';
import 'package:habit_tracker_lite/features/wallet/data/repositories/wallet_repository_hive.dart';
import 'package:habit_tracker_lite/features/wallet/domain/repositories/wallet_repository.dart';

final hiveReadyProvider = FutureProvider((ref) async {
  await HiveService.initAndOpen();
  return true;
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final ready = ref.watch(hiveReadyProvider).maybeWhen(data: (v) => v, orElse: () => false);
  if (!ready) return WalletRepositoryHive.defer(ref);
  return WalletRepositoryHive();
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final authServiceProvider = Provider<AuthService>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return AuthService(storage);
});
