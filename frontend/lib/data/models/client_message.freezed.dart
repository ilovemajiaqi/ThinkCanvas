// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

UserMessage _$UserMessageFromJson(Map<String, dynamic> json) {
  return _UserMessage.fromJson(json);
}

/// @nodoc
mixin _$UserMessage {
  String get type => throw _privateConstructorUsedError;
  String get id => throw _privateConstructorUsedError;
  String get text => throw _privateConstructorUsedError;
  List<Map<String, dynamic>> get resources =>
      throw _privateConstructorUsedError;

  /// Serializes this UserMessage to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserMessageCopyWith<UserMessage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserMessageCopyWith<$Res> {
  factory $UserMessageCopyWith(
    UserMessage value,
    $Res Function(UserMessage) then,
  ) = _$UserMessageCopyWithImpl<$Res, UserMessage>;
  @useResult
  $Res call({
    String type,
    String id,
    String text,
    List<Map<String, dynamic>> resources,
  });
}

/// @nodoc
class _$UserMessageCopyWithImpl<$Res, $Val extends UserMessage>
    implements $UserMessageCopyWith<$Res> {
  _$UserMessageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? id = null,
    Object? text = null,
    Object? resources = null,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            text: null == text
                ? _value.text
                : text // ignore: cast_nullable_to_non_nullable
                      as String,
            resources: null == resources
                ? _value.resources
                : resources // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UserMessageImplCopyWith<$Res>
    implements $UserMessageCopyWith<$Res> {
  factory _$$UserMessageImplCopyWith(
    _$UserMessageImpl value,
    $Res Function(_$UserMessageImpl) then,
  ) = __$$UserMessageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String type,
    String id,
    String text,
    List<Map<String, dynamic>> resources,
  });
}

/// @nodoc
class __$$UserMessageImplCopyWithImpl<$Res>
    extends _$UserMessageCopyWithImpl<$Res, _$UserMessageImpl>
    implements _$$UserMessageImplCopyWith<$Res> {
  __$$UserMessageImplCopyWithImpl(
    _$UserMessageImpl _value,
    $Res Function(_$UserMessageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? id = null,
    Object? text = null,
    Object? resources = null,
  }) {
    return _then(
      _$UserMessageImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        text: null == text
            ? _value.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
        resources: null == resources
            ? _value._resources
            : resources // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$UserMessageImpl implements _UserMessage {
  const _$UserMessageImpl({
    this.type = MessageType.user,
    required this.id,
    required this.text,
    final List<Map<String, dynamic>> resources = const [],
  }) : _resources = resources;

  factory _$UserMessageImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserMessageImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String id;
  @override
  final String text;
  final List<Map<String, dynamic>> _resources;
  @override
  @JsonKey()
  List<Map<String, dynamic>> get resources {
    if (_resources is EqualUnmodifiableListView) return _resources;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_resources);
  }

  @override
  String toString() {
    return 'UserMessage(type: $type, id: $id, text: $text, resources: $resources)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserMessageImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.text, text) || other.text == text) &&
            const DeepCollectionEquality().equals(
              other._resources,
              _resources,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    id,
    text,
    const DeepCollectionEquality().hash(_resources),
  );

  /// Create a copy of UserMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserMessageImplCopyWith<_$UserMessageImpl> get copyWith =>
      __$$UserMessageImplCopyWithImpl<_$UserMessageImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserMessageImplToJson(this);
  }
}

abstract class _UserMessage implements UserMessage {
  const factory _UserMessage({
    final String type,
    required final String id,
    required final String text,
    final List<Map<String, dynamic>> resources,
  }) = _$UserMessageImpl;

  factory _UserMessage.fromJson(Map<String, dynamic> json) =
      _$UserMessageImpl.fromJson;

  @override
  String get type;
  @override
  String get id;
  @override
  String get text;
  @override
  List<Map<String, dynamic>> get resources;

  /// Create a copy of UserMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserMessageImplCopyWith<_$UserMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AgentMessage _$AgentMessageFromJson(Map<String, dynamic> json) {
  return _AgentMessage.fromJson(json);
}

/// @nodoc
mixin _$AgentMessage {
  String get type => throw _privateConstructorUsedError;
  String get id => throw _privateConstructorUsedError;
  String get text => throw _privateConstructorUsedError;

  /// Serializes this AgentMessage to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AgentMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AgentMessageCopyWith<AgentMessage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AgentMessageCopyWith<$Res> {
  factory $AgentMessageCopyWith(
    AgentMessage value,
    $Res Function(AgentMessage) then,
  ) = _$AgentMessageCopyWithImpl<$Res, AgentMessage>;
  @useResult
  $Res call({String type, String id, String text});
}

/// @nodoc
class _$AgentMessageCopyWithImpl<$Res, $Val extends AgentMessage>
    implements $AgentMessageCopyWith<$Res> {
  _$AgentMessageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AgentMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? id = null, Object? text = null}) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            text: null == text
                ? _value.text
                : text // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AgentMessageImplCopyWith<$Res>
    implements $AgentMessageCopyWith<$Res> {
  factory _$$AgentMessageImplCopyWith(
    _$AgentMessageImpl value,
    $Res Function(_$AgentMessageImpl) then,
  ) = __$$AgentMessageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, String id, String text});
}

