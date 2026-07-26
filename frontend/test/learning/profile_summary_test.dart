// 档案摘要生成测试(Sprint 2.1) + 系统提示拼装(Sprint 2.2)
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/core/harness/prompts.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/models/profile.dart';
import 'package:thinkcanvas/data/services/profile_summarizer.dart';

Profile _p(String topic, MasteryLevel m, {DateTime? last}) =>
    Profile(topic: topic, mastery: m, lastStudiedAt: last, sessionCount: 1);

void main() {
  group('buildSummary 基本结构', () {
    test('空档案返回空串(走标准系统提示)', () {
      expect(ProfileSummarizer.buildSummary([]), '');
    });

    test('仅已掌握 → 只含已掌握段', () {
      final s = ProfileSummarizer.buildSummary([
        _p('二次函数', MasteryLevel.mastered),
      ]);
      expect(s, contains('- 已掌握:'));
      expect(s, contains('二次函数'));
      expect(s, isNot(contains('- 待巩固/未掌握:')));
    });

    test('仅待巩固 → 只含待巩固段', () {
      final s = ProfileSummarizer.buildSummary([
        _p('数列', MasteryLevel.unknown),
      ]);
      expect(s, contains('- 待巩固/未掌握:'));
      expect(s, contains('数列'));
      expect(s, isNot(contains('- 已掌握:')));
    });

    test('混合 → 两段都有,待巩固在已掌握之前', () {
      final s = ProfileSummarizer.buildSummary([
        _p('二次函数', MasteryLevel.mastered),
        _p('三角函数', MasteryLevel.reviewing),
      ]);
      expect(s.indexOf('待巩固/未掌握'), lessThan(s.indexOf('已掌握')));
    });

    test('包含讲解要求指令(驱动 2.5 行为)', () {
      final s = ProfileSummarizer.buildSummary([
        _p('二次函数', MasteryLevel.mastered),
      ]);
      expect(s, contains('一句带过'));
      expect(s, contains('展开细讲'));
      expect(s, contains('从基础讲起'));
    });
  });

  group('buildSummary 排序与上限', () {
    test('待巩固按最近学习升序(最久未复习最前)', () {
      final s = ProfileSummarizer.buildSummary([
        _p('新概念', MasteryLevel.unknown, last: DateTime(2026, 7, 19)),
        _p('三角函数', MasteryLevel.reviewing, last: DateTime(2026, 7, 18)),
        _p('数列', MasteryLevel.unknown, last: DateTime(2026, 7, 1)),
      ]);
      final line = s.split('\n').firstWhere((l) => l.startsWith('- 待巩固'));
      expect(line.indexOf('数列'), lessThan(line.indexOf('三角函数')));
      expect(line.indexOf('三角函数'), lessThan(line.indexOf('新概念')));
    });

    test('已掌握按最近降序', () {
      final s = ProfileSummarizer.buildSummary([
        _p('a', MasteryLevel.mastered, last: DateTime(2026, 7, 1)),
        _p('b', MasteryLevel.mastered, last: DateTime(2026, 7, 20)),
        _p('c', MasteryLevel.mastered, last: DateTime(2026, 7, 10)),
      ]);
      final line = s.split('\n').firstWhere((l) => l.startsWith('- 已掌握'));
      expect(line.indexOf('b'), lessThan(line.indexOf('c')));
      expect(line.indexOf('c'), lessThan(line.indexOf('a')));
    });

    test('空学习时间排最后', () {
      final s = ProfileSummarizer.buildSummary([
        _p('无时间', MasteryLevel.unknown, last: null),
        _p('有时间', MasteryLevel.unknown, last: DateTime(2026, 7, 20)),
      ]);
      final line = s.split('\n').firstWhere((l) => l.startsWith('- 待巩固'));
      expect(line.indexOf('有时间'), lessThan(line.indexOf('无时间')));
    });

    test('超过 20 个知识点 → 保留前 20(待巩固优先,已掌握被裁)', () {
      final topics = <Profile>[];
      for (var i = 0; i < 20; i++) {
        topics.add(_p('待巩固$i', MasteryLevel.reviewing, last: DateTime(2026, 7, i + 1)));
      }
      for (var i = 0; i < 5; i++) {
        topics.add(_p('已掌握$i', MasteryLevel.mastered, last: DateTime(2026, 7, i + 1)));
      }
      final s = ProfileSummarizer.buildSummary(topics);
      expect(s, contains('待巩固19'));
      expect(s, isNot(contains('已掌握0')));
    });
  });

  group('buildSummary 字符预算', () {
    test('总长不超过预算,且待巩固仍保留', () {
      final topics = <Profile>[];
      for (var i = 0; i < 20; i++) {
        topics.add(_p('知识点名称比较长的待巩固概念$i', MasteryLevel.reviewing,
            last: DateTime(2026, 7, (i % 28) + 1)));
      }
      final s = ProfileSummarizer.buildSummary(topics);
      expect(s.length, lessThanOrEqualTo(ProfileSummarizer.maxSummaryChars));
      expect(s, contains('待巩固/未掌握'));
    });

    test('混合超预算时优先保住待巩固', () {
      final topics = <Profile>[];
      for (var i = 0; i < 15; i++) {
        topics.add(_p('待巩固概念$i', MasteryLevel.unknown,
            last: DateTime(2026, 7, (i % 28) + 1)));
      }
      for (var i = 0; i < 15; i++) {
        topics.add(_p('已掌握概念$i', MasteryLevel.mastered,
            last: DateTime(2026, 7, (i % 28) + 1)));
      }
      final s = ProfileSummarizer.buildSummary(topics);
      expect(s.length, lessThanOrEqualTo(ProfileSummarizer.maxSummaryChars));
      expect(s, contains('待巩固/未掌握'));
    });
  });

  group('buildSystemPrompt (Sprint 2.2)', () {
    test('空/空串 → 标准系统提示', () {
      expect(buildSystemPrompt(), systemPrompt);
      expect(buildSystemPrompt(profileSummary: ''), systemPrompt);
      expect(buildSystemPrompt(profileSummary: '   '), systemPrompt);
    });

    test('非空摘要 → 追加为标准提示附录', () {
      final result = buildSystemPrompt(profileSummary: '## 学生档案(AI 感知)\n- 已掌握:二次函数');
      expect(result, startsWith(systemPrompt));
      expect(result, contains('## 学生档案(AI 感知)'));
      expect(result, contains('二次函数'));
    });
  });
}
