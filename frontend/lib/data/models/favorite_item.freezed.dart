// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

FavoriteItem _$FavoriteItemFromJson(Map<String, dynamic> json) {
  return _FavoriteItem.fromJson(json);
}

/// @nodoc
mixin _$FavoriteItem {
  String get id => throw _privateConstructorUsedError;
  String get sessionId => throw _privateConstructorUsedError;
  String get messageId => throw _privateConstructorUsedError;
  String get messageType => throw _privateConstructorUsedError;
  String get contentSnapshot => throw _privateConstructorUsedError;
  String? get topic => throw _privateConstructorUsedError;
  DateTime get collectedAt => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;

  /// Serializes this FavoriteItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FavoriteItemCopyWith<FavoriteItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FavoriteItemCopyWith<$Res> {
  factory $FavoriteItemCopyWith(
    FavoriteItem value,
    $Res Function(FavoriteItem) then,
  ) = _$FavoriteItemCopyWithImpl<$Res, FavoriteItem>;
  @useResult
  $Res call({
    String id,
    String sessionId,
    String messageId,
    String messageType,
    String contentSnapshot,
    String? topic,
    DateTime collectedAt,
    String status,
  });
}

/// @nodoc
class _$FavoriteItemCopyWithImpl<$Res, $Val extends FavoriteItem>
    implements $FavoriteItemCopyWith<$Res> {
  _$FavoriteItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sessionId = null,
    Object? messageId = null,
    Object? messageType = null,
    Object? contentSnapshot = null,
    Object? topic = freezed,
    Object? collectedAt = null,
    Object? status = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            sessionId: null == sessionId
                ? _value.sessionId
                : sessionId // ignore: cast_nullable_to_non_nullable
                      as String,
            messageId: null == messageId
                ? _value.messageId
                : messageId // ignore: cast_nullable_to_non_nullable
                      as String,
            messageType: null == messageType
                ? _value.messageType
                : messageType // ignore: cast_nullable_to_non_nullable
                      as String,
            contentSnapshot: null == contentSnapshot
                ? _value.contentSnapshot
                : contentSnapshot // ignore: cast_nullable_to_non_nullable
                      as String,
            topic: freezed == topic
                ? _value.topic
                : topic // ignore: cast_nullable_to_non_nullable
                      as String?,
            collectedAt: null == collectedAt
                ? _value.collectedAt
                : collectedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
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
abstract class _$$FavoriteItemImplCopyWith<$Res>
    implements $FavoriteItemCopyWith<$Res> {
  factory _$$FavoriteItemImplCopyWith(
    _$FavoriteItemImpl value,
    $Res Function(_$FavoriteItemImpl) then,
  ) = __$$FavoriteItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String sessionId,
    String messageId,
    String messageType,
    String contentSnapshot,
    String? topic,
    DateTime collectedAt,
    String status,
  });
}

/// @nodoc
class __$$FavoriteItemImplCopyWithImpl<$Res>
    extends _$FavoriteItemCopyWithImpl<$Res, _$FavoriteItemImpl>
    implements _$$FavoriteItemImplCopyWith<$Res> {
  __$$FavoriteItemImplCopyWithImpl(
    _$FavoriteItemImpl _value,
    $Res Function(_$FavoriteItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sessionId = null,
    Object? messageId = null,
    Object? messageType = null,
    Object? contentSnapshot = null,
    Object? topic = freezed,
    Object? collectedAt = null,
    Object? status = null,
  }) {
    return _then(
      _$FavoriteItemImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        sessionId: null == sessionId
            ? _value.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        messageId: null == messageId
            ? _value.messageId
            : messageId // ignore: cast_nullable_to_non_nullable
                  as String,
        messageType: null == messageType
            ? _value.messageType
            : messageType // ignore: cast_nullable_to_non_nullable
                  as String,
        contentSnapshot: null == contentSnapshot
            ? _value.contentSnapshot
            : contentSnapshot // ignore: cast_nullable_to_non_nullable
                  as String,
        topic: freezed == topic
            ? _value.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String?,
        collectedAt: null == collectedAt
            ? _value.collectedAt
            : collectedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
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
class _$FavoriteItemImpl implements _FavoriteItem {
  const _$FavoriteItemImpl({
    required this.id,
    required this.sessionId,
    required this.messageId,
    this.messageType = MessageType.user,
    required this.contentSnapshot,
    this.topic,
    required this.collectedAt,
    this.status = 'pending',
  });

  factory _$FavoriteItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$FavoriteItemImplFromJson(json);

  @override
  final String id;
  @override
  final String sessionId;
  @override
  final String messageId;
  @override
  @JsonKey()
  final String messageType;
  @override
  final String contentSnapshot;
  @override
  final String? topic;
  @override
  final DateTime collectedAt;
  @override
  @JsonKey()
  final String status;

  @override
  String toString() {
    return 'FavoriteItem(id: $id, sessionId: $sessionId, messageId: $messageId, messageType: $messageType, contentSnapshot: $contentSnapshot, topic: $topic, collectedAt: $collectedAt, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FavoriteItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.messageId, messageId) ||
                other.messageId == messageId) &&
            (identical(other.messageType, messageType) ||
                other.messageType == messageType) &&
            (identical(other.contentSnapshot, contentSnapshot) ||
                other.contentSnapshot == contentSnapshot) &&
            (identical(other.topic, topic) || other.topic == topic) &&
            (identical(other.collectedAt, collectedAt) ||
                other.collectedAt == collectedAt) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    sessionId,
    messageId,
    messageType,
    contentSnapshot,
    topic,
    collectedAt,
    status,
  );

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FavoriteItemImplCopyWith<_$FavoriteItemImpl> get copyWith =>
      __$$FavoriteItemImplCopyWithImpl<_$FavoriteItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FavoriteItemImplToJson(this);
  }
}

abstract class _FavoriteItem implements FavoriteItem {
  const factory _FavoriteItem({
    required final String id,
    required final String sessionId,
    required final String messageId,
    final String messageType,
    required final String contentSnapshot,
    final String? topic,
    required final DateTime collectedAt,
    final String status,
  }) = _$FavoriteItemImpl;

  factory _FavoriteItem.fromJson(Map<String, dynamic> json) =
      _$FavoriteItemImpl.fromJson;

  @override
  String get id;
  @override
  String get sessionId;
  @override
  String get messageId;
  @override
  String get messageType;
  @override
  String get contentSnapshot;
  @override
  String? get topic;
  @override
  DateTime get collectedAt;
  @override
  String get status;

  /// Create a copy of FavoriteItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FavoriteItemImplCopyWith<_$FavoriteItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
