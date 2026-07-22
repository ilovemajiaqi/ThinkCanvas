// Image Processor - 图片压缩 + base64(D15: 压缩到 1024px 最长边)
// 替代后端 multimodal/image.py(PIL),用 package:image 实现
// D30: base64 内嵌 LLM 请求
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

class ImageProcessor {
  static const int maxSize = 1024; // 最长边像素(D15)
  static const int quality = 85; // JPEG 压缩质量

  /// 处理图片:压缩 + base64
  /// 返回 data:image/jpeg;base64,... 格式的字符串
  /// 失败返回 null
  static Future<String?> processImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;

      // 压缩(最长边 ≤ maxSize)
      final w = decoded.width;
      final h = decoded.height;
      img.Image resized;
      if (w > maxSize || h > maxSize) {
        final ratio = maxSize / (w > h ? w : h);
        final newW = (w * ratio).round();
        final newH = (h * ratio).round();
        resized = img.copyResize(decoded, width: newW, height: newH);
      } else {
        resized = decoded;
      }

      // 转 RGB(JPEG 不支持透明)
      // package:image 的 encodeJpg 会自动处理

      // 编码为 JPEG
      final jpgBytes = img.encodeJpg(resized, quality: quality);

      // base64
      final b64 = base64Encode(jpgBytes);
      return 'data:image/jpeg;base64,$b64';
    } catch (_) {
      return null;
    }
  }

  /// 从 base64 data URL 提取原始字节(用于 UI 显示)
  static Uint8List? decodeDataUrl(String dataUrl) {
    try {
      final commaIdx = dataUrl.indexOf(',');
      if (commaIdx == -1) return null;
      final b64 = dataUrl.substring(commaIdx + 1);
      return base64Decode(b64);
    } catch (_) {
      return null;
    }
  }
}
