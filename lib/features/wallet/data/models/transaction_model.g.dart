// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransactionModel _$TransactionModelFromJson(Map<String, dynamic> json) =>
    _TransactionModel(
      id: json['id'] as String,
      dateUtc: DateTime.parse(json['dateUtc'] as String),
      amount: (json['amount'] as num).toDouble(),
      type: $enumDecode(_$TransactionTypeEnumMap, json['type']),
      mode: json['mode'] as String,
      reference: json['reference'] as String?,
      narration: json['narration'] as String,
      categoryId: json['categoryId'] as String?,
      syncStatus: $enumDecode(_$SyncStatusEnumMap, json['syncStatus']),
      lastModifiedUtc: DateTime.parse(json['lastModifiedUtc'] as String),
    );

Map<String, dynamic> _$TransactionModelToJson(_TransactionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'dateUtc': instance.dateUtc.toIso8601String(),
      'amount': instance.amount,
      'type': _$TransactionTypeEnumMap[instance.type]!,
      'mode': instance.mode,
      'reference': instance.reference,
      'narration': instance.narration,
      'categoryId': instance.categoryId,
      'syncStatus': _$SyncStatusEnumMap[instance.syncStatus]!,
      'lastModifiedUtc': instance.lastModifiedUtc.toIso8601String(),
    };

const _$TransactionTypeEnumMap = {
  TransactionType.credit: 'credit',
  TransactionType.debit: 'debit',
};

const _$SyncStatusEnumMap = {
  SyncStatus.pending: 'pending',
  SyncStatus.synced: 'synced',
  SyncStatus.modified: 'modified',
  SyncStatus.deleted: 'deleted',
};
