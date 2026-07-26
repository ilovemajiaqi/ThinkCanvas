// 隐私与安全审计测试(Sprint 6.7)
// 验收口径:API Key 不落 SQLite、不打印日志;学习数据仅本地存储
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/data/db/app_schema.dart';

void main() {
  group('SQLite 不落 API Key (6.7)', () {
    test('四张表建表 SQL 均不含 apiKey/api_key 字段', () {
      final schema = [
        createChatTableSql,
        createProfileTableSql,
        createFavoritesTableSql,
        createKnowledgeTableSql,
      ].join('\n');
      expect(schema.contains('apiKey'), isFalse);
      expect(schema.contains('api_key'), isFalse);
    });

    test('学习数据仅本地存储:LocalDb 走应用文档目录,无远端地址', () {
      final src = File('lib/core/harness/local_db.dart').readAsStringSync();
      expect(src.contains('getApplicationDocumentsDirectory'), isTrue);
      expect(
        src.contains('http://') || src.contains('https://'),
        isFalse,
        reason: '学习数据不应指向任何远程地址',
      );
    });
  });

  group('日志不输出 API Key (6.7)', () {
    test('lib 源码无 print/debugPrint 输出 apiKey', () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue, reason: '需在 frontend 目录运行');
      final offenders = <String>[];
      for (final f in libDir.listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        final lines = f.readAsStringSync().split('\n');
        for (final line in lines) {
          final t = line.trim();
          if ((t.contains('print(') || t.contains('debugPrint(')) &&
              t.contains('apiKey')) {
            offenders.add('${f.path}: $t');
          }
        }
      }
      expect(offenders, isEmpty,
          reason: '检测到可能泄露 API Key 的日志输出: $offenders');
    });

    test('apiKey 仅出现在授权的安全相关文件', () {
      final libDir = Directory('lib');
      final allowed = <String>[
        'core/harness/llm_client.dart',
        'data/services/secure_storage_service.dart',
        'data/state/settings_provider.dart',
        'data/models/action.dart',
        'data/models/action.freezed.dart',
        'data/models/action.g.dart',
        'ui/screens/settings_screen.dart',
        'ui/screens/me_page.dart',
        'data/state/chat_detail_provider.dart',
        'utils/ws_error_codes.dart',
      ];
      final unexpected = <String>[];
      for (final f in libDir.listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        // 统一斜杠,避免 Windows 反斜杠路径匹配失败
        final norm = f.path.replaceAll('\\', '/');
        if (allowed.any((a) => norm.contains(a))) continue;
        if (f.readAsStringSync().contains('apiKey')) {
          unexpected.add(norm);
        }
      }
      expect(unexpected, isEmpty,
          reason: 'apiKey 出现在预期之外的文件: $unexpected');
    });
  });
}
