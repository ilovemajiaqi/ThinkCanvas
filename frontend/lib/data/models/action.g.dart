// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'action.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TextActionImpl _$$TextActionImplFromJson(Map<String, dynamic> json) =>
    _$TextActionImpl(
      type: json['type'] as String? ?? 'text',
      options: json['options'] as Map<String, dynamic>,
      page: json['page'] as String?,
    );

Map<String, dynamic> _$$TextActionImplToJson(_$TextActionImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'options': instance.options,
      'page': instance.page,
    };

_$PageCreateActionImpl _$$PageCreateActionImplFromJson(
  Map<String, dynamic> json,
) => _$PageCreateActionImpl(
  type: json['type'] as String? ?? 'page-create',
  options: json['options'] as Map<String, dynamic>,
  page: json['page'] as String?,
);

Map<String, dynamic> _$$PageCreateActionImplToJson(
  _$PageCreateActionImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'options': instance.options,
  'page': instance.page,
};

_$EndActionImpl _$$EndActionImplFromJson(Map<String, dynamic> json) =>
    _$EndActionImpl(
      type: json['type'] as String? ?? 'end',
      options: json['options'] as Map<String, dynamic>? ?? const {},
      page: json['page'] as String?,
    );

Map<String, dynamic> _$$EndActionImplToJson(_$EndActionImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'options': instance.options,
      'page': instance.page,
    };

_$ErrorActionImpl _$$ErrorActionImplFromJson(Map<String, dynamic> json) =>
    _$ErrorActionImpl(
      type: json['type'] as String? ?? 'error',
      options: json['options'] as Map<String, dynamic>,
      page: json['page'] as String?,
    );

Map<String, dynamic> _$$ErrorActionImplToJson(_$ErrorActionImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'options': instance.options,
      'page': instance.page,
    };

_$TaskActionImpl _$$TaskActionImplFromJson(Map<String, dynamic> json) =>
    _$TaskActionImpl(
      type: json['type'] as String? ?? 'task',
      taskId: json['taskId'] as String,
      taskType: json['taskType'] as String,
      options: json['options'] as Map<String, dynamic>? ?? const {},
      page: json['page'] as String?,
    );

Map<String, dynamic> _$$TaskActionImplToJson(_$TaskActionImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'taskId': instance.taskId,
      'taskType': instance.taskType,
      'options': instance.options,
      'page': instance.page,
    };

_$TaskCompleteActionImpl _$$TaskCompleteActionImplFromJson(
  Map<String, dynamic> json,
) => _$TaskCompleteActionImpl(
  type: json['type'] as String? ?? 'task-complete',
  taskId: json['taskId'] as String,
  taskType: json['taskType'] as String,
  options: json['options'] as Map<String, dynamic>,
  page: json['page'] as String?,
);

Map<String, dynamic> _$$TaskCompleteActionImplToJson(
  _$TaskCompleteActionImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'taskId': instance.taskId,
  'taskType': instance.taskType,
  'options': instance.options,
  'page': instance.page,
};

_$NoteAppendActionImpl _$$NoteAppendActionImplFromJson(
  Map<String, dynamic> json,
) => _$NoteAppendActionImpl(
  type: json['type'] as String? ?? 'note-append',
  options: json['options'] as Map<String, dynamic>,
  page: json['page'] as String,
);

Map<String, dynamic> _$$NoteAppendActionImplToJson(
  _$NoteAppendActionImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'options': instance.options,
  'page': instance.page,
};

_$MermaidUpdateActionImpl _$$MermaidUpdateActionImplFromJson(
  Map<String, dynamic> json,
) => _$MermaidUpdateActionImpl(
  type: json['type'] as String? ?? 'mermaid-update',
  options: json['options'] as Map<String, dynamic>,
  page: json['page'] as String,
);

Map<String, dynamic> _$$MermaidUpdateActionImplToJson(
  _$MermaidUpdateActionImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'options': instance.options,
  'page': instance.page,
};

_$GGBScriptExcuteActionImpl _$$GGBScriptExcuteActionImplFromJson(
  Map<String, dynamic> json,
) => _$GGBScriptExcuteActionImpl(
  type: json['type'] as String? ?? 'ggbscript-excute',
  options: json['options'] as Map<String, dynamic>,
  page: json['page'] as String,
);

Map<String, dynamic> _$$GGBScriptExcuteActionImplToJson(
  _$GGBScriptExcuteActionImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'options': instance.options,
  'page': instance.page,
};

_$UserInputActionImpl _$$UserInputActionImplFromJson(
  Map<String, dynamic> json,
) => _$UserInputActionImpl(
  type: json['type'] as String? ?? 'user-input',
  options: UserInputOptions.fromJson(json['options'] as Map<String, dynamic>),
  page: json['page'] as String?,
);

Map<String, dynamic> _$$UserInputActionImplToJson(
  _$UserInputActionImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'options': instance.options,
  'page': instance.page,
};

_$UserInputOptionsImpl _$$UserInputOptionsImplFromJson(
  Map<String, dynamic> json,
) => _$UserInputOptionsImpl(
  prompt: json['prompt'] as String,
  resources:
      (json['resources'] as List<dynamic>?)
          ?.map((e) => ImageResource.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$$UserInputOptionsImplToJson(
  _$UserInputOptionsImpl instance,
) => <String, dynamic>{
  'prompt': instance.prompt,
  'resources': instance.resources,
};

_$UserAbortActionImpl _$$UserAbortActionImplFromJson(
  Map<String, dynamic> json,
) => _$UserAbortActionImpl(
  type: json['type'] as String? ?? 'user-abort',
  options: json['options'] as Map<String, dynamic>? ?? const {},
  page: json['page'] as String?,
);

Map<String, dynamic> _$$UserAbortActionImplToJson(
  _$UserAbortActionImpl instance,
) => <String, dynamic>{
  'type': instance.type,
  'options': instance.options,
  'page': instance.page,
};

_$ByokConfigImpl _$$ByokConfigImplFromJson(Map<String, dynamic> json) =>
    _$ByokConfigImpl(
      type: json['type'] as String? ?? 'config',
      apiKey: json['apiKey'] as String,
      baseURL: json['baseURL'] as String?,
      model: json['model'] as String? ?? 'gpt-4o-mini',
      provider: json['provider'] as String? ?? 'openai',
    );

Map<String, dynamic> _$$ByokConfigImplToJson(_$ByokConfigImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'apiKey': instance.apiKey,
      'baseURL': instance.baseURL,
      'model': instance.model,
      'provider': instance.provider,
    };
