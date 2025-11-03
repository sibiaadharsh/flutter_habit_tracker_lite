import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habit_tracker_lite/core/models/enums.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

@freezed
sealed class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    required String id,
    required DateTime dateUtc,
    required double amount,
    required TransactionType type,
    required String mode,
    String? reference,
    required String narration,
    String? categoryId,
    required SyncStatus syncStatus,
    required DateTime lastModifiedUtc,
  }) = _TransactionModel;

  factory TransactionModel.fromJson(Map<String, dynamic> json) => _$TransactionModelFromJson(json);
}
