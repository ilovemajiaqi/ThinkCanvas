// 拍照状态 Provider
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/camera_service.dart';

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

// 拍照 loading 状态
final cameraActionProvider =
    StateNotifierProvider<CameraActionNotifier, AsyncValue<void>>((ref) {
  return CameraActionNotifier(ref);
});

class CameraActionNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final CameraService _camera = CameraService();

  CameraActionNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> takePhoto() async {
    state = const AsyncValue.loading();
    try {
      final img = await _camera.takeAndProcess();
      if (img != null) {
        _ref.read(selectedImagesProvider.notifier).add(img);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> pickFromGallery() async {
    state = const AsyncValue.loading();
    try {
      final img = await _camera.pickAndProcess();
      if (img != null) {
        _ref.read(selectedImagesProvider.notifier).add(img);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
