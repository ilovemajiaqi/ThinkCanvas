// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ChatMeta _$ChatMetaFromJson(Map<String, dynamic> json) {
  return _ChatMeta.fromJson(json);
}

/// @nodoc
mixin _$ChatMeta {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get createdAt => throw _privateConstructorUsedError;
  String? get updatedAt => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;

  /// Serializes this ChatMeta to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChatMetaCopyWith<ChatMeta> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatMetaCopyWith<$Res> {
  factory $ChatMetaCopyWith(ChatMeta value, $Res Function(ChatMeta) then) =
      _$ChatMetaCopyWithImpl<$Res, ChatMeta>;
  @useResult
  $Res call({
    String id,
    String title,
    String? createdAt,
    String? updatedAt,
    String status,
  });
}

/// @nodoc
class _$ChatMetaCopyWithImpl<$Res, $Val extends ChatMeta>
    implements $ChatMetaCopyWith<$Res> {
  _$ChatMetaCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? status = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as String?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChatMetaImplCopyWith<$Res>
    implements $ChatMetaCopyWith<$Res> {
  factory _$$ChatMetaImplCopyWith(
    _$ChatMetaImpl value,
    $Res Function(_$ChatMetaImpl) then,
  ) = __$$ChatMetaImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? createdAt,
    String? updatedAt,
    String status,
  });
}

