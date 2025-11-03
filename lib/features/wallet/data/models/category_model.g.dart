// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    _CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      monthlyBudget: (json['monthlyBudget'] as num?)?.toDouble(),
      alertEnabled: json['alertEnabled'] as bool,
      syncStatus: $enumDecode(_$SyncStatusEnumMap, json['syncStatus']),
      lastModifiedUtc: DateTime.parse(json['lastModifiedUtc'] as String),
    );

Map<String, dynamic> _$CategoryModelToJson(_CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'monthlyBudget': instance.monthlyBudget,
      'alertEnabled': instance.alertEnabled,
      'syncStatus': _$SyncStatusEnumMap[instance.syncStatus]!,
      'lastModifiedUtc': instance.lastModifiedUtc.toIso8601String(),
    };

const _$SyncStatusEnumMap = {
  SyncStatus.pending: 'pending',
  SyncStatus.synced: 'synced',
  SyncStatus.modified: 'modified',
  SyncStatus.deleted: 'deleted',
};
