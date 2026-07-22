// 拍照服务(D10: image_picker + 本地压缩 base64)
// D30: base64 内嵌 LLM 请求,无后端存储
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../../core/harness/image_processor.dart';

class ProcessedImage {
  final String dataUrl; // data:image/jpeg;base64,... (用于 LLM)
  final Uint8List thumbnailBytes; // 用于 UI 显示

  ProcessedImage({required this.dataUrl, required this.thumbnailBytes});
}

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  final ImagePicker _picker = ImagePicker();

  /// 拍照 + 压缩 + base64
  Future<ProcessedImage?> takeAndProcess() async {
    try {
      final xfile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (xfile == null) return null;
      return await _process(File(xfile.path));
    } catch (_) {
      return null;
    }
  }

  /// 相册选择 + 压缩 + base64
  Future<ProcessedImage?> pickAndProcess() async {
    try {
      final xfile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (xfile == null) return null;
      return await _process(File(xfile.path));
    } catch (_) {
      return null;
    }
  }

  Future<ProcessedImage?> _process(File file) async {
    final dataUrl = await ImageProcessor.processImage(file);
    if (dataUrl == null) return null;
    final bytes = ImageProcessor.decodeDataUrl(dataUrl);
    if (bytes == null) return null;
    return ProcessedImage(dataUrl: dataUrl, thumbnailBytes: bytes);
  }
}
