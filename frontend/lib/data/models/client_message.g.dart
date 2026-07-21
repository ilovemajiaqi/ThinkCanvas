// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserMessageImpl _$$UserMessageImplFromJson(Map<String, dynamic> json) =>
    _$UserMessageImpl(
      type: json['type'] as String? ?? MessageType.user,
      id: json['id'] as String,
      text: json['text'] as String,
      resources:
          (json['resources'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$UserMessageImplToJson(_$UserMessageImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'id': instance.id,
      'text': instance.text,
      'resources': instance.resources,
    };

_$AgentMessageImpl _$$AgentMessageImplFromJson(Map<String, dynamic> json) =>
    _$AgentMessageImpl(
      type: json['type'] as String? ?? MessageType.agent,
      id: json['id'] as String,
      text: json['text'] as String? ?? '',
    );

Map<String, dynamic> _$$AgentMessageImplToJson(_$AgentMessageImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'id': instance.id,
      'text': instance.text,
    };

_$PageCreateMessageImpl _$$PageCreateMessageImplFromJson(
  Map<String, dynamic> json,
) => _$PageCreateMessageImpl(
  type: json['type'] as String? ?? MessageType.pageCreate,
  id: json['id'] as String,
  page: Page.fromJson(json['page'] as Map<String, dynamic>),
);

Map<String, dynamic> _$$PageCreateMessageImplToJson(
  _$PageCreateMessageImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'page': instance.page,
};

_$DelayedMessageImpl _$$DelayedMessageImplFromJson(Map<String, dynamic> json) =>
    _$DelayedMessageImpl(
      type: json['type'] as String,
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      running: json['running'] as bool? ?? true,
      content: json['content'] as String? ?? '',
      page: json['page'] as String?,
    );

Map<String, dynamic> _$$DelayedMessageImplToJson(
  _$DelayedMessageImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'id': instance.id,
  'taskId': instance.taskId,
  'running': instance.running,
  'content': instance.content,
  'page': instance.page,
};

_$ErrorMessageImpl _$$ErrorMessageImplFromJson(Map<String, dynamic> json) =>
    _$ErrorMessageImpl(
      type: json['type'] as String? ?? MessageType.error,
      id: json['id'] as String,
      message: json['message'] as String,
    );

Map<String, dynamic> _$$ErrorMessageImplToJson(_$ErrorMessageImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'id': instance.id,
      'message': instance.message,
    };
