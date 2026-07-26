// 模型 JSON 序列化/反序列化测试(Sprint 0.2)
// 覆盖 PRD 6.1.5 / 6.2.5 / 6.10.5 字段
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/data/models/favorite_item.dart';
import 'package:thinkcanvas/data/models/knowledge_item.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/models/profile.dart';

void main() {
  group('MasteryLevel', () {
    test('wireValue 与 name 一致', () {
      expect(MasteryLevel.unknown.wireValue, 'unknown');
      expect(MasteryLevel.reviewing.wireValue, 'reviewing');
      expect(MasteryLevel.mastered.wireValue, 'mastered');
    });

    test('fromWireValue 未知值降级 unknown', () {
      expect(MasteryLevelX.fromWireValue('mastered'), MasteryLevel.mastered);
      expect(MasteryLevelX.fromWireValue('未知'), MasteryLevel.unknown);
      expect(MasteryLevelX.fromWireValue(null), MasteryLevel.unknown);
    });
  });

  group('Profile (PRD 6.1.5)', () {
    test('toJson/fromJson 往返', () {
      final p = Profile(
        topic: '二次函数',
        mastery: MasteryLevel.reviewing,
        sessionCount: 3,
        lastStudiedAt: DateTime.utc(2026, 7, 20, 8, 30),
        masteryHistory: [
          {
            'at': '2026-07-20T08:30:00.000Z',
            'from': 'unknown',
            'to': 'reviewing',
          },
        ],
        locked: false,
      );
      final json = p.toJson();
      expect(json['topic'], '二次函数');
      expect(json['mastery'], 'reviewing');
      expect(json['sessionCount'], 3);
      expect(json['locked'], isFalse);
      expect(json['masteryHistory'], isA<List<Map<String, dynamic>>>());

      final restored = Profile.fromJson(json);
      expect(restored, p);
    });

    test('缺失字段走默认值', () {
      final p = Profile.fromJson({'topic': '数列'});
      expect(p.mastery, MasteryLevel.unknown);
      expect(p.sessionCount, 0);
      expect(p.locked, isFalse);
      expect(p.lastStudiedAt, isNull);
      expect(p.masteryHistory, isEmpty);
    });
  });

  group('FavoriteItem (PRD 6.2.5)', () {
    test('toJson/fromJson 往返', () {
      final f = FavoriteItem(
        id: 'f-1',
        sessionId: 's-1',
        messageId: 'm-1',
        messageType: 'user',
        contentSnapshot: '求 y=x² 的顶点坐标',
        topic: '二次函数',
        collectedAt: DateTime.utc(2026, 7, 21, 2, 2),
        status: 'pending',
      );
      final restored = FavoriteItem.fromJson(f.toJson());
      expect(restored, f);
    });

    test('缺失字段走默认值(messageType=user,status=pending)', () {
      final f = FavoriteItem.fromJson({
        'id': 'f-2',
        'sessionId': 's-2',
        'messageId': 'm-2',
        'contentSnapshot': '',
        'collectedAt': '2026-07-21T02:02:00.000Z',
      });
      expect(f.messageType, 'user');
      expect(f.status, 'pending');
      expect(f.topic, isNull);
    });
  });

  group('KnowledgeItem (PRD 6.10.5)', () {
    test('toJson/fromJson 往返', () {
      final k = KnowledgeItem(
        id: 'k-1',
        contentSnapshot: '# 二次函数顶点公式',
        sessionId: 's-1',
        topic: '二次函数',
        adoptedAt: DateTime.utc(2026, 7, 21, 3, 0),
      );
      final restored = KnowledgeItem.fromJson(k.toJson());
      expect(restored, k);
    });

    test('topic 可空', () {
      final k = KnowledgeItem.fromJson({
        'id': 'k-2',
        'contentSnapshot': '未分类笔记',
        'sessionId': 's-2',
        'adoptedAt': '2026-07-21T03:00:00.000Z',
      });
      expect(k.topic, isNull);
    });
  });
}
