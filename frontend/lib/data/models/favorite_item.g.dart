// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FavoriteItemImpl _$$FavoriteItemImplFromJson(Map<String, dynamic> json) =>
    _$FavoriteItemImpl(
      id: json['id'] as String,
      sessionId: json['sessionId'] as String,
      messageId: json['messageId'] as String,
      messageType: json['messageType'] as String? ?? MessageType.user,
      contentSnapshot: json['contentSnapshot'] as String,
      topic: json['topic'] as String?,
      collectedAt: DateTime.parse(json['collectedAt'] as String),
      status: json['status'] as String? ?? 'pending',
    );

Map<String, dynamic> _$$FavoriteItemImplToJson(_$FavoriteItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sessionId': instance.sessionId,
      'messageId': instance.messageId,
      'messageType': instance.messageType,
      'contentSnapshot': instance.contentSnapshot,
      'topic': instance.topic,
      'collectedAt': instance.collectedAt.toIso8601String(),
      'status': instance.status,
    };
