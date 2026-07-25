// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MasteryRecordImpl _$$MasteryRecordImplFromJson(Map<String, dynamic> json) =>
    _$MasteryRecordImpl(
      at: DateTime.parse(json['at'] as String),
      from:
          $enumDecodeNullable(_$MasteryLevelEnumMap, json['from']) ??
          MasteryLevel.unknown,
      to: $enumDecode(_$MasteryLevelEnumMap, json['to']),
    );

Map<String, dynamic> _$$MasteryRecordImplToJson(_$MasteryRecordImpl instance) =>
    <String, dynamic>{
      'at': instance.at.toIso8601String(),
      'from': _$MasteryLevelEnumMap[instance.from]!,
      'to': _$MasteryLevelEnumMap[instance.to]!,
    };

const _$MasteryLevelEnumMap = {
  MasteryLevel.unknown: 'unknown',
  MasteryLevel.reviewing: 'reviewing',
  MasteryLevel.mastered: 'mastered',
};

_$ProfileImpl _$$ProfileImplFromJson(Map<String, dynamic> json) =>
    _$ProfileImpl(
      topic: json['topic'] as String,
      mastery:
          $enumDecodeNullable(_$MasteryLevelEnumMap, json['mastery']) ??
          MasteryLevel.unknown,
      sessionCount: (json['sessionCount'] as num?)?.toInt() ?? 0,
      lastStudiedAt: json['lastStudiedAt'] == null
          ? null
          : DateTime.parse(json['lastStudiedAt'] as String),
      masteryHistory:
          (json['masteryHistory'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      locked: json['locked'] as bool? ?? false,
    );

Map<String, dynamic> _$$ProfileImplToJson(_$ProfileImpl instance) =>
    <String, dynamic>{
      'topic': instance.topic,
      'mastery': _$MasteryLevelEnumMap[instance.mastery]!,
      'sessionCount': instance.sessionCount,
      'lastStudiedAt': instance.lastStudiedAt?.toIso8601String(),
      'masteryHistory': instance.masteryHistory,
      'locked': instance.locked,
    };
