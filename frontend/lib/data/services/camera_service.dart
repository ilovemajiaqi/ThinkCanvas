// 拍照服务(D10: image_picker + 本地压缩 base64)
// D30: base64 内嵌 LLM 请求,无后端存储
// 裁剪由纯 Flutter 页面(CropImagePage)完成,替换 image_cropper 避免 Android 原生闪退
import 'dart:io';

import 'package:flutter/foundation.dart';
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

  /// 打开相机拍照,返回原始照片(不做压缩,便于裁剪)
  Future<XFile?> pickPhotoRaw() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 95,
      );
    } catch (_) {
      return null;
    }
  }

  /// 从相册选择图片(原图,便于裁剪)
  Future<XFile?> pickGalleryRaw() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.gallery,
      );
    } catch (_) {
      return null;
    }
  }

  /// 压缩 + base64(供裁剪后的文件使用)
  Future<ProcessedImage?> processImageFile(File file) async {
    final dataUrl = await ImageProcessor.processImage(file);
    if (dataUrl == null) return null;
    final bytes = ImageProcessor.decodeDataUrl(dataUrl);
    if (bytes == null) return null;
    return ProcessedImage(dataUrl: dataUrl, thumbnailBytes: bytes);
  }
}
