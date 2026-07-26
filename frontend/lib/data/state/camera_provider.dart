// 拍照状态 Provider
// 裁剪使用纯 Flutter 页面(CropImagePage),避免 image_cropper 原生闪退
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/camera_service.dart';
import '../../ui/screens/crop_image_page.dart';

// 当前选中的图片列表(待发送)
final selectedImagesProvider =
    StateNotifierProvider<SelectedImagesNotifier, List<ProcessedImage>>((ref) {
  return SelectedImagesNotifier();
});

class SelectedImagesNotifier extends StateNotifier<List<ProcessedImage>> {
  SelectedImagesNotifier() : super([]);

  void add(ProcessedImage img) {
    state = [...state, img];
  }

  void removeAt(int index) {
    state = List.from(state)..removeAt(index);
  }

  void clear() {
    state = [];
  }
}

/// 拍照 → 纯 Flutter 裁剪 → 压缩(返回 null 表示取消/失败)
Future<ProcessedImage?> takePhotoWithCrop(BuildContext context) async {
  final xfile = await CameraService().pickPhotoRaw();
  if (xfile == null || !context.mounted) return null;
  final cropped = await showCropImagePage(context, File(xfile.path));
  if (cropped == null || !context.mounted) return null;
  return CameraService().processImageFile(cropped);
}

// 拍照 loading 状态
final cameraActionProvider =
    StateNotifierProvider<CameraActionNotifier, AsyncValue<void>>((ref) {
  return CameraActionNotifier(ref);
});

class CameraActionNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CameraService _camera = CameraService();

  CameraActionNotifier(this._ref) : super(const AsyncValue.data(null));

  /// 拍照 + 裁剪 + 压缩,加入待发送列表
  Future<void> takePhoto(BuildContext context) async {
    state = const AsyncValue.loading();
    try {
      final img = await takePhotoWithCrop(context);
      if (img != null) {
        _ref.read(selectedImagesProvider.notifier).add(img);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// 相册选择 + 压缩
  Future<void> pickFromGallery() async {
    state = const AsyncValue.loading();
    try {
      final xfile = await _camera.pickGalleryRaw();
      if (xfile != null) {
        final img = await _camera.processImageFile(File(xfile.path));
        if (img != null) {
          _ref.read(selectedImagesProvider.notifier).add(img);
        }
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
