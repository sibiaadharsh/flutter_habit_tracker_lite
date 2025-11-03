import 'package:habit_tracker_lite/core/models/enums.dart';

class TransactionEntity {
  final String id;
  final DateTime dateUtc;
  final double amount;
  final TransactionType type;
  final String mode;
  final String? reference;
  final String narration;
  final String? categoryId;
  final SyncStatus syncStatus;
  final DateTime lastModifiedUtc;

  const TransactionEntity({
    required this.id,
    required this.dateUtc,
    required this.amount,
    required this.type,
    required this.mode,
    this.reference,
    required this.narration,
    this.categoryId,
    required this.syncStatus,
    required this.lastModifiedUtc,
  });
}
