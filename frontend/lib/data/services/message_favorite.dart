// 消息 → 错题本快照映射(Sprint 3.2)
// 收藏时复制内容快照 + 推断知识点;纯函数可单测
import '../models/client_message.dart';
import '../models/profile.dart';

/// 收藏快照(messageType 对齐 PRD 6.2.5: user/agent/task/page-create/error)
class FavoriteSnapshot {
  final String messageType;
  final String content;

  const FavoriteSnapshot(this.messageType, this.content);
}

/// 将消息转为收藏快照(内容快照独立于原会话存储)
FavoriteSnapshot favoriteSnapshotOf(ClientMessage m) => switch (m) {
      UserMessage um => FavoriteSnapshot(MessageType.user, um.text),
      AgentMessage am => FavoriteSnapshot(MessageType.agent, am.text),
      DelayedMessage dm => FavoriteSnapshot(MessageType.task, dm.content),
      PageCreateMessage pm =>
        FavoriteSnapshot(MessageType.pageCreate, pm.page.title),
      ErrorMessage em => FavoriteSnapshot(MessageType.error, em.message),
      _ => const FavoriteSnapshot(MessageType.agent, ''),
    };

/// 从消息内容推断关联知识点:命中既有档案命名空间则复用,否则 null(未分类)
/// 完全匹配合并(PRD 6.1.6),命中多个时取最先出现者
String? inferTopicFromContent(String content, List<Profile> topics) {
  if (content.trim().isEmpty) return null;
  for (final p in topics) {
    if (p.topic.isNotEmpty && content.contains(p.topic)) return p.topic;
  }
  return null;
}
