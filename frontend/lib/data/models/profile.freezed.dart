// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

MasteryRecord _$MasteryRecordFromJson(Map<String, dynamic> json) {
  return _MasteryRecord.fromJson(json);
}

/// @nodoc
mixin _$MasteryRecord {
  DateTime get at => throw _privateConstructorUsedError;
  MasteryLevel get from => throw _privateConstructorUsedError;
  MasteryLevel get to => throw _privateConstructorUsedError;

  /// Serializes this MasteryRecord to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MasteryRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MasteryRecordCopyWith<MasteryRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MasteryRecordCopyWith<$Res> {
  factory $MasteryRecordCopyWith(
    MasteryRecord value,
    $Res Function(MasteryRecord) then,
  ) = _$MasteryRecordCopyWithImpl<$Res, MasteryRecord>;
  @useResult
  $Res call({DateTime at, MasteryLevel from, MasteryLevel to});
}

/// @nodoc
class _$MasteryRecordCopyWithImpl<$Res, $Val extends MasteryRecord>
    implements $MasteryRecordCopyWith<$Res> {
  _$MasteryRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MasteryRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? at = null, Object? from = null, Object? to = null}) {
    return _then(
      _value.copyWith(
            at: null == at
                ? _value.at
                : at // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            from: null == from
                ? _value.from
                : from // ignore: cast_nullable_to_non_nullable
                      as MasteryLevel,
            to: null == to
                ? _value.to
                : to // ignore: cast_nullable_to_non_nullable
                      as MasteryLevel,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MasteryRecordImplCopyWith<$Res>
    implements $MasteryRecordCopyWith<$Res> {
  factory _$$MasteryRecordImplCopyWith(
    _$MasteryRecordImpl value,
    $Res Function(_$MasteryRecordImpl) then,
  ) = __$$MasteryRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime at, MasteryLevel from, MasteryLevel to});
}

/// @nodoc
class __$$MasteryRecordImplCopyWithImpl<$Res>
    extends _$MasteryRecordCopyWithImpl<$Res, _$MasteryRecordImpl>
    implements _$$MasteryRecordImplCopyWith<$Res> {
  __$$MasteryRecordImplCopyWithImpl(
    _$MasteryRecordImpl _value,
    $Res Function(_$MasteryRecordImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MasteryRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? at = null, Object? from = null, Object? to = null}) {
    return _then(
      _$MasteryRecordImpl(
        at: null == at
            ? _value.at
            : at // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        from: null == from
            ? _value.from
            : from // ignore: cast_nullable_to_non_nullable
                  as MasteryLevel,
        to: null == to
            ? _value.to
            : to // ignore: cast_nullable_to_non_nullable
                  as MasteryLevel,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MasteryRecordImpl implements _MasteryRecord {
  const _$MasteryRecordImpl({
    required this.at,
    this.from = MasteryLevel.unknown,
    required this.to,
  });

  factory _$MasteryRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$MasteryRecordImplFromJson(json);

  @override
  final DateTime at;
  @override
  @JsonKey()
  final MasteryLevel from;
  @override
  final MasteryLevel to;

  @override
  String toString() {
    return 'MasteryRecord(at: $at, from: $from, to: $to)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MasteryRecordImpl &&
            (identical(other.at, at) || other.at == at) &&
            (identical(other.from, from) || other.from == from) &&
            (identical(other.to, to) || other.to == to));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, at, from, to);

  /// Create a copy of MasteryRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MasteryRecordImplCopyWith<_$MasteryRecordImpl> get copyWith =>
      __$$MasteryRecordImplCopyWithImpl<_$MasteryRecordImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MasteryRecordImplToJson(this);
  }
}

abstract class _MasteryRecord implements MasteryRecord {
  const factory _MasteryRecord({
    required final DateTime at,
    final MasteryLevel from,
    required final MasteryLevel to,
  }) = _$MasteryRecordImpl;

  factory _MasteryRecord.fromJson(Map<String, dynamic> json) =
      _$MasteryRecordImpl.fromJson;

  @override
  DateTime get at;
  @override
  MasteryLevel get from;
  @override
  MasteryLevel get to;

  /// Create a copy of MasteryRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MasteryRecordImplCopyWith<_$MasteryRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Profile _$ProfileFromJson(Map<String, dynamic> json) {
  return _Profile.fromJson(json);
}

/// @nodoc
mixin _$Profile {
  String get topic => throw _privateConstructorUsedError;
  MasteryLevel get mastery => throw _privateConstructorUsedError;
  int get sessionCount => throw _privateConstructorUsedError;
  DateTime? get lastStudiedAt => throw _privateConstructorUsedError;
  List<Map<String, dynamic>> get masteryHistory =>
      throw _privateConstructorUsedError;
  bool get locked => throw _privateConstructorUsedError;

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProfileCopyWith<Profile> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProfileCopyWith<$Res> {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) then) =
      _$ProfileCopyWithImpl<$Res, Profile>;
  @useResult
  $Res call({
    String topic,
    MasteryLevel mastery,
    int sessionCount,
    DateTime? lastStudiedAt,
    List<Map<String, dynamic>> masteryHistory,
    bool locked,
  });
}

/// @nodoc
class _$ProfileCopyWithImpl<$Res, $Val extends Profile>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? topic = null,
    Object? mastery = null,
    Object? sessionCount = null,
    Object? lastStudiedAt = freezed,
    Object? masteryHistory = null,
    Object? locked = null,
  }) {
    return _then(
      _value.copyWith(
            topic: null == topic
                ? _value.topic
                : topic // ignore: cast_nullable_to_non_nullable
                      as String,
            mastery: null == mastery
                ? _value.mastery
                : mastery // ignore: cast_nullable_to_non_nullable
                      as MasteryLevel,
            sessionCount: null == sessionCount
                ? _value.sessionCount
                : sessionCount // ignore: cast_nullable_to_non_nullable
                      as int,
            lastStudiedAt: freezed == lastStudiedAt
                ? _value.lastStudiedAt
                : lastStudiedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            masteryHistory: null == masteryHistory
                ? _value.masteryHistory
                : masteryHistory // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>,
            locked: null == locked
                ? _value.locked
                : locked // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ProfileImplCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$$ProfileImplCopyWith(
    _$ProfileImpl value,
    $Res Function(_$ProfileImpl) then,
  ) = __$$ProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String topic,
    MasteryLevel mastery,
    int sessionCount,
    DateTime? lastStudiedAt,
    List<Map<String, dynamic>> masteryHistory,
    bool locked,
  });
}

