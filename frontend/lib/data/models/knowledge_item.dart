// KnowledgeItem 知识库模型(PRD 6.10.5)
import 'package:freezed_annotation/freezed_annotation.dart';

part 'knowledge_item.freezed.dart';
part 'knowledge_item.g.dart';

/// 知识库笔记条目(采纳时复制内容快照,独立于原会话)
@freezed
class KnowledgeItem with _$KnowledgeItem {
  const factory KnowledgeItem({
    required String id,
    required String contentSnapshot,
    required String sessionId,
    String? topic,
    required DateTime adoptedAt,
  }) = _KnowledgeItem;

  factory KnowledgeItem.fromJson(Map<String, dynamic> json) =>
      _$KnowledgeItemFromJson(json);
}
