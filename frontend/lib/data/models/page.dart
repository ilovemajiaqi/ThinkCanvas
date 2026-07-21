// Page 模型(对应后端 schemas/page.py)
// 白板页面,含 steps 历史用于 WebView 状态恢复
import 'package:freezed_annotation/freezed_annotation.dart';

part 'page.freezed.dart';
part 'page.g.dart';

@freezed
class Page with _$Page {
  const factory Page({
    required String id,
    required String title,
    required String type, // "mermaid" | "ggb"
    @Default([]) List<Map<String, dynamic>> steps,
  }) = _Page;

  factory Page.fromJson(Map<String, dynamic> json) => _$PageFromJson(json);
}
