// Skill 注册表单测(D36)
// 关键词触发 / 无命中不返回 / 历史上下文参与匹配 / 去重 / buildSkillsPrompt / 数量上限
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/core/harness/skills.dart';

void main() {
  group('detectSkills', () {
    test('数学解题关键词 → math-solve', () {
      final matched = detectSkills('帮我解这个方程 x^2=4', []);
      expect(matched.map((s) => s.name), contains('math-solve'));
    });

    test('画流程图关键词 → diagram', () {
      final matched = detectSkills('画一个登录流程图', []);
      expect(matched.map((s) => s.name), contains('diagram'));
    });

    test('知识梳理关键词 → knowledge-map', () {
      final matched = detectSkills('帮我梳理一下二次函数的知识体系', []);
      expect(matched.map((s) => s.name), contains('knowledge-map'));
    });

    test('物理关键词 → physics', () {
      final matched = detectSkills('一道关于牛顿第二定律的物理题', []);
      expect(matched.map((s) => s.name), contains('physics'));
    });

    test('学习方法关键词 → study-method', () {
      final matched = detectSkills('单词老是记不住,怎么学', []);
      expect(matched.map((s) => s.name), contains('study-method'));
    });

    test('无命中 → 空列表', () {
      final matched = detectSkills('今天天气怎么样', []);
      expect(matched, isEmpty);
    });

    test('历史 user 消息参与匹配(当前 prompt 无关键词)', () {
      final context = [
        {'role': 'user', 'content': '帮我画一个数据处理的流程'},
        {'role': 'assistant', 'content': '好的'},
      ];
      final matched = detectSkills('继续', context);
      expect(matched.map((s) => s.name), contains('diagram'));
    });

    test('同一条同时命中多个 skill 均返回', () {
      final matched = detectSkills('先画图再总结一下这个物理实验的流程', []);
      final names = matched.map((s) => s.name).toList();
      expect(names, contains('physics'));
      expect(names, contains('diagram'));
      expect(names, contains('knowledge-map'));
    });

    test('skill name 唯一(不重复)', () {
      final matched = detectSkills('帮我解方程并画一下流程', []);
      final names = matched.map((s) => s.name).toList();
      expect(names.toSet().length, names.length);
    });
  });

  group('detectSkillsWithLimit', () {
    test('超过 maxSkills 时截断', () {
      final matched = detectSkillsWithLimit(
        '解方程并画流程再总结', // 命中 math-solve/diagram/knowledge-map
        [],
        maxSkills: 2,
      );
      expect(matched.length, lessThanOrEqualTo(2));
    });
  });

  group('buildSkillsPrompt', () {
    test('空列表 → 空串', () {
      expect(buildSkillsPrompt([]), '');
    });

    test('含 skill → 拼接对应 promptFragment', () {
      final text = buildSkillsPrompt(
          detectSkills('帮我解这个方程 x^2=4', []));
      expect(text, isNotEmpty);
      expect(text, contains('数学解题规范'));
    });
  });
}
