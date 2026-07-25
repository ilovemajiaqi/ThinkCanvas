// 知识点统一命名空间工具(Sprint 0.4)
// profile.topic 作为全局唯一命名空间,档案/错题本/知识库共用
// 规范化规则(PRD 6.1.5/6.1.6):trim + 连续空白折叠为单空格 + 截断 30 字符

/// 知识点名称最大长度(PRD 6.1.5: ≤30 字符)
const int kMaxTopicLength = 30;

/// 规范化知识点名称:空输入返回空串
String normalizeTopic(String raw) {
  var topic = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (topic.length > kMaxTopicLength) {
    topic = topic.substring(0, kMaxTopicLength);
  }
  return topic;
}

/// 是否为有效(非空)知识点名称
bool isValidTopic(String raw) => normalizeTopic(raw).isNotEmpty;
