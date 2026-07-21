// Chat 模型(对应后端 models/chat.py 的 to_dict 输出)
// ChatMeta: 列表用元数据
// ChatFull: 详情(含 pages/messages)
import 'package:freezed_annotation/freezed_annotation.dart';

import 'page.dart';

part 'chat.freezed.dart';
part 'chat.g.dart';

@freezed
class ChatMeta with _$ChatMeta {
  const factory ChatMeta({
    required String id,
    required String title,
    String? createdAt,
    String? updatedAt,
    @Default('pending') String status, // pending | running
  }) = _ChatMeta;

  factory ChatMeta.fromJson(Map<String, dynamic> json) =>
      _$ChatMetaFromJson(json);
}

@freezed
class ChatFull with _$ChatFull {
  const factory ChatFull({
    required String id,
    required String title,
    String? createdAt,
    String? updatedAt,
    @Default('pending') String status,
    @Default([]) List<Page> pages,
    @Default([]) List<Map<String, dynamic>> messages,
    @Default({}) Map<String, dynamic> context, // 前端不使用,仅占位
  }) = _ChatFull;

  factory ChatFull.fromJson(Map<String, dynamic> json) =>
      _$ChatFullFromJson(json);
}
