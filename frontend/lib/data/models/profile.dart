// Profile 学生档案模型(PRD 6.1.5)
// 每个知识点一行,topic 为统一命名空间唯一键
import 'package:freezed_annotation/freezed_annotation.dart';

import 'mastery_level.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

/// 掌握度变化记录(6.1.5 masteryHistory 元素)
@freezed
class MasteryRecord with _$MasteryRecord {
  const factory MasteryRecord({
    required DateTime at,
    @Default(MasteryLevel.unknown) MasteryLevel from,
    required MasteryLevel to,
  }) = _MasteryRecord;

  factory MasteryRecord.fromJson(Map<String, dynamic> json) =>
      _$MasteryRecordFromJson(json);
}

/// 学生档案条目(知识点一行)
/// masteryHistory 为掌握度变化记录数组,元素形如 {"at": iso8601, "from": m, "to": m},
/// 与项目既有约定一致使用原始 Map 存储(参考 chat.messages),由 MasteryRecord 辅助解析
@freezed
class Profile with _$Profile {
  const factory Profile({
    required String topic,
    @Default(MasteryLevel.unknown) MasteryLevel mastery,
    @Default(0) int sessionCount,
    DateTime? lastStudiedAt,
    @Default([]) List<Map<String, dynamic>> masteryHistory,
    @Default(false) bool locked,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}