/// @nodoc
class __$$ProfileImplCopyWithImpl<$Res>
    extends _$ProfileCopyWithImpl<$Res, _$ProfileImpl>
    implements _$$ProfileImplCopyWith<$Res> {
  __$$ProfileImplCopyWithImpl(
    _$ProfileImpl _value,
    $Res Function(_$ProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? topic = null,
    Object? mastery = null,
    Object? sessionCount = null,
    Object? lastStudiedAt = freezed,
    Object? masteryHistory = null,
    Object? locked = null,
  }) {
    return _then(
      _$ProfileImpl(
        topic: null == topic
            ? _value.topic
            : topic // ignore: cast_nullable_to_non_nullable
                  as String,
        mastery: null == mastery
            ? _value.mastery
            : mastery // ignore: cast_nullable_to_non_nullable
                  as MasteryLevel,
        sessionCount: null == sessionCount
            ? _value.sessionCount
            : sessionCount // ignore: cast_nullable_to_non_nullable
                  as int,
        lastStudiedAt: freezed == lastStudiedAt
            ? _value.lastStudiedAt
            : lastStudiedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        masteryHistory: null == masteryHistory
            ? _value._masteryHistory
            : masteryHistory // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>,
        locked: null == locked
            ? _value.locked
            : locked // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ProfileImpl implements _Profile {
  const _$ProfileImpl({
    required this.topic,
    this.mastery = MasteryLevel.unknown,
    this.sessionCount = 0,
    this.lastStudiedAt,
    final List<Map<String, dynamic>> masteryHistory = const [],
    this.locked = false,
  }) : _masteryHistory = masteryHistory;

  factory _$ProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProfileImplFromJson(json);

  @override
  final String topic;
  @override
  @JsonKey()
  final MasteryLevel mastery;
  @override
  @JsonKey()
  final int sessionCount;
  @override
  final DateTime? lastStudiedAt;
  final List<Map<String, dynamic>> _masteryHistory;
  @override
  @JsonKey()
  List<Map<String, dynamic>> get masteryHistory {
    if (_masteryHistory is EqualUnmodifiableListView) return _masteryHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_masteryHistory);
  }

  @override
  @JsonKey()
  final bool locked;

  @override
  String toString() {
    return 'Profile(topic: $topic, mastery: $mastery, sessionCount: $sessionCount, lastStudiedAt: $lastStudiedAt, masteryHistory: $masteryHistory, locked: $locked)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProfileImpl &&
            (identical(other.topic, topic) || other.topic == topic) &&
            (identical(other.mastery, mastery) || other.mastery == mastery) &&
            (identical(other.sessionCount, sessionCount) ||
                other.sessionCount == sessionCount) &&
            (identical(other.lastStudiedAt, lastStudiedAt) ||
                other.lastStudiedAt == lastStudiedAt) &&
            const DeepCollectionEquality().equals(
              other._masteryHistory,
              _masteryHistory,
            ) &&
            (identical(other.locked, locked) || other.locked == locked));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    topic,
    mastery,
    sessionCount,
    lastStudiedAt,
    const DeepCollectionEquality().hash(_masteryHistory),
    locked,
  );

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProfileImplCopyWith<_$ProfileImpl> get copyWith =>
      __$$ProfileImplCopyWithImpl<_$ProfileImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProfileImplToJson(this);
  }
}

abstract class _Profile implements Profile {
  const factory _Profile({
    required final String topic,
    final MasteryLevel mastery,
    final int sessionCount,
    final DateTime? lastStudiedAt,
    final List<Map<String, dynamic>> masteryHistory,
    final bool locked,
  }) = _$ProfileImpl;

  factory _Profile.fromJson(Map<String, dynamic> json) = _$ProfileImpl.fromJson;

  @override
  String get topic;
  @override
  MasteryLevel get mastery;
  @override
  int get sessionCount;
  @override
  DateTime? get lastStudiedAt;
  @override
  List<Map<String, dynamic>> get masteryHistory;
  @override
  bool get locked;

  /// Create a copy of Profile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProfileImplCopyWith<_$ProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
