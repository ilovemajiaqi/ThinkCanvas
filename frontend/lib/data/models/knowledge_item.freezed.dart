// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'knowledge_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

KnowledgeItem _$KnowledgeItemFromJson(Map<String, dynamic> json) {
  return _KnowledgeItem.fromJson(json);
}

/// @nodoc
mixin _$KnowledgeItem {
  String get id => throw _privateConstructorUsedError;
  String get contentSnapshot => throw _privateConstructorUsedError;
  String get sessionId => throw _privateConstructorUsedError;
  String? get topic => throw _privateConstructorUsedError;
  DateTime get adoptedAt => throw _privateConstructorUsedError;

  /// Serializes this KnowledgeItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of KnowledgeItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $KnowledgeItemCopyWith<KnowledgeItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $KnowledgeItemCopyWith<$Res> {
  factory $KnowledgeItemCopyWith(
    KnowledgeItem value,
    $Res Function(KnowledgeItem) then,
  ) = _$KnowledgeItemCopyWithImpl<$Res, KnowledgeItem>;
  @useResult
  $Res call({
    String id,
    String contentSnapshot,
    String sessionId,
    String? topic,
    DateTime adoptedAt,
  });
}

/// @nodoc
class _$KnowledgeItemCopyWithImpl<$Res, $Val extends KnowledgeItem>
    implements $KnowledgeItemCopyWith<$Res> {
  _$KnowledgeItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of KnowledgeItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? contentSnapshot = null,
    Object? sessionId = null,
    Object? topic = freezed,
    Object? adoptedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            contentSnapshot: null == contentSnapshot
                ? _value.contentSnapshot
                : contentSnapshot // ignore: cast_nullable_to_non_nullable
                      as String,
            sessionId: null == sessionId
                ? _value.sessionId
                : sessionId // ignore: cast_nullable_to_non_nullable
                      as String,
            topic: freezed == topic
                ? _value.topic
                : topic // ignore: cast_nullable_to_non_nullable
                      as String?,
            adoptedAt: null == adoptedAt
                ? _value.adoptedAt
                : adoptedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$KnowledgeItemImplCopyWith<$Res>
    implements $KnowledgeItemCopyWith<$Res> {
  factory _$$KnowledgeItemImplCopyWith(
    _$KnowledgeItemImpl value,
    $Res Function(_$KnowledgeItemImpl) then,
  ) = __$$KnowledgeItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String contentSnapshot,
    String sessionId,
    String? topic,
    DateTime adoptedAt,
  });
}

/// @nodoc
class __$$KnowledgeItemImplCopyWithImpl<$Res>
    extends _$KnowledgeItemCopyWithImpl<$Res, _$KnowledgeItemImpl>
    implements _$$KnowledgeItemImplCopyWith<$Res> {
  __$$KnowledgeItemImplCopyWithImpl(
    _$KnowledgeItemImpl _value,
    $Res Function(_$KnowledgeItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of KnowledgeItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? contentSnapshot = null,
    Object? sessionId = null,
    Object? topic = freezed,
    Object? adoptedAt = null,
  }) {
    return _then(
      _$KnowledgeItemImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        contentSnapshot: null == contentSnapshot
            ? _value.contentSnapshot
            : contentSnapshot // ignore: cast_nullable_to_non_nullable
                  as String,
        sessionId: null == sessionId
            ? _value.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        topic: freezed == topic
            ? _value.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String?,
        adoptedAt: null == adoptedAt
            ? _value.adoptedAt
            : adoptedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$KnowledgeItemImpl implements _KnowledgeItem {
  const _$KnowledgeItemImpl({
    required this.id,
    required this.contentSnapshot,
    required this.sessionId,
    this.topic,
    required this.adoptedAt,
  });

  factory _$KnowledgeItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$KnowledgeItemImplFromJson(json);

  @override
  final String id;
  @override
  final String contentSnapshot;
  @override
  final String sessionId;
  @override
  final String? topic;
  @override
  final DateTime adoptedAt;

  @override
  String toString() {
    return 'KnowledgeItem(id: $id, contentSnapshot: $contentSnapshot, sessionId: $sessionId, topic: $topic, adoptedAt: $adoptedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$KnowledgeItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.contentSnapshot, contentSnapshot) ||
                other.contentSnapshot == contentSnapshot) &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.topic, topic) || other.topic == topic) &&
            (identical(other.adoptedAt, adoptedAt) ||
                other.adoptedAt == adoptedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    contentSnapshot,
    sessionId,
    topic,
    adoptedAt,
  );

  /// Create a copy of KnowledgeItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$KnowledgeItemImplCopyWith<_$KnowledgeItemImpl> get copyWith =>
      __$$KnowledgeItemImplCopyWithImpl<_$KnowledgeItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$KnowledgeItemImplToJson(this);
  }
}

abstract class _KnowledgeItem implements KnowledgeItem {
  const factory _KnowledgeItem({
    required final String id,
    required final String contentSnapshot,
    required final String sessionId,
    final String? topic,
    required final DateTime adoptedAt,
  }) = _$KnowledgeItemImpl;

  factory _KnowledgeItem.fromJson(Map<String, dynamic> json) =
      _$KnowledgeItemImpl.fromJson;

  @override
  String get id;
  @override
  String get contentSnapshot;
  @override
  String get sessionId;
  @override
  String? get topic;
  @override
  DateTime get adoptedAt;

  /// Create a copy of KnowledgeItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$KnowledgeItemImplCopyWith<_$KnowledgeItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