/// @nodoc
class __$$AgentMessageImplCopyWithImpl<$Res>
    extends _$AgentMessageCopyWithImpl<$Res, _$AgentMessageImpl>
    implements _$$AgentMessageImplCopyWith<$Res> {
  __$$AgentMessageImplCopyWithImpl(
    _$AgentMessageImpl _value,
    $Res Function(_$AgentMessageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AgentMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? id = null, Object? text = null}) {
    return _then(
      _$AgentMessageImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        text: null == text
            ? _value.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AgentMessageImpl implements _AgentMessage {
  const _$AgentMessageImpl({
    this.type = MessageType.agent,
    required this.id,
    this.text = '',
  });

  factory _$AgentMessageImpl.fromJson(Map<String, dynamic> json) =>
      _$$AgentMessageImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String id;
  @override
  @JsonKey()
  final String text;

  @override
  String toString() {
    return 'AgentMessage(type: $type, id: $id, text: $text)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AgentMessageImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.text, text) || other.text == text));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, type, id, text);

  /// Create a copy of AgentMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AgentMessageImplCopyWith<_$AgentMessageImpl> get copyWith =>
      __$$AgentMessageImplCopyWithImpl<_$AgentMessageImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AgentMessageImplToJson(this);
  }
}

abstract class _AgentMessage implements AgentMessage {
  const factory _AgentMessage({
    final String type,
    required final String id,
    final String text,
  }) = _$AgentMessageImpl;

  factory _AgentMessage.fromJson(Map<String, dynamic> json) =
      _$AgentMessageImpl.fromJson;

  @override
  String get type;
  @override
  String get id;
  @override
  String get text;

  /// Create a copy of AgentMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AgentMessageImplCopyWith<_$AgentMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PageCreateMessage _$PageCreateMessageFromJson(Map<String, dynamic> json) {
  return _PageCreateMessage.fromJson(json);
}

/// @nodoc
mixin _$PageCreateMessage {
  String get type => throw _privateConstructorUsedError;
  String get id => throw _privateConstructorUsedError;
  Page get page => throw _privateConstructorUsedError;

  /// Serializes this PageCreateMessage to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PageCreateMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PageCreateMessageCopyWith<PageCreateMessage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PageCreateMessageCopyWith<$Res> {
  factory $PageCreateMessageCopyWith(
    PageCreateMessage value,
    $Res Function(PageCreateMessage) then,
  ) = _$PageCreateMessageCopyWithImpl<$Res, PageCreateMessage>;
  @useResult
  $Res call({String type, String id, Page page});

  $PageCopyWith<$Res> get page;
}

/// @nodoc
class _$PageCreateMessageCopyWithImpl<$Res, $Val extends PageCreateMessage>
    implements $PageCreateMessageCopyWith<$Res> {
  _$PageCreateMessageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PageCreateMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? id = null, Object? page = null}) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            page: null == page
                ? _value.page
                : page // ignore: cast_nullable_to_non_nullable
                      as Page,
          )
          as $Val,
    );
  }

  /// Create a copy of PageCreateMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PageCopyWith<$Res> get page {
    return $PageCopyWith<$Res>(_value.page, (value) {
      return _then(_value.copyWith(page: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$PageCreateMessageImplCopyWith<$Res>
    implements $PageCreateMessageCopyWith<$Res> {
  factory _$$PageCreateMessageImplCopyWith(
    _$PageCreateMessageImpl value,
    $Res Function(_$PageCreateMessageImpl) then,
  ) = __$$PageCreateMessageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, String id, Page page});

  @override
  $PageCopyWith<$Res> get page;
}

/// @nodoc
class __$$PageCreateMessageImplCopyWithImpl<$Res>
    extends _$PageCreateMessageCopyWithImpl<$Res, _$PageCreateMessageImpl>
    implements _$$PageCreateMessageImplCopyWith<$Res> {
  __$$PageCreateMessageImplCopyWithImpl(
    _$PageCreateMessageImpl _value,
    $Res Function(_$PageCreateMessageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PageCreateMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? id = null, Object? page = null}) {
    return _then(
      _$PageCreateMessageImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        page: null == page
            ? _value.page
            : page // ignore: cast_nullable_to_non_nullable
                  as Page,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PageCreateMessageImpl implements _PageCreateMessage {
  const _$PageCreateMessageImpl({
    this.type = MessageType.pageCreate,
    required this.id,
    required this.page,
  });

  factory _$PageCreateMessageImpl.fromJson(Map<String, dynamic> json) =>
      _$$PageCreateMessageImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String id;
  @override
  final Page page;

  @override
  String toString() {
    return 'PageCreateMessage(type: $type, id: $id, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PageCreateMessageImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, type, id, page);

  /// Create a copy of PageCreateMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PageCreateMessageImplCopyWith<_$PageCreateMessageImpl> get copyWith =>
      __$$PageCreateMessageImplCopyWithImpl<_$PageCreateMessageImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PageCreateMessageImplToJson(this);
  }
}

abstract class _PageCreateMessage implements PageCreateMessage {
  const factory _PageCreateMessage({
    final String type,
    required final String id,
    required final Page page,
  }) = _$PageCreateMessageImpl;

  factory _PageCreateMessage.fromJson(Map<String, dynamic> json) =
      _$PageCreateMessageImpl.fromJson;

  @override
  String get type;
  @override
  String get id;
  @override
  Page get page;

  /// Create a copy of PageCreateMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PageCreateMessageImplCopyWith<_$PageCreateMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DelayedMessage _$DelayedMessageFromJson(Map<String, dynamic> json) {
  return _DelayedMessage.fromJson(json);
}

/// @nodoc
mixin _$DelayedMessage {
  String get type =>
      throw _privateConstructorUsedError; // plan | note | mermaid | ggb
  String get id => throw _privateConstructorUsedError;
  String get taskId => throw _privateConstructorUsedError;
  bool get running => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this DelayedMessage to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DelayedMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DelayedMessageCopyWith<DelayedMessage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DelayedMessageCopyWith<$Res> {
  factory $DelayedMessageCopyWith(
    DelayedMessage value,
    $Res Function(DelayedMessage) then,
  ) = _$DelayedMessageCopyWithImpl<$Res, DelayedMessage>;
  @useResult
  $Res call({
    String type,
    String id,
    String taskId,
    bool running,
    String content,
    String? page,
  });
}

/// @nodoc
class _$DelayedMessageCopyWithImpl<$Res, $Val extends DelayedMessage>
    implements $DelayedMessageCopyWith<$Res> {
  _$DelayedMessageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DelayedMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? id = null,
    Object? taskId = null,
    Object? running = null,
    Object? content = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            taskId: null == taskId
                ? _value.taskId
                : taskId // ignore: cast_nullable_to_non_nullable
                      as String,
            running: null == running
                ? _value.running
                : running // ignore: cast_nullable_to_non_nullable
                      as bool,
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            page: freezed == page
                ? _value.page
                : page // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DelayedMessageImplCopyWith<$Res>
    implements $DelayedMessageCopyWith<$Res> {
  factory _$$DelayedMessageImplCopyWith(
    _$DelayedMessageImpl value,
    $Res Function(_$DelayedMessageImpl) then,
  ) = __$$DelayedMessageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String type,
    String id,
    String taskId,
    bool running,
    String content,
    String? page,
  });
}

/// @nodoc
class __$$DelayedMessageImplCopyWithImpl<$Res>
    extends _$DelayedMessageCopyWithImpl<$Res, _$DelayedMessageImpl>
    implements _$$DelayedMessageImplCopyWith<$Res> {
  __$$DelayedMessageImplCopyWithImpl(
    _$DelayedMessageImpl _value,
    $Res Function(_$DelayedMessageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DelayedMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? id = null,
    Object? taskId = null,
    Object? running = null,
    Object? content = null,
    Object? page = freezed,
  }) {
    return _then(
      _$DelayedMessageImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        taskId: null == taskId
            ? _value.taskId
            : taskId // ignore: cast_nullable_to_non_nullable
                  as String,
        running: null == running
            ? _value.running
            : running // ignore: cast_nullable_to_non_nullable
                  as bool,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        page: freezed == page
            ? _value.page
            : page // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DelayedMessageImpl implements _DelayedMessage {
  const _$DelayedMessageImpl({
    required this.type,
    required this.id,
    required this.taskId,
    this.running = true,
    this.content = '',
    this.page,
  });

  factory _$DelayedMessageImpl.fromJson(Map<String, dynamic> json) =>
      _$$DelayedMessageImplFromJson(json);

  @override
  final String type;
  // plan | note | mermaid | ggb
  @override
  final String id;
  @override
  final String taskId;
  @override
  @JsonKey()
  final bool running;
  @override
  @JsonKey()
  final String content;
  @override
  final String? page;

  @override
  String toString() {
    return 'DelayedMessage(type: $type, id: $id, taskId: $taskId, running: $running, content: $content, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DelayedMessageImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.running, running) || other.running == running) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, type, id, taskId, running, content, page);

  /// Create a copy of DelayedMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DelayedMessageImplCopyWith<_$DelayedMessageImpl> get copyWith =>
      __$$DelayedMessageImplCopyWithImpl<_$DelayedMessageImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$DelayedMessageImplToJson(this);
  }
}

abstract class _DelayedMessage implements DelayedMessage {
  const factory _DelayedMessage({
    required final String type,
    required final String id,
    required final String taskId,
    final bool running,
    final String content,
    final String? page,
  }) = _$DelayedMessageImpl;

  factory _DelayedMessage.fromJson(Map<String, dynamic> json) =
      _$DelayedMessageImpl.fromJson;

  @override
  String get type; // plan | note | mermaid | ggb
  @override
  String get id;
  @override
  String get taskId;
  @override
  bool get running;
  @override
  String get content;
  @override
  String? get page;

  /// Create a copy of DelayedMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DelayedMessageImplCopyWith<_$DelayedMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ErrorMessage _$ErrorMessageFromJson(Map<String, dynamic> json) {
  return _ErrorMessage.fromJson(json);
}

/// @nodoc
mixin _$ErrorMessage {
  String get type => throw _privateConstructorUsedError;
  String get id => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;

  /// Serializes this ErrorMessage to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ErrorMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ErrorMessageCopyWith<ErrorMessage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ErrorMessageCopyWith<$Res> {
  factory $ErrorMessageCopyWith(
    ErrorMessage value,
    $Res Function(ErrorMessage) then,
  ) = _$ErrorMessageCopyWithImpl<$Res, ErrorMessage>;
  @useResult
  $Res call({String type, String id, String message});
}

/// @nodoc
class _$ErrorMessageCopyWithImpl<$Res, $Val extends ErrorMessage>
    implements $ErrorMessageCopyWith<$Res> {
  _$ErrorMessageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ErrorMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? id = null, Object? message = null}) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            message: null == message
                ? _value.message
                : message // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ErrorMessageImplCopyWith<$Res>
    implements $ErrorMessageCopyWith<$Res> {
  factory _$$ErrorMessageImplCopyWith(
    _$ErrorMessageImpl value,
    $Res Function(_$ErrorMessageImpl) then,
  ) = __$$ErrorMessageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, String id, String message});
}

/// @nodoc
class __$$ErrorMessageImplCopyWithImpl<$Res>
    extends _$ErrorMessageCopyWithImpl<$Res, _$ErrorMessageImpl>
    implements _$$ErrorMessageImplCopyWith<$Res> {
  __$$ErrorMessageImplCopyWithImpl(
    _$ErrorMessageImpl _value,
    $Res Function(_$ErrorMessageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ErrorMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? id = null, Object? message = null}) {
    return _then(
      _$ErrorMessageImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ErrorMessageImpl implements _ErrorMessage {
  const _$ErrorMessageImpl({
    this.type = MessageType.error,
    required this.id,
    required this.message,
  });

  factory _$ErrorMessageImpl.fromJson(Map<String, dynamic> json) =>
      _$$ErrorMessageImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String id;
  @override
  final String message;

  @override
  String toString() {
    return 'ErrorMessage(type: $type, id: $id, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorMessageImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.message, message) || other.message == message));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, type, id, message);

  /// Create a copy of ErrorMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorMessageImplCopyWith<_$ErrorMessageImpl> get copyWith =>
      __$$ErrorMessageImplCopyWithImpl<_$ErrorMessageImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ErrorMessageImplToJson(this);
  }
}

abstract class _ErrorMessage implements ErrorMessage {
  const factory _ErrorMessage({
    final String type,
    required final String id,
    required final String message,
  }) = _$ErrorMessageImpl;

  factory _ErrorMessage.fromJson(Map<String, dynamic> json) =
      _$ErrorMessageImpl.fromJson;

  @override
  String get type;
  @override
  String get id;
  @override
  String get message;

  /// Create a copy of ErrorMessage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ErrorMessageImplCopyWith<_$ErrorMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
