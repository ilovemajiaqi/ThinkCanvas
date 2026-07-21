// Action 协议(对应后端 schemas/action.py)
// D8: 字段名 camelCase 前后端对齐,无需转换
// WS 收发的核心数据结构
import 'package:freezed_annotation/freezed_annotation.dart';

import 'resource.dart';

part 'action.freezed.dart';
part 'action.g.dart';

// ===== ClientAction 联合类型(所有可能的服务端推送 action) =====
abstract class ClientAction {
  String get type;
}

// ===== 基础动作 =====

@freezed
class TextAction with _$TextAction implements ClientAction {
  const factory TextAction({
    @Default('text') String type,
    required Map<String, dynamic> options, // { text: str }
    String? page,
  }) = _TextAction;

  factory TextAction.fromJson(Map<String, dynamic> json) =>
      _$TextActionFromJson(json);
}

@freezed
class PageCreateAction with _$PageCreateAction implements ClientAction {
  const factory PageCreateAction({
    @Default('page-create') String type,
    required Map<String, dynamic> options, // { page: Page }
    String? page,
  }) = _PageCreateAction;

  factory PageCreateAction.fromJson(Map<String, dynamic> json) =>
      _$PageCreateActionFromJson(json);
}

@freezed
class EndAction with _$EndAction implements ClientAction {
  const factory EndAction({
    @Default('end') String type,
    @Default({}) Map<String, dynamic> options,
    String? page,
  }) = _EndAction;

  factory EndAction.fromJson(Map<String, dynamic> json) =>
      _$EndActionFromJson(json);
}

@freezed
class ErrorAction with _$ErrorAction implements ClientAction {
  const factory ErrorAction({
    @Default('error') String type,
    required Map<String, dynamic> options, // { message: str }
    String? page,
  }) = _ErrorAction;

  factory ErrorAction.fromJson(Map<String, dynamic> json) =>
      _$ErrorActionFromJson(json);
}

// ===== Task 系列(start) - 通用类(taskType 动态) =====

@freezed
class TaskAction with _$TaskAction implements ClientAction {
  const factory TaskAction({
    @Default('task') String type,
    required String taskId,
    required String taskType, // "plan" | "note" | "mermaid" | "ggb"
    @Default({}) Map<String, dynamic> options,
    String? page,
  }) = _TaskAction;

  factory TaskAction.fromJson(Map<String, dynamic> json) =>
      _$TaskActionFromJson(json);
}

// ===== Task 系列(complete) - 通用类 =====

@freezed
class TaskCompleteAction with _$TaskCompleteAction implements ClientAction {
  const factory TaskCompleteAction({
    @Default('task-complete') String type,
    required String taskId,
    required String taskType, // "plan" | "note" | "mermaid" | "ggb"
    required Map<String, dynamic> options, // { content: str }
    String? page,
  }) = _TaskCompleteAction;

  factory TaskCompleteAction.fromJson(Map<String, dynamic> json) =>
      _$TaskCompleteActionFromJson(json);
}

// ===== 实际数据动作 =====

@freezed
class NoteAppendAction with _$NoteAppendAction implements ClientAction {
  const factory NoteAppendAction({
    @Default('note-append') String type,
    required Map<String, dynamic> options, // { content: str }
    required String page,
  }) = _NoteAppendAction;

  factory NoteAppendAction.fromJson(Map<String, dynamic> json) =>
      _$NoteAppendActionFromJson(json);
}

@freezed
class MermaidUpdateAction with _$MermaidUpdateAction implements ClientAction {
  const factory MermaidUpdateAction({
    @Default('mermaid-update') String type,
    required Map<String, dynamic> options, // { content: str }
    required String page,
  }) = _MermaidUpdateAction;

  factory MermaidUpdateAction.fromJson(Map<String, dynamic> json) =>
      _$MermaidUpdateActionFromJson(json);
}

@freezed
class GGBScriptExcuteAction with _$GGBScriptExcuteAction implements ClientAction {
  const factory GGBScriptExcuteAction({
    @Default('ggbscript-excute') String type,
    required Map<String, dynamic> options, // { content: str }
    required String page,
  }) = _GGBScriptExcuteAction;

  factory GGBScriptExcuteAction.fromJson(Map<String, dynamic> json) =>
      _$GGBScriptExcuteActionFromJson(json);
}

// ===== 用户动作 =====

@freezed
class UserInputAction with _$UserInputAction implements ClientAction {
  const factory UserInputAction({
    @Default('user-input') String type,
    required UserInputOptions options,
    String? page,
  }) = _UserInputAction;

  factory UserInputAction.fromJson(Map<String, dynamic> json) =>
      _$UserInputActionFromJson(json);
}

@freezed
class UserInputOptions with _$UserInputOptions {
  const factory UserInputOptions({
    required String prompt,
    @Default([]) List<ImageResource> resources,
  }) = _UserInputOptions;

  factory UserInputOptions.fromJson(Map<String, dynamic> json) =>
      _$UserInputOptionsFromJson(json);
}

@freezed
class UserAbortAction with _$UserAbortAction implements ClientAction {
  const factory UserAbortAction({
    @Default('user-abort') String type,
    @Default({}) Map<String, dynamic> options,
    String? page,
  }) = _UserAbortAction;

  factory UserAbortAction.fromJson(Map<String, dynamic> json) =>
      _$UserAbortActionFromJson(json);
}

// ===== BYOK 配置(WS 首帧,D13) =====

@freezed
class ByokConfig with _$ByokConfig {
  const factory ByokConfig({
    @Default('config') String type,
    required String apiKey,
    String? baseURL,
    @Default('gpt-4o-mini') String model,
    @Default('openai') String provider,
  }) = _ByokConfig;

  factory ByokConfig.fromJson(Map<String, dynamic> json) =>
      _$ByokConfigFromJson(json);
}

// ===== ClientAction 工厂路由 =====
// 根据 json["type"] 路由到具体 Action 类

ClientAction parseClientAction(Map<String, dynamic> json) {
  final type = json['type'] as String?;
  switch (type) {
    case 'text':
      return TextAction.fromJson(json);
    case 'page-create':
      return PageCreateAction.fromJson(json);
    case 'task':
      return TaskAction.fromJson(json);
    case 'task-complete':
      return TaskCompleteAction.fromJson(json);
    case 'note-append':
      return NoteAppendAction.fromJson(json);
    case 'mermaid-update':
      return MermaidUpdateAction.fromJson(json);
    case 'ggbscript-excute':
      return GGBScriptExcuteAction.fromJson(json);
    case 'end':
      return EndAction.fromJson(json);
    case 'error':
      return ErrorAction.fromJson(json);
    default:
      // 未知类型,包装为 EndAction 容错
      return EndAction.fromJson({...json, 'type': 'end'});
  }
}
