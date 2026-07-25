// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'knowledge_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$KnowledgeItemImpl _$$KnowledgeItemImplFromJson(Map<String, dynamic> json) =>
    _$KnowledgeItemImpl(
      id: json['id'] as String,
      contentSnapshot: json['contentSnapshot'] as String,
      sessionId: json['sessionId'] as String,
      topic: json['topic'] as String?,
      adoptedAt: DateTime.parse(json['adoptedAt'] as String),
    );

Map<String, dynamic> _$$KnowledgeItemImplToJson(_$KnowledgeItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'contentSnapshot': instance.contentSnapshot,
      'sessionId': instance.sessionId,
      'topic': instance.topic,
      'adoptedAt': instance.adoptedAt.toIso8601String(),
    };
