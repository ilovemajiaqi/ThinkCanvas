// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChatMetaImpl _$$ChatMetaImplFromJson(Map<String, dynamic> json) =>
    _$ChatMetaImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      status: json['status'] as String? ?? 'pending',
    );

Map<String, dynamic> _$$ChatMetaImplToJson(_$ChatMetaImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'status': instance.status,
    };

_$ChatFullImpl _$$ChatFullImplFromJson(Map<String, dynamic> json) =>
    _$ChatFullImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      status: json['status'] as String? ?? 'pending',
      pages:
          (json['pages'] as List<dynamic>?)
              ?.map((e) => Page.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      messages:
          (json['messages'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      context: json['context'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$$ChatFullImplToJson(_$ChatFullImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'status': instance.status,
      'pages': instance.pages,
      'messages': instance.messages,
      'context': instance.context,
    };
