// ClientMessage 模型(对应后端 schemas/client_message.py)
// 用于前端展示的消息列表,由 Action 经 message_resolver 转换而来
// D8: camelCase 与后端对齐
import 'package:freezed_annotation/freezed_annotation.dart';

import 'page.dart';

part 'client_message.freezed.dart';
part 'client_message.g.dart';

// ===== ClientMessage 联合类型(顶层定义,供所有实现类引用) =====
abstract class ClientMessage {
  String get type;
  String get id;
}

// ===== 消息类型常量(对应后端 MessageType) =====
class MessageType {
  static const user = 'user';
  static const agent = 'agent';
  static const pageCreate = 'page-create';
  static const task = 'task';
  static const plan = 'plan';
  static const note = 'note';
  static const mermaid = 'mermaid';
  static const ggb = 'ggb';
  static const error = 'error';
}

const _delayedMessageTypes = {
  MessageType.plan,
  MessageType.note,
  MessageType.mermaid,
  MessageType.ggb,
};

// ===== UserMessage =====
@freezed
class UserMessage with _$UserMessage implements ClientMessage {
  const factory UserMessage({
    @Default(MessageType.user) String type,
    required String id,
    required String text,
    @Default([]) List<Map<String, dynamic>> resources,
  }) = _UserMessage;

  factory UserMessage.fromJson(Map<String, dynamic> json) =>
      _$UserMessageFromJson(json);
}

// ===== AgentMessage(流式追加文本) =====
@freezed
class AgentMessage with _$AgentMessage implements ClientMessage {
  const factory AgentMessage({
    @Default(MessageType.agent) String type,
    required String id,
    @Default('') String text,
  }) = _AgentMessage;

  factory AgentMessage.fromJson(Map<String, dynamic> json) =>
      _$AgentMessageFromJson(json);
}

// ===== PageCreateMessage =====
@freezed
class PageCreateMessage with _$PageCreateMessage implements ClientMessage {
  const factory PageCreateMessage({
    @Default(MessageType.pageCreate) String type,
    required String id,
    required Page page,
  }) = _PageCreateMessage;

  factory PageCreateMessage.fromJson(Map<String, dynamic> json) =>
      _$PageCreateMessageFromJson(json);
}

// ===== DelayedMessage(plan/note/mermaid/ggb 进行中态) =====
@freezed
class DelayedMessage with _$DelayedMessage implements ClientMessage {
  const factory DelayedMessage({
    required String type, // plan | note | mermaid | ggb
    required String id,
    required String taskId,
    @Default(true) bool running,
    @Default('') String content,
    String? page,
  }) = _DelayedMessage;

  factory DelayedMessage.fromJson(Map<String, dynamic> json) =>
      _$DelayedMessageFromJson(json);
}

// ===== ErrorMessage =====
@freezed
class ErrorMessage with _$ErrorMessage implements ClientMessage {
  const factory ErrorMessage({
    @Default(MessageType.error) String type,
    required String id,
    required String message,
  }) = _ErrorMessage;

  factory ErrorMessage.fromJson(Map<String, dynamic> json) =>
      _$ErrorMessageFromJson(json);
}

// ===== 辅助判定(对应后端 is_delayed_message) =====
bool isDelayedMessage(ClientMessage m) {
  return m is DelayedMessage;
}

bool isDelayedType(String type) => _delayedMessageTypes.contains(type);

// ===== 工厂路由:ClientMessage.fromJson =====
ClientMessage parseClientMessage(Map<String, dynamic> json) {
  final type = json['type'] as String?;
  switch (type) {
    case MessageType.user:
      return UserMessage.fromJson(json);
    case MessageType.agent:
      return AgentMessage.fromJson(json);
    case MessageType.pageCreate:
      return PageCreateMessage.fromJson(json);
    case MessageType.error:
      return ErrorMessage.fromJson(json);
    default:
      if (type != null && isDelayedType(type)) {
        return DelayedMessage.fromJson(json);
      }
      // 未知类型容错为 AgentMessage
      return AgentMessage.fromJson({
        ...json,
        'type': MessageType.agent,
        'id': json['id'] ?? '',
        'text': json['text'] ?? '',
      });
  }
}
