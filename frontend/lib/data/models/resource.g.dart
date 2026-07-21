// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resource.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ImageResourceImpl _$$ImageResourceImplFromJson(Map<String, dynamic> json) =>
    _$ImageResourceImpl(
      type: json['type'] as String? ?? 'image',
      url: json['url'] as String,
      id: json['id'] as String,
    );

Map<String, dynamic> _$$ImageResourceImplToJson(_$ImageResourceImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'url': instance.url,
      'id': instance.id,
    };
