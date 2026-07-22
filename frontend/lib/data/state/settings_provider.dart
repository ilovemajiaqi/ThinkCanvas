// BYOK 设置 Provider(D6: 密钥用 flutter_secure_storage)
// 主题模式 Provider(P2: light/dark/system)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/action.dart';
import '../services/secure_storage_service.dart';

// BYOK 配置状态
final byokProvider = StateNotifierProvider<ByokNotifier, AsyncValue<ByokConfig?>>((ref) {
  return ByokNotifier();
});

class ByokNotifier extends StateNotifier<AsyncValue<ByokConfig?>> {
  final SecureStorageService _storage = SecureStorageService();

  ByokNotifier() : super(const AsyncValue.loading()) {
    load();
  }

  /// 从安全存储加载
  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final config = await _storage.getByok();
      state = AsyncValue.data(config);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// 保存 BYOK 配置
  Future<void> save(ByokConfig config) async {
    try {
      await _storage.setByok(config);
      state = AsyncValue.data(config);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// 清除
  Future<void> clear() async {
    try {
      await _storage.clearByok();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// 主题模式状态
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  static const _key = 'thinkcanvas.themeMode';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    try {
      final value = await _storage.read(key: _key);
      if (value == 'light') {
        state = ThemeMode.light;
      } else if (value == 'dark') {
        state = ThemeMode.dark;
      } else {
        state = ThemeMode.system;
      }
    } catch (_) {
      state = ThemeMode.system;
    }
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    try {
      final value = mode == ThemeMode.light
          ? 'light'
          : mode == ThemeMode.dark
              ? 'dark'
              : 'system';
      await _storage.write(key: _key, value: value);
    } catch (_) {}
  }
}
