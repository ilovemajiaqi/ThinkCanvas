// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'action.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

TextAction _$TextActionFromJson(Map<String, dynamic> json) {
  return _TextAction.fromJson(json);
}

/// @nodoc
mixin _$TextAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options =>
      throw _privateConstructorUsedError; // { text: str }
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this TextAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TextAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TextActionCopyWith<TextAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TextActionCopyWith<$Res> {
  factory $TextActionCopyWith(
    TextAction value,
    $Res Function(TextAction) then,
  ) = _$TextActionCopyWithImpl<$Res, TextAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class _$TextActionCopyWithImpl<$Res, $Val extends TextAction>
    implements $TextActionCopyWith<$Res> {
  _$TextActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TextAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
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
abstract class _$$TextActionImplCopyWith<$Res>
    implements $TextActionCopyWith<$Res> {
  factory _$$TextActionImplCopyWith(
    _$TextActionImpl value,
    $Res Function(_$TextActionImpl) then,
  ) = __$$TextActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class __$$TextActionImplCopyWithImpl<$Res>
    extends _$TextActionCopyWithImpl<$Res, _$TextActionImpl>
    implements _$$TextActionImplCopyWith<$Res> {
  __$$TextActionImplCopyWithImpl(
    _$TextActionImpl _value,
    $Res Function(_$TextActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TextAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$TextActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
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
class _$TextActionImpl implements _TextAction {
  const _$TextActionImpl({
    this.type = 'text',
    required final Map<String, dynamic> options,
    this.page,
  }) : _options = options;

  factory _$TextActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$TextActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  // { text: str }
  @override
  final String? page;

  @override
  String toString() {
    return 'TextAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TextActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of TextAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TextActionImplCopyWith<_$TextActionImpl> get copyWith =>
      __$$TextActionImplCopyWithImpl<_$TextActionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TextActionImplToJson(this);
  }
}

abstract class _TextAction implements TextAction {
  const factory _TextAction({
    final String type,
    required final Map<String, dynamic> options,
    final String? page,
  }) = _$TextActionImpl;

  factory _TextAction.fromJson(Map<String, dynamic> json) =
      _$TextActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options; // { text: str }
  @override
  String? get page;

  /// Create a copy of TextAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TextActionImplCopyWith<_$TextActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PageCreateAction _$PageCreateActionFromJson(Map<String, dynamic> json) {
  return _PageCreateAction.fromJson(json);
}

/// @nodoc
mixin _$PageCreateAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options =>
      throw _privateConstructorUsedError; // { page: Page }
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this PageCreateAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PageCreateAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PageCreateActionCopyWith<PageCreateAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PageCreateActionCopyWith<$Res> {
  factory $PageCreateActionCopyWith(
    PageCreateAction value,
    $Res Function(PageCreateAction) then,
  ) = _$PageCreateActionCopyWithImpl<$Res, PageCreateAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class _$PageCreateActionCopyWithImpl<$Res, $Val extends PageCreateAction>
    implements $PageCreateActionCopyWith<$Res> {
  _$PageCreateActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PageCreateAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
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
abstract class _$$PageCreateActionImplCopyWith<$Res>
    implements $PageCreateActionCopyWith<$Res> {
  factory _$$PageCreateActionImplCopyWith(
    _$PageCreateActionImpl value,
    $Res Function(_$PageCreateActionImpl) then,
  ) = __$$PageCreateActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class __$$PageCreateActionImplCopyWithImpl<$Res>
    extends _$PageCreateActionCopyWithImpl<$Res, _$PageCreateActionImpl>
    implements _$$PageCreateActionImplCopyWith<$Res> {
  __$$PageCreateActionImplCopyWithImpl(
    _$PageCreateActionImpl _value,
    $Res Function(_$PageCreateActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PageCreateAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$PageCreateActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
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
class _$PageCreateActionImpl implements _PageCreateAction {
  const _$PageCreateActionImpl({
    this.type = 'page-create',
    required final Map<String, dynamic> options,
    this.page,
  }) : _options = options;

  factory _$PageCreateActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$PageCreateActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  // { page: Page }
  @override
  final String? page;

  @override
  String toString() {
    return 'PageCreateAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PageCreateActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of PageCreateAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PageCreateActionImplCopyWith<_$PageCreateActionImpl> get copyWith =>
      __$$PageCreateActionImplCopyWithImpl<_$PageCreateActionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PageCreateActionImplToJson(this);
  }
}

abstract class _PageCreateAction implements PageCreateAction {
  const factory _PageCreateAction({
    final String type,
    required final Map<String, dynamic> options,
    final String? page,
  }) = _$PageCreateActionImpl;

  factory _PageCreateAction.fromJson(Map<String, dynamic> json) =
      _$PageCreateActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options; // { page: Page }
  @override
  String? get page;

  /// Create a copy of PageCreateAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PageCreateActionImplCopyWith<_$PageCreateActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

EndAction _$EndActionFromJson(Map<String, dynamic> json) {
  return _EndAction.fromJson(json);
}

/// @nodoc
mixin _$EndAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options => throw _privateConstructorUsedError;
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this EndAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EndAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EndActionCopyWith<EndAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EndActionCopyWith<$Res> {
  factory $EndActionCopyWith(EndAction value, $Res Function(EndAction) then) =
      _$EndActionCopyWithImpl<$Res, EndAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class _$EndActionCopyWithImpl<$Res, $Val extends EndAction>
    implements $EndActionCopyWith<$Res> {
  _$EndActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EndAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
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
abstract class _$$EndActionImplCopyWith<$Res>
    implements $EndActionCopyWith<$Res> {
  factory _$$EndActionImplCopyWith(
    _$EndActionImpl value,
    $Res Function(_$EndActionImpl) then,
  ) = __$$EndActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class __$$EndActionImplCopyWithImpl<$Res>
    extends _$EndActionCopyWithImpl<$Res, _$EndActionImpl>
    implements _$$EndActionImplCopyWith<$Res> {
  __$$EndActionImplCopyWithImpl(
    _$EndActionImpl _value,
    $Res Function(_$EndActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EndAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$EndActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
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
class _$EndActionImpl implements _EndAction {
  const _$EndActionImpl({
    this.type = 'end',
    final Map<String, dynamic> options = const {},
    this.page,
  }) : _options = options;

  factory _$EndActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$EndActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  @JsonKey()
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  @override
  final String? page;

  @override
  String toString() {
    return 'EndAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EndActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of EndAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EndActionImplCopyWith<_$EndActionImpl> get copyWith =>
      __$$EndActionImplCopyWithImpl<_$EndActionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EndActionImplToJson(this);
  }
}

abstract class _EndAction implements EndAction {
  const factory _EndAction({
    final String type,
    final Map<String, dynamic> options,
    final String? page,
  }) = _$EndActionImpl;

  factory _EndAction.fromJson(Map<String, dynamic> json) =
      _$EndActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options;
  @override
  String? get page;

  /// Create a copy of EndAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EndActionImplCopyWith<_$EndActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ErrorAction _$ErrorActionFromJson(Map<String, dynamic> json) {
  return _ErrorAction.fromJson(json);
}

/// @nodoc
mixin _$ErrorAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options =>
      throw _privateConstructorUsedError; // { message: str }
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this ErrorAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ErrorAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ErrorActionCopyWith<ErrorAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ErrorActionCopyWith<$Res> {
  factory $ErrorActionCopyWith(
    ErrorAction value,
    $Res Function(ErrorAction) then,
  ) = _$ErrorActionCopyWithImpl<$Res, ErrorAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class _$ErrorActionCopyWithImpl<$Res, $Val extends ErrorAction>
    implements $ErrorActionCopyWith<$Res> {
  _$ErrorActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ErrorAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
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
abstract class _$$ErrorActionImplCopyWith<$Res>
    implements $ErrorActionCopyWith<$Res> {
  factory _$$ErrorActionImplCopyWith(
    _$ErrorActionImpl value,
    $Res Function(_$ErrorActionImpl) then,
  ) = __$$ErrorActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class __$$ErrorActionImplCopyWithImpl<$Res>
    extends _$ErrorActionCopyWithImpl<$Res, _$ErrorActionImpl>
    implements _$$ErrorActionImplCopyWith<$Res> {
  __$$ErrorActionImplCopyWithImpl(
    _$ErrorActionImpl _value,
    $Res Function(_$ErrorActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ErrorAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$ErrorActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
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
class _$ErrorActionImpl implements _ErrorAction {
  const _$ErrorActionImpl({
    this.type = 'error',
    required final Map<String, dynamic> options,
    this.page,
  }) : _options = options;

  factory _$ErrorActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$ErrorActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  // { message: str }
  @override
  final String? page;

  @override
  String toString() {
    return 'ErrorAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of ErrorAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorActionImplCopyWith<_$ErrorActionImpl> get copyWith =>
      __$$ErrorActionImplCopyWithImpl<_$ErrorActionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ErrorActionImplToJson(this);
  }
}

abstract class _ErrorAction implements ErrorAction {
  const factory _ErrorAction({
    final String type,
    required final Map<String, dynamic> options,
    final String? page,
  }) = _$ErrorActionImpl;

  factory _ErrorAction.fromJson(Map<String, dynamic> json) =
      _$ErrorActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options; // { message: str }
  @override
  String? get page;

  /// Create a copy of ErrorAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ErrorActionImplCopyWith<_$ErrorActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskAction _$TaskActionFromJson(Map<String, dynamic> json) {
  return _TaskAction.fromJson(json);
}

/// @nodoc
mixin _$TaskAction {
  String get type => throw _privateConstructorUsedError;
  String get taskId => throw _privateConstructorUsedError;
  String get taskType =>
      throw _privateConstructorUsedError; // "plan" | "note" | "mermaid" | "ggb"
  Map<String, dynamic> get options => throw _privateConstructorUsedError;
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this TaskAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskActionCopyWith<TaskAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskActionCopyWith<$Res> {
  factory $TaskActionCopyWith(
    TaskAction value,
    $Res Function(TaskAction) then,
  ) = _$TaskActionCopyWithImpl<$Res, TaskAction>;
  @useResult
  $Res call({
    String type,
    String taskId,
    String taskType,
    Map<String, dynamic> options,
    String? page,
  });
}

/// @nodoc
class _$TaskActionCopyWithImpl<$Res, $Val extends TaskAction>
    implements $TaskActionCopyWith<$Res> {
  _$TaskActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? taskId = null,
    Object? taskType = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            taskId: null == taskId
                ? _value.taskId
                : taskId // ignore: cast_nullable_to_non_nullable
                      as String,
            taskType: null == taskType
                ? _value.taskType
                : taskType // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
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
abstract class _$$TaskActionImplCopyWith<$Res>
    implements $TaskActionCopyWith<$Res> {
  factory _$$TaskActionImplCopyWith(
    _$TaskActionImpl value,
    $Res Function(_$TaskActionImpl) then,
  ) = __$$TaskActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String type,
    String taskId,
    String taskType,
    Map<String, dynamic> options,
    String? page,
  });
}

/// @nodoc
class __$$TaskActionImplCopyWithImpl<$Res>
    extends _$TaskActionCopyWithImpl<$Res, _$TaskActionImpl>
    implements _$$TaskActionImplCopyWith<$Res> {
  __$$TaskActionImplCopyWithImpl(
    _$TaskActionImpl _value,
    $Res Function(_$TaskActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? taskId = null,
    Object? taskType = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$TaskActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        taskId: null == taskId
            ? _value.taskId
            : taskId // ignore: cast_nullable_to_non_nullable
                  as String,
        taskType: null == taskType
            ? _value.taskType
            : taskType // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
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
class _$TaskActionImpl implements _TaskAction {
  const _$TaskActionImpl({
    this.type = 'task',
    required this.taskId,
    required this.taskType,
    final Map<String, dynamic> options = const {},
    this.page,
  }) : _options = options;

  factory _$TaskActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String taskId;
  @override
  final String taskType;
  // "plan" | "note" | "mermaid" | "ggb"
  final Map<String, dynamic> _options;
  // "plan" | "note" | "mermaid" | "ggb"
  @override
  @JsonKey()
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  @override
  final String? page;

  @override
  String toString() {
    return 'TaskAction(type: $type, taskId: $taskId, taskType: $taskType, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.taskType, taskType) ||
                other.taskType == taskType) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    taskId,
    taskType,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of TaskAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskActionImplCopyWith<_$TaskActionImpl> get copyWith =>
      __$$TaskActionImplCopyWithImpl<_$TaskActionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskActionImplToJson(this);
  }
}

abstract class _TaskAction implements TaskAction {
  const factory _TaskAction({
    final String type,
    required final String taskId,
    required final String taskType,
    final Map<String, dynamic> options,
    final String? page,
  }) = _$TaskActionImpl;

  factory _TaskAction.fromJson(Map<String, dynamic> json) =
      _$TaskActionImpl.fromJson;

  @override
  String get type;
  @override
  String get taskId;
  @override
  String get taskType; // "plan" | "note" | "mermaid" | "ggb"
  @override
  Map<String, dynamic> get options;
  @override
  String? get page;

  /// Create a copy of TaskAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskActionImplCopyWith<_$TaskActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskCompleteAction _$TaskCompleteActionFromJson(Map<String, dynamic> json) {
  return _TaskCompleteAction.fromJson(json);
}

/// @nodoc
mixin _$TaskCompleteAction {
  String get type => throw _privateConstructorUsedError;
  String get taskId => throw _privateConstructorUsedError;
  String get taskType =>
      throw _privateConstructorUsedError; // "plan" | "note" | "mermaid" | "ggb"
  Map<String, dynamic> get options =>
      throw _privateConstructorUsedError; // { content: str }
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this TaskCompleteAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskCompleteAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskCompleteActionCopyWith<TaskCompleteAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskCompleteActionCopyWith<$Res> {
  factory $TaskCompleteActionCopyWith(
    TaskCompleteAction value,
    $Res Function(TaskCompleteAction) then,
  ) = _$TaskCompleteActionCopyWithImpl<$Res, TaskCompleteAction>;
  @useResult
  $Res call({
    String type,
    String taskId,
    String taskType,
    Map<String, dynamic> options,
    String? page,
  });
}

/// @nodoc
class _$TaskCompleteActionCopyWithImpl<$Res, $Val extends TaskCompleteAction>
    implements $TaskCompleteActionCopyWith<$Res> {
  _$TaskCompleteActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskCompleteAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? taskId = null,
    Object? taskType = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            taskId: null == taskId
                ? _value.taskId
                : taskId // ignore: cast_nullable_to_non_nullable
                      as String,
            taskType: null == taskType
                ? _value.taskType
                : taskType // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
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
abstract class _$$TaskCompleteActionImplCopyWith<$Res>
    implements $TaskCompleteActionCopyWith<$Res> {
  factory _$$TaskCompleteActionImplCopyWith(
    _$TaskCompleteActionImpl value,
    $Res Function(_$TaskCompleteActionImpl) then,
  ) = __$$TaskCompleteActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String type,
    String taskId,
    String taskType,
    Map<String, dynamic> options,
    String? page,
  });
}

/// @nodoc
class __$$TaskCompleteActionImplCopyWithImpl<$Res>
    extends _$TaskCompleteActionCopyWithImpl<$Res, _$TaskCompleteActionImpl>
    implements _$$TaskCompleteActionImplCopyWith<$Res> {
  __$$TaskCompleteActionImplCopyWithImpl(
    _$TaskCompleteActionImpl _value,
    $Res Function(_$TaskCompleteActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskCompleteAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? taskId = null,
    Object? taskType = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$TaskCompleteActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        taskId: null == taskId
            ? _value.taskId
            : taskId // ignore: cast_nullable_to_non_nullable
                  as String,
        taskType: null == taskType
            ? _value.taskType
            : taskType // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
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
class _$TaskCompleteActionImpl implements _TaskCompleteAction {
  const _$TaskCompleteActionImpl({
    this.type = 'task-complete',
    required this.taskId,
    required this.taskType,
    required final Map<String, dynamic> options,
    this.page,
  }) : _options = options;

  factory _$TaskCompleteActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskCompleteActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String taskId;
  @override
  final String taskType;
  // "plan" | "note" | "mermaid" | "ggb"
  final Map<String, dynamic> _options;
  // "plan" | "note" | "mermaid" | "ggb"
  @override
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  // { content: str }
  @override
  final String? page;

  @override
  String toString() {
    return 'TaskCompleteAction(type: $type, taskId: $taskId, taskType: $taskType, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskCompleteActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.taskId, taskId) || other.taskId == taskId) &&
            (identical(other.taskType, taskType) ||
                other.taskType == taskType) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    taskId,
    taskType,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of TaskCompleteAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskCompleteActionImplCopyWith<_$TaskCompleteActionImpl> get copyWith =>
      __$$TaskCompleteActionImplCopyWithImpl<_$TaskCompleteActionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskCompleteActionImplToJson(this);
  }
}

abstract class _TaskCompleteAction implements TaskCompleteAction {
  const factory _TaskCompleteAction({
    final String type,
    required final String taskId,
    required final String taskType,
    required final Map<String, dynamic> options,
    final String? page,
  }) = _$TaskCompleteActionImpl;

  factory _TaskCompleteAction.fromJson(Map<String, dynamic> json) =
      _$TaskCompleteActionImpl.fromJson;

  @override
  String get type;
  @override
  String get taskId;
  @override
  String get taskType; // "plan" | "note" | "mermaid" | "ggb"
  @override
  Map<String, dynamic> get options; // { content: str }
  @override
  String? get page;

  /// Create a copy of TaskCompleteAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskCompleteActionImplCopyWith<_$TaskCompleteActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NoteAppendAction _$NoteAppendActionFromJson(Map<String, dynamic> json) {
  return _NoteAppendAction.fromJson(json);
}

/// @nodoc
mixin _$NoteAppendAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options =>
      throw _privateConstructorUsedError; // { content: str }
  String get page => throw _privateConstructorUsedError;

  /// Serializes this NoteAppendAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NoteAppendAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NoteAppendActionCopyWith<NoteAppendAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NoteAppendActionCopyWith<$Res> {
  factory $NoteAppendActionCopyWith(
    NoteAppendAction value,
    $Res Function(NoteAppendAction) then,
  ) = _$NoteAppendActionCopyWithImpl<$Res, NoteAppendAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String page});
}

/// @nodoc
class _$NoteAppendActionCopyWithImpl<$Res, $Val extends NoteAppendAction>
    implements $NoteAppendActionCopyWith<$Res> {
  _$NoteAppendActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NoteAppendAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = null,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
            page: null == page
                ? _value.page
                : page // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NoteAppendActionImplCopyWith<$Res>
    implements $NoteAppendActionCopyWith<$Res> {
  factory _$$NoteAppendActionImplCopyWith(
    _$NoteAppendActionImpl value,
    $Res Function(_$NoteAppendActionImpl) then,
  ) = __$$NoteAppendActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String page});
}

/// @nodoc
class __$$NoteAppendActionImplCopyWithImpl<$Res>
    extends _$NoteAppendActionCopyWithImpl<$Res, _$NoteAppendActionImpl>
    implements _$$NoteAppendActionImplCopyWith<$Res> {
  __$$NoteAppendActionImplCopyWithImpl(
    _$NoteAppendActionImpl _value,
    $Res Function(_$NoteAppendActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NoteAppendAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = null,
  }) {
    return _then(
      _$NoteAppendActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
        page: null == page
            ? _value.page
            : page // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NoteAppendActionImpl implements _NoteAppendAction {
  const _$NoteAppendActionImpl({
    this.type = 'note-append',
    required final Map<String, dynamic> options,
    required this.page,
  }) : _options = options;

  factory _$NoteAppendActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$NoteAppendActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  // { content: str }
  @override
  final String page;

  @override
  String toString() {
    return 'NoteAppendAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NoteAppendActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of NoteAppendAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NoteAppendActionImplCopyWith<_$NoteAppendActionImpl> get copyWith =>
      __$$NoteAppendActionImplCopyWithImpl<_$NoteAppendActionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$NoteAppendActionImplToJson(this);
  }
}

abstract class _NoteAppendAction implements NoteAppendAction {
  const factory _NoteAppendAction({
    final String type,
    required final Map<String, dynamic> options,
    required final String page,
  }) = _$NoteAppendActionImpl;

  factory _NoteAppendAction.fromJson(Map<String, dynamic> json) =
      _$NoteAppendActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options; // { content: str }
  @override
  String get page;

  /// Create a copy of NoteAppendAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NoteAppendActionImplCopyWith<_$NoteAppendActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

MermaidUpdateAction _$MermaidUpdateActionFromJson(Map<String, dynamic> json) {
  return _MermaidUpdateAction.fromJson(json);
}

/// @nodoc
mixin _$MermaidUpdateAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options =>
      throw _privateConstructorUsedError; // { content: str }
  String get page => throw _privateConstructorUsedError;

  /// Serializes this MermaidUpdateAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MermaidUpdateAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MermaidUpdateActionCopyWith<MermaidUpdateAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MermaidUpdateActionCopyWith<$Res> {
  factory $MermaidUpdateActionCopyWith(
    MermaidUpdateAction value,
    $Res Function(MermaidUpdateAction) then,
  ) = _$MermaidUpdateActionCopyWithImpl<$Res, MermaidUpdateAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String page});
}

/// @nodoc
class _$MermaidUpdateActionCopyWithImpl<$Res, $Val extends MermaidUpdateAction>
    implements $MermaidUpdateActionCopyWith<$Res> {
  _$MermaidUpdateActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MermaidUpdateAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = null,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
            page: null == page
                ? _value.page
                : page // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MermaidUpdateActionImplCopyWith<$Res>
    implements $MermaidUpdateActionCopyWith<$Res> {
  factory _$$MermaidUpdateActionImplCopyWith(
    _$MermaidUpdateActionImpl value,
    $Res Function(_$MermaidUpdateActionImpl) then,
  ) = __$$MermaidUpdateActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String page});
}

/// @nodoc
class __$$MermaidUpdateActionImplCopyWithImpl<$Res>
    extends _$MermaidUpdateActionCopyWithImpl<$Res, _$MermaidUpdateActionImpl>
    implements _$$MermaidUpdateActionImplCopyWith<$Res> {
  __$$MermaidUpdateActionImplCopyWithImpl(
    _$MermaidUpdateActionImpl _value,
    $Res Function(_$MermaidUpdateActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MermaidUpdateAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = null,
  }) {
    return _then(
      _$MermaidUpdateActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
        page: null == page
            ? _value.page
            : page // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MermaidUpdateActionImpl implements _MermaidUpdateAction {
  const _$MermaidUpdateActionImpl({
    this.type = 'mermaid-update',
    required final Map<String, dynamic> options,
    required this.page,
  }) : _options = options;

  factory _$MermaidUpdateActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$MermaidUpdateActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  // { content: str }
  @override
  final String page;

  @override
  String toString() {
    return 'MermaidUpdateAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MermaidUpdateActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of MermaidUpdateAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MermaidUpdateActionImplCopyWith<_$MermaidUpdateActionImpl> get copyWith =>
      __$$MermaidUpdateActionImplCopyWithImpl<_$MermaidUpdateActionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$MermaidUpdateActionImplToJson(this);
  }
}

abstract class _MermaidUpdateAction implements MermaidUpdateAction {
  const factory _MermaidUpdateAction({
    final String type,
    required final Map<String, dynamic> options,
    required final String page,
  }) = _$MermaidUpdateActionImpl;

  factory _MermaidUpdateAction.fromJson(Map<String, dynamic> json) =
      _$MermaidUpdateActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options; // { content: str }
  @override
  String get page;

  /// Create a copy of MermaidUpdateAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MermaidUpdateActionImplCopyWith<_$MermaidUpdateActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

GGBScriptExcuteAction _$GGBScriptExcuteActionFromJson(
  Map<String, dynamic> json,
) {
  return _GGBScriptExcuteAction.fromJson(json);
}

/// @nodoc
mixin _$GGBScriptExcuteAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options =>
      throw _privateConstructorUsedError; // { content: str }
  String get page => throw _privateConstructorUsedError;

  /// Serializes this GGBScriptExcuteAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of GGBScriptExcuteAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GGBScriptExcuteActionCopyWith<GGBScriptExcuteAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GGBScriptExcuteActionCopyWith<$Res> {
  factory $GGBScriptExcuteActionCopyWith(
    GGBScriptExcuteAction value,
    $Res Function(GGBScriptExcuteAction) then,
  ) = _$GGBScriptExcuteActionCopyWithImpl<$Res, GGBScriptExcuteAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String page});
}

/// @nodoc
class _$GGBScriptExcuteActionCopyWithImpl<
  $Res,
  $Val extends GGBScriptExcuteAction
>
    implements $GGBScriptExcuteActionCopyWith<$Res> {
  _$GGBScriptExcuteActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GGBScriptExcuteAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = null,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
            page: null == page
                ? _value.page
                : page // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$GGBScriptExcuteActionImplCopyWith<$Res>
    implements $GGBScriptExcuteActionCopyWith<$Res> {
  factory _$$GGBScriptExcuteActionImplCopyWith(
    _$GGBScriptExcuteActionImpl value,
    $Res Function(_$GGBScriptExcuteActionImpl) then,
  ) = __$$GGBScriptExcuteActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String page});
}

/// @nodoc
class __$$GGBScriptExcuteActionImplCopyWithImpl<$Res>
    extends
        _$GGBScriptExcuteActionCopyWithImpl<$Res, _$GGBScriptExcuteActionImpl>
    implements _$$GGBScriptExcuteActionImplCopyWith<$Res> {
  __$$GGBScriptExcuteActionImplCopyWithImpl(
    _$GGBScriptExcuteActionImpl _value,
    $Res Function(_$GGBScriptExcuteActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of GGBScriptExcuteAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = null,
  }) {
    return _then(
      _$GGBScriptExcuteActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
        page: null == page
            ? _value.page
            : page // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$GGBScriptExcuteActionImpl implements _GGBScriptExcuteAction {
  const _$GGBScriptExcuteActionImpl({
    this.type = 'ggbscript-excute',
    required final Map<String, dynamic> options,
    required this.page,
  }) : _options = options;

  factory _$GGBScriptExcuteActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$GGBScriptExcuteActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  // { content: str }
  @override
  final String page;

  @override
  String toString() {
    return 'GGBScriptExcuteAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GGBScriptExcuteActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of GGBScriptExcuteAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GGBScriptExcuteActionImplCopyWith<_$GGBScriptExcuteActionImpl>
  get copyWith =>
      __$$GGBScriptExcuteActionImplCopyWithImpl<_$GGBScriptExcuteActionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$GGBScriptExcuteActionImplToJson(this);
  }
}

abstract class _GGBScriptExcuteAction implements GGBScriptExcuteAction {
  const factory _GGBScriptExcuteAction({
    final String type,
    required final Map<String, dynamic> options,
    required final String page,
  }) = _$GGBScriptExcuteActionImpl;

  factory _GGBScriptExcuteAction.fromJson(Map<String, dynamic> json) =
      _$GGBScriptExcuteActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options; // { content: str }
  @override
  String get page;

  /// Create a copy of GGBScriptExcuteAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GGBScriptExcuteActionImplCopyWith<_$GGBScriptExcuteActionImpl>
  get copyWith => throw _privateConstructorUsedError;
}

UserInputAction _$UserInputActionFromJson(Map<String, dynamic> json) {
  return _UserInputAction.fromJson(json);
}

/// @nodoc
mixin _$UserInputAction {
  String get type => throw _privateConstructorUsedError;
  UserInputOptions get options => throw _privateConstructorUsedError;
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this UserInputAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserInputAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserInputActionCopyWith<UserInputAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserInputActionCopyWith<$Res> {
  factory $UserInputActionCopyWith(
    UserInputAction value,
    $Res Function(UserInputAction) then,
  ) = _$UserInputActionCopyWithImpl<$Res, UserInputAction>;
  @useResult
  $Res call({String type, UserInputOptions options, String? page});

  $UserInputOptionsCopyWith<$Res> get options;
}

/// @nodoc
class _$UserInputActionCopyWithImpl<$Res, $Val extends UserInputAction>
    implements $UserInputActionCopyWith<$Res> {
  _$UserInputActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserInputAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as UserInputOptions,
            page: freezed == page
                ? _value.page
                : page // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }

  /// Create a copy of UserInputAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserInputOptionsCopyWith<$Res> get options {
    return $UserInputOptionsCopyWith<$Res>(_value.options, (value) {
      return _then(_value.copyWith(options: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$UserInputActionImplCopyWith<$Res>
    implements $UserInputActionCopyWith<$Res> {
  factory _$$UserInputActionImplCopyWith(
    _$UserInputActionImpl value,
    $Res Function(_$UserInputActionImpl) then,
  ) = __$$UserInputActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, UserInputOptions options, String? page});

  @override
  $UserInputOptionsCopyWith<$Res> get options;
}

/// @nodoc
class __$$UserInputActionImplCopyWithImpl<$Res>
    extends _$UserInputActionCopyWithImpl<$Res, _$UserInputActionImpl>
    implements _$$UserInputActionImplCopyWith<$Res> {
  __$$UserInputActionImplCopyWithImpl(
    _$UserInputActionImpl _value,
    $Res Function(_$UserInputActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserInputAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$UserInputActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value.options
            : options // ignore: cast_nullable_to_non_nullable
                  as UserInputOptions,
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
class _$UserInputActionImpl implements _UserInputAction {
  const _$UserInputActionImpl({
    this.type = 'user-input',
    required this.options,
    this.page,
  });

  factory _$UserInputActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserInputActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final UserInputOptions options;
  @override
  final String? page;

  @override
  String toString() {
    return 'UserInputAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserInputActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.options, options) || other.options == options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, type, options, page);

  /// Create a copy of UserInputAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserInputActionImplCopyWith<_$UserInputActionImpl> get copyWith =>
      __$$UserInputActionImplCopyWithImpl<_$UserInputActionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$UserInputActionImplToJson(this);
  }
}

abstract class _UserInputAction implements UserInputAction {
  const factory _UserInputAction({
    final String type,
    required final UserInputOptions options,
    final String? page,
  }) = _$UserInputActionImpl;

  factory _UserInputAction.fromJson(Map<String, dynamic> json) =
      _$UserInputActionImpl.fromJson;

  @override
  String get type;
  @override
  UserInputOptions get options;
  @override
  String? get page;

  /// Create a copy of UserInputAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserInputActionImplCopyWith<_$UserInputActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserInputOptions _$UserInputOptionsFromJson(Map<String, dynamic> json) {
  return _UserInputOptions.fromJson(json);
}

/// @nodoc
mixin _$UserInputOptions {
  String get prompt => throw _privateConstructorUsedError;
  List<ImageResource> get resources => throw _privateConstructorUsedError;

  /// Serializes this UserInputOptions to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserInputOptions
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserInputOptionsCopyWith<UserInputOptions> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserInputOptionsCopyWith<$Res> {
  factory $UserInputOptionsCopyWith(
    UserInputOptions value,
    $Res Function(UserInputOptions) then,
  ) = _$UserInputOptionsCopyWithImpl<$Res, UserInputOptions>;
  @useResult
  $Res call({String prompt, List<ImageResource> resources});
}

/// @nodoc
class _$UserInputOptionsCopyWithImpl<$Res, $Val extends UserInputOptions>
    implements $UserInputOptionsCopyWith<$Res> {
  _$UserInputOptionsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserInputOptions
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? prompt = null, Object? resources = null}) {
    return _then(
      _value.copyWith(
            prompt: null == prompt
                ? _value.prompt
                : prompt // ignore: cast_nullable_to_non_nullable
                      as String,
            resources: null == resources
                ? _value.resources
                : resources // ignore: cast_nullable_to_non_nullable
                      as List<ImageResource>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UserInputOptionsImplCopyWith<$Res>
    implements $UserInputOptionsCopyWith<$Res> {
  factory _$$UserInputOptionsImplCopyWith(
    _$UserInputOptionsImpl value,
    $Res Function(_$UserInputOptionsImpl) then,
  ) = __$$UserInputOptionsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String prompt, List<ImageResource> resources});
}

/// @nodoc
class __$$UserInputOptionsImplCopyWithImpl<$Res>
    extends _$UserInputOptionsCopyWithImpl<$Res, _$UserInputOptionsImpl>
    implements _$$UserInputOptionsImplCopyWith<$Res> {
  __$$UserInputOptionsImplCopyWithImpl(
    _$UserInputOptionsImpl _value,
    $Res Function(_$UserInputOptionsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserInputOptions
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? prompt = null, Object? resources = null}) {
    return _then(
      _$UserInputOptionsImpl(
        prompt: null == prompt
            ? _value.prompt
            : prompt // ignore: cast_nullable_to_non_nullable
                  as String,
        resources: null == resources
            ? _value._resources
            : resources // ignore: cast_nullable_to_non_nullable
                  as List<ImageResource>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$UserInputOptionsImpl implements _UserInputOptions {
  const _$UserInputOptionsImpl({
    required this.prompt,
    final List<ImageResource> resources = const [],
  }) : _resources = resources;

  factory _$UserInputOptionsImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserInputOptionsImplFromJson(json);

  @override
  final String prompt;
  final List<ImageResource> _resources;
  @override
  @JsonKey()
  List<ImageResource> get resources {
    if (_resources is EqualUnmodifiableListView) return _resources;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_resources);
  }

  @override
  String toString() {
    return 'UserInputOptions(prompt: $prompt, resources: $resources)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserInputOptionsImpl &&
            (identical(other.prompt, prompt) || other.prompt == prompt) &&
            const DeepCollectionEquality().equals(
              other._resources,
              _resources,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    prompt,
    const DeepCollectionEquality().hash(_resources),
  );

  /// Create a copy of UserInputOptions
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserInputOptionsImplCopyWith<_$UserInputOptionsImpl> get copyWith =>
      __$$UserInputOptionsImplCopyWithImpl<_$UserInputOptionsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$UserInputOptionsImplToJson(this);
  }
}

abstract class _UserInputOptions implements UserInputOptions {
  const factory _UserInputOptions({
    required final String prompt,
    final List<ImageResource> resources,
  }) = _$UserInputOptionsImpl;

  factory _UserInputOptions.fromJson(Map<String, dynamic> json) =
      _$UserInputOptionsImpl.fromJson;

  @override
  String get prompt;
  @override
  List<ImageResource> get resources;

  /// Create a copy of UserInputOptions
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserInputOptionsImplCopyWith<_$UserInputOptionsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserAbortAction _$UserAbortActionFromJson(Map<String, dynamic> json) {
  return _UserAbortAction.fromJson(json);
}

/// @nodoc
mixin _$UserAbortAction {
  String get type => throw _privateConstructorUsedError;
  Map<String, dynamic> get options => throw _privateConstructorUsedError;
  String? get page => throw _privateConstructorUsedError;

  /// Serializes this UserAbortAction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserAbortAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserAbortActionCopyWith<UserAbortAction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserAbortActionCopyWith<$Res> {
  factory $UserAbortActionCopyWith(
    UserAbortAction value,
    $Res Function(UserAbortAction) then,
  ) = _$UserAbortActionCopyWithImpl<$Res, UserAbortAction>;
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class _$UserAbortActionCopyWithImpl<$Res, $Val extends UserAbortAction>
    implements $UserAbortActionCopyWith<$Res> {
  _$UserAbortActionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserAbortAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            options: null == options
                ? _value.options
                : options // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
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
abstract class _$$UserAbortActionImplCopyWith<$Res>
    implements $UserAbortActionCopyWith<$Res> {
  factory _$$UserAbortActionImplCopyWith(
    _$UserAbortActionImpl value,
    $Res Function(_$UserAbortActionImpl) then,
  ) = __$$UserAbortActionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, Map<String, dynamic> options, String? page});
}

/// @nodoc
class __$$UserAbortActionImplCopyWithImpl<$Res>
    extends _$UserAbortActionCopyWithImpl<$Res, _$UserAbortActionImpl>
    implements _$$UserAbortActionImplCopyWith<$Res> {
  __$$UserAbortActionImplCopyWithImpl(
    _$UserAbortActionImpl _value,
    $Res Function(_$UserAbortActionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserAbortAction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? options = null,
    Object? page = freezed,
  }) {
    return _then(
      _$UserAbortActionImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        options: null == options
            ? _value._options
            : options // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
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
class _$UserAbortActionImpl implements _UserAbortAction {
  const _$UserAbortActionImpl({
    this.type = 'user-abort',
    final Map<String, dynamic> options = const {},
    this.page,
  }) : _options = options;

  factory _$UserAbortActionImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserAbortActionImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  final Map<String, dynamic> _options;
  @override
  @JsonKey()
  Map<String, dynamic> get options {
    if (_options is EqualUnmodifiableMapView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_options);
  }

  @override
  final String? page;

  @override
  String toString() {
    return 'UserAbortAction(type: $type, options: $options, page: $page)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserAbortActionImpl &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.page, page) || other.page == page));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    const DeepCollectionEquality().hash(_options),
    page,
  );

  /// Create a copy of UserAbortAction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserAbortActionImplCopyWith<_$UserAbortActionImpl> get copyWith =>
      __$$UserAbortActionImplCopyWithImpl<_$UserAbortActionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$UserAbortActionImplToJson(this);
  }
}

abstract class _UserAbortAction implements UserAbortAction {
  const factory _UserAbortAction({
    final String type,
    final Map<String, dynamic> options,
    final String? page,
  }) = _$UserAbortActionImpl;

  factory _UserAbortAction.fromJson(Map<String, dynamic> json) =
      _$UserAbortActionImpl.fromJson;

  @override
  String get type;
  @override
  Map<String, dynamic> get options;
  @override
  String? get page;

  /// Create a copy of UserAbortAction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserAbortActionImplCopyWith<_$UserAbortActionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ByokConfig _$ByokConfigFromJson(Map<String, dynamic> json) {
  return _ByokConfig.fromJson(json);
}

/// @nodoc
mixin _$ByokConfig {
  String get type => throw _privateConstructorUsedError;
  String get apiKey => throw _privateConstructorUsedError;
  String? get baseURL => throw _privateConstructorUsedError;
  String get model => throw _privateConstructorUsedError;
  String get provider => throw _privateConstructorUsedError;

  /// Serializes this ByokConfig to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ByokConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ByokConfigCopyWith<ByokConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ByokConfigCopyWith<$Res> {
  factory $ByokConfigCopyWith(
    ByokConfig value,
    $Res Function(ByokConfig) then,
  ) = _$ByokConfigCopyWithImpl<$Res, ByokConfig>;
  @useResult
  $Res call({
    String type,
    String apiKey,
    String? baseURL,
    String model,
    String provider,
  });
}

/// @nodoc
class _$ByokConfigCopyWithImpl<$Res, $Val extends ByokConfig>
    implements $ByokConfigCopyWith<$Res> {
  _$ByokConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ByokConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? apiKey = null,
    Object? baseURL = freezed,
    Object? model = null,
    Object? provider = null,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            apiKey: null == apiKey
                ? _value.apiKey
                : apiKey // ignore: cast_nullable_to_non_nullable
                      as String,
            baseURL: freezed == baseURL
                ? _value.baseURL
                : baseURL // ignore: cast_nullable_to_non_nullable
                      as String?,
            model: null == model
                ? _value.model
                : model // ignore: cast_nullable_to_non_nullable
                      as String,
            provider: null == provider
                ? _value.provider
                : provider // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ByokConfigImplCopyWith<$Res>
    implements $ByokConfigCopyWith<$Res> {
  factory _$$ByokConfigImplCopyWith(
    _$ByokConfigImpl value,
    $Res Function(_$ByokConfigImpl) then,
  ) = __$$ByokConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String type,
    String apiKey,
    String? baseURL,
    String model,
    String provider,
  });
}

/// @nodoc
class __$$ByokConfigImplCopyWithImpl<$Res>
    extends _$ByokConfigCopyWithImpl<$Res, _$ByokConfigImpl>
    implements _$$ByokConfigImplCopyWith<$Res> {
  __$$ByokConfigImplCopyWithImpl(
    _$ByokConfigImpl _value,
    $Res Function(_$ByokConfigImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ByokConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? apiKey = null,
    Object? baseURL = freezed,
    Object? model = null,
    Object? provider = null,
  }) {
    return _then(
      _$ByokConfigImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        apiKey: null == apiKey
            ? _value.apiKey
            : apiKey // ignore: cast_nullable_to_non_nullable
                  as String,
        baseURL: freezed == baseURL
            ? _value.baseURL
            : baseURL // ignore: cast_nullable_to_non_nullable
                  as String?,
        model: null == model
            ? _value.model
            : model // ignore: cast_nullable_to_non_nullable
                  as String,
        provider: null == provider
            ? _value.provider
            : provider // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ByokConfigImpl implements _ByokConfig {
  const _$ByokConfigImpl({
    this.type = 'config',
    required this.apiKey,
    this.baseURL,
    this.model = 'gpt-4o-mini',
    this.provider = 'openai',
  });

  factory _$ByokConfigImpl.fromJson(Map<String, dynamic> json) =>
      _$$ByokConfigImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String apiKey;
  @override
  final String? baseURL;
  @override
  @JsonKey()
  final String model;
  @override
  @JsonKey()
  final String provider;

  @override
  String toString() {
    return 'ByokConfig(type: $type, apiKey: $apiKey, baseURL: $baseURL, model: $model, provider: $provider)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ByokConfigImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.apiKey, apiKey) || other.apiKey == apiKey) &&
            (identical(other.baseURL, baseURL) || other.baseURL == baseURL) &&
            (identical(other.model, model) || other.model == model) &&
            (identical(other.provider, provider) ||
                other.provider == provider));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, type, apiKey, baseURL, model, provider);

  /// Create a copy of ByokConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ByokConfigImplCopyWith<_$ByokConfigImpl> get copyWith =>
      __$$ByokConfigImplCopyWithImpl<_$ByokConfigImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ByokConfigImplToJson(this);
  }
}

abstract class _ByokConfig implements ByokConfig {
  const factory _ByokConfig({
    final String type,
    required final String apiKey,
    final String? baseURL,
    final String model,
    final String provider,
  }) = _$ByokConfigImpl;

  factory _ByokConfig.fromJson(Map<String, dynamic> json) =
      _$ByokConfigImpl.fromJson;

  @override
  String get type;
  @override
  String get apiKey;
  @override
  String? get baseURL;
  @override
  String get model;
  @override
  String get provider;

  /// Create a copy of ByokConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ByokConfigImplCopyWith<_$ByokConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
