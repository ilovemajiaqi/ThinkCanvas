// 图片资源模型(对应后端 schemas/resource.py 的 ImageResource)
// D8: 字段名 camelCase 与后端 JSON 完全对齐
import 'package:freezed_annotation/freezed_annotation.dart';

part 'resource.freezed.dart';
part 'resource.g.dart';

@freezed
class ImageResource with _$ImageResource {
  const factory ImageResource({
    @Default('image') String type,
    required String url, // 后端返回的相对路径,如 "images/abc.jpg"
    required String id,
  }) = _ImageResource;

  factory ImageResource.fromJson(Map<String, dynamic> json) =>
      _$ImageResourceFromJson(json);
}
