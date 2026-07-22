// BYOK 安全存储服务(D6: 密钥用 flutter_secure_storage,平台级加密)
// 对应后端 make_agent_factory 接收的 BYOK 配置
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/action.dart';

class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  static const _keyByok = 'thinkcanvas.byok';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  /// 读取 BYOK 配置
  Future<ByokConfig?> getByok() async {
    try {
      final json = await _storage.read(key: _keyByok);
      if (json == null) return null;
      // 手动解析(避免引入 dart:convert 在模型层)
      final map = _parseJson(json);
      if (map == null || map['apiKey'] == null) return null;
      return ByokConfig(
        apiKey: map['apiKey'] as String,
        baseURL: map['baseURL'] as String?,
        model: map['model'] as String? ?? 'gpt-4o-mini',
        provider: map['provider'] as String? ?? 'openai',
      );
    } catch (e) {
      return null;
    }
  }

  /// 保存 BYOK 配置
  Future<void> setByok(ByokConfig config) async {
    final json = _stringify({
      'apiKey': config.apiKey,
      'baseURL': config.baseURL,
      'model': config.model,
      'provider': config.provider,
    });
    await _storage.write(key: _keyByok, value: json);
  }

  /// 清除 BYOK 配置
  Future<void> clearByok() async {
    await _storage.delete(key: _keyByok);
  }

  // 简易 JSON 序列化(避免依赖关系)
  // 仅处理扁平 Map<String, dynamic>,值可为 String 或 null
  String _stringify(Map<String, dynamic> m) {
    final pairs = <String>[];
    m.forEach((k, v) {
      if (v == null) {
        pairs.add('"$k":null');
      } else {
        final s = v.toString().replaceAll('\\', '\\\\').replaceAll('"', '\\"');
        pairs.add('"$k":"$s"');
      }
    });
    return '{${pairs.join(',')}}';
  }

  Map<String, dynamic>? _parseJson(String s) {
    try {
      // 极简解析,仅支持扁平 { "k":"v", "k2":null }
      final trimmed = s.trim();
      if (!trimmed.startsWith('{') || !trimmed.endsWith('}')) return null;
      final body = trimmed.substring(1, trimmed.length - 1);
      final result = <String, dynamic>{};
      // 简单分拆:不处理嵌套(我们的数据是扁平的)
      final regex = RegExp(r'"([^"]+)":\s*("(?:[^"\\]|\\.)*"|null|true|false|[-0-9.]+)');
      for (final match in regex.allMatches(body)) {
        final key = match.group(1)!;
        var val = match.group(2)!;
        if (val == 'null') {
          result[key] = null;
        } else if (val.startsWith('"') && val.endsWith('"')) {
          // 去掉首尾引号,反转义
          result[key] = val
              .substring(1, val.length - 1)
              .replaceAll('\\"', '"')
              .replaceAll('\\\\', '\\');
        } else {
          result[key] = val;
        }
      }
      return result;
    } catch (_) {
      return null;
    }
  }
}