/// @nodoc
class __$$ChatMetaImplCopyWithImpl<$Res>
    extends _$ChatMetaCopyWithImpl<$Res, _$ChatMetaImpl>
    implements _$$ChatMetaImplCopyWith<$Res> {
  __$$ChatMetaImplCopyWithImpl(
    _$ChatMetaImpl _value,
    $Res Function(_$ChatMetaImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? status = null,
  }) {
    return _then(
      _$ChatMetaImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as String?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatMetaImpl implements _ChatMeta {
  const _$ChatMetaImpl({
    required this.id,
    required this.title,
    this.createdAt,
    this.updatedAt,
    this.status = 'pending',
  });

  factory _$ChatMetaImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatMetaImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? createdAt;
  @override
  final String? updatedAt;
  @override
  @JsonKey()
  final String status;

  @override
  String toString() {
    return 'ChatMeta(id: $id, title: $title, createdAt: $createdAt, updatedAt: $updatedAt, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatMetaImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, title, createdAt, updatedAt, status);

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatMetaImplCopyWith<_$ChatMetaImpl> get copyWith =>
      __$$ChatMetaImplCopyWithImpl<_$ChatMetaImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatMetaImplToJson(this);
  }
}

abstract class _ChatMeta implements ChatMeta {
  const factory _ChatMeta({
    required final String id,
    required final String title,
    final String? createdAt,
    final String? updatedAt,
    final String status,
  }) = _$ChatMetaImpl;

  factory _ChatMeta.fromJson(Map<String, dynamic> json) =
      _$ChatMetaImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get createdAt;
  @override
  String? get updatedAt;
  @override
  String get status;

  /// Create a copy of ChatMeta
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChatMetaImplCopyWith<_$ChatMetaImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChatFull _$ChatFullFromJson(Map<String, dynamic> json) {
  return _ChatFull.fromJson(json);
}

/// @nodoc
mixin _$ChatFull {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get createdAt => throw _privateConstructorUsedError;
  String? get updatedAt => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  List<Page> get pages => throw _privateConstructorUsedError;
  List<Map<String, dynamic>> get messages => throw _privateConstructorUsedError;
  Map<String, dynamic> get context => throw _privateConstructorUsedError;

  /// Serializes this ChatFull to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChatFull
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChatFullCopyWith<ChatFull> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatFullCopyWith<$Res> {
  factory $ChatFullCopyWith(ChatFull value, $Res Function(ChatFull) then) =
      _$ChatFullCopyWithImpl<$Res, ChatFull>;
  @useResult
  $Res call({
    String id,
    String title,
    String? createdAt,
    String? updatedAt,
    String status,
    List<Page> pages,
    List<Map<String, dynamic>> messages,
    Map<String, dynamic> context,
  });
}

/// @nodoc
class _$ChatFullCopyWithImpl<$Res, $Val extends ChatFull>
    implements $ChatFullCopyWith<$Res> {
  _$ChatFullCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChatFull
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? status = null,
    Object? pages = null,
    Object? messages = null,
    Object? context = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as String?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            pages: null == pages
                ? _value.pages
                : pages // ignore: cast_nullable_to_non_nullable
                      as List<Page>,
            messages: null == messages
                ? _value.messages
                : messages // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>,
            context: null == context
                ? _value.context
                : context // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChatFullImplCopyWith<$Res>
    implements $ChatFullCopyWith<$Res> {
  factory _$$ChatFullImplCopyWith(
    _$ChatFullImpl value,
    $Res Function(_$ChatFullImpl) then,
  ) = __$$ChatFullImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? createdAt,
    String? updatedAt,
    String status,
    List<Page> pages,
    List<Map<String, dynamic>> messages,
    Map<String, dynamic> context,
  });
}

/// @nodoc
class __$$ChatFullImplCopyWithImpl<$Res>
    extends _$ChatFullCopyWithImpl<$Res, _$ChatFullImpl>
    implements _$$ChatFullImplCopyWith<$Res> {
  __$$ChatFullImplCopyWithImpl(
    _$ChatFullImpl _value,
    $Res Function(_$ChatFullImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChatFull
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? status = null,
    Object? pages = null,
    Object? messages = null,
    Object? context = null,
  }) {
    return _then(
      _$ChatFullImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as String?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        pages: null == pages
            ? _value._pages
            : pages // ignore: cast_nullable_to_non_nullable
                  as List<Page>,
        messages: null == messages
            ? _value._messages
            : messages // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>,
        context: null == context
            ? _value._context
            : context // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatFullImpl implements _ChatFull {
  const _$ChatFullImpl({
    required this.id,
    required this.title,
    this.createdAt,
    this.updatedAt,
    this.status = 'pending',
    final List<Page> pages = const [],
    final List<Map<String, dynamic>> messages = const [],
    final Map<String, dynamic> context = const {},
  }) : _pages = pages,
       _messages = messages,
       _context = context;

  factory _$ChatFullImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatFullImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? createdAt;
  @override
  final String? updatedAt;
  @override
  @JsonKey()
  final String status;
  final List<Page> _pages;
  @override
  @JsonKey()
  List<Page> get pages {
    if (_pages is EqualUnmodifiableListView) return _pages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_pages);
  }

  final List<Map<String, dynamic>> _messages;
  @override
  @JsonKey()
  List<Map<String, dynamic>> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  final Map<String, dynamic> _context;
  @override
  @JsonKey()
  Map<String, dynamic> get context {
    if (_context is EqualUnmodifiableMapView) return _context;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_context);
  }

  @override
  String toString() {
    return 'ChatFull(id: $id, title: $title, createdAt: $createdAt, updatedAt: $updatedAt, status: $status, pages: $pages, messages: $messages, context: $context)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatFullImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._pages, _pages) &&
            const DeepCollectionEquality().equals(other._messages, _messages) &&
            const DeepCollectionEquality().equals(other._context, _context));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    createdAt,
    updatedAt,
    status,
    const DeepCollectionEquality().hash(_pages),
    const DeepCollectionEquality().hash(_messages),
    const DeepCollectionEquality().hash(_context),
  );

  /// Create a copy of ChatFull
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatFullImplCopyWith<_$ChatFullImpl> get copyWith =>
      __$$ChatFullImplCopyWithImpl<_$ChatFullImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatFullImplToJson(this);
  }
}

abstract class _ChatFull implements ChatFull {
  const factory _ChatFull({
    required final String id,
    required final String title,
    final String? createdAt,
    final String? updatedAt,
    final String status,
    final List<Page> pages,
    final List<Map<String, dynamic>> messages,
    final Map<String, dynamic> context,
  }) = _$ChatFullImpl;

  factory _ChatFull.fromJson(Map<String, dynamic> json) =
      _$ChatFullImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get createdAt;
  @override
  String? get updatedAt;
  @override
  String get status;
  @override
  List<Page> get pages;
  @override
  List<Map<String, dynamic>> get messages;
  @override
  Map<String, dynamic> get context;

  /// Create a copy of ChatFull
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChatFullImplCopyWith<_$ChatFullImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
