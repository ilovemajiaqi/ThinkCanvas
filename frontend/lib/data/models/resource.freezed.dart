// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resource.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ImageResource _$ImageResourceFromJson(Map<String, dynamic> json) {
  return _ImageResource.fromJson(json);
}

/// @nodoc
mixin _$ImageResource {
  String get type => throw _privateConstructorUsedError;
  String get url =>
      throw _privateConstructorUsedError; // 后端返回的相对路径,如 "images/abc.jpg"
  String get id => throw _privateConstructorUsedError;

  /// Serializes this ImageResource to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ImageResource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ImageResourceCopyWith<ImageResource> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ImageResourceCopyWith<$Res> {
  factory $ImageResourceCopyWith(
    ImageResource value,
    $Res Function(ImageResource) then,
  ) = _$ImageResourceCopyWithImpl<$Res, ImageResource>;
  @useResult
  $Res call({String type, String url, String id});
}

/// @nodoc
class _$ImageResourceCopyWithImpl<$Res, $Val extends ImageResource>
    implements $ImageResourceCopyWith<$Res> {
  _$ImageResourceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ImageResource
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? url = null, Object? id = null}) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            url: null == url
                ? _value.url
                : url // ignore: cast_nullable_to_non_nullable
                      as String,
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ImageResourceImplCopyWith<$Res>
    implements $ImageResourceCopyWith<$Res> {
  factory _$$ImageResourceImplCopyWith(
    _$ImageResourceImpl value,
    $Res Function(_$ImageResourceImpl) then,
  ) = __$$ImageResourceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String type, String url, String id});
}

/// @nodoc
class __$$ImageResourceImplCopyWithImpl<$Res>
    extends _$ImageResourceCopyWithImpl<$Res, _$ImageResourceImpl>
    implements _$$ImageResourceImplCopyWith<$Res> {
  __$$ImageResourceImplCopyWithImpl(
    _$ImageResourceImpl _value,
    $Res Function(_$ImageResourceImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ImageResource
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? type = null, Object? url = null, Object? id = null}) {
    return _then(
      _$ImageResourceImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        url: null == url
            ? _value.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ImageResourceImpl implements _ImageResource {
  const _$ImageResourceImpl({
    this.type = 'image',
    required this.url,
    required this.id,
  });

  factory _$ImageResourceImpl.fromJson(Map<String, dynamic> json) =>
      _$$ImageResourceImplFromJson(json);

  @override
  @JsonKey()
  final String type;
  @override
  final String url;
  // 后端返回的相对路径,如 "images/abc.jpg"
  @override
  final String id;

  @override
  String toString() {
    return 'ImageResource(type: $type, url: $url, id: $id)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ImageResourceImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, type, url, id);

  /// Create a copy of ImageResource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ImageResourceImplCopyWith<_$ImageResourceImpl> get copyWith =>
      __$$ImageResourceImplCopyWithImpl<_$ImageResourceImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ImageResourceImplToJson(this);
  }
}

abstract class _ImageResource implements ImageResource {
  const factory _ImageResource({
    final String type,
    required final String url,
    required final String id,
  }) = _$ImageResourceImpl;

  factory _ImageResource.fromJson(Map<String, dynamic> json) =
      _$ImageResourceImpl.fromJson;

  @override
  String get type;
  @override
  String get url; // 后端返回的相对路径,如 "images/abc.jpg"
  @override
  String get id;

  /// Create a copy of ImageResource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ImageResourceImplCopyWith<_$ImageResourceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
