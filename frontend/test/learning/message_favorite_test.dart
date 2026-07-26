// 消息→错题本快照映射 + 知识点推断测试(Sprint 3.2)
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/data/models/client_message.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/models/page.dart';
import 'package:thinkcanvas/data/models/profile.dart';
import 'package:thinkcanvas/data/services/message_favorite.dart';

void main() {
  group('favoriteSnapshotOf 各消息类型', () {
    test('用户消息 → type=user,内容=text', () {
      final s = favoriteSnapshotOf(UserMessage(id: 'm1', text: '求顶点坐标'));
      expect(s.messageType, 'user');
      expect(s.content, '求顶点坐标');
    });

    test('AI 消息 → type=agent', () {
      final s = favoriteSnapshotOf(AgentMessage(id: 'm2', text: '二次函数讲解'));
      expect(s.messageType, 'agent');
      expect(s.content, '二次函数讲解');
    });

    test('任务卡片 → type=task,内容=任务 content', () {
      final s = favoriteSnapshotOf(DelayedMessage(
        type: MessageType.ggb,
        id: 'm3',
        taskId: 't1',
        running: false,
        content: 'f(x)=x^2',
      ));
      expect(s.messageType, 'task');
      expect(s.content, 'f(x)=x^2');
    });

    test('页面创建消息 → type=page-create,内容=页面标题', () {
      final s = favoriteSnapshotOf(PageCreateMessage(
        id: 'm4',
        page: const Page(id: 'p1', title: '二次函数图像', type: 'ggb'),
      ));
      expect(s.messageType, 'page-create');
      expect(s.content, '二次函数图像');
    });

    test('错误消息 → type=error,内容=错误信息', () {
      final s = favoriteSnapshotOf(ErrorMessage(id: 'm5', message: '网络错误'));
      expect(s.messageType, 'error');
      expect(s.content, '网络错误');
    });
  });

  group('inferTopicFromContent 知识点推断', () {
    final topics = [
      const Profile(topic: '二次函数', mastery: MasteryLevel.mastered),
      const Profile(topic: '一元二次方程', mastery: MasteryLevel.reviewing),
    ];

    test('内容命中档案知识点 → 返回该 topic', () {
      expect(inferTopicFromContent('帮我解一元二次方程', topics), '一元二次方程');
    });

    test('未命中 → 返回 null(归入未分类)', () {
      expect(inferTopicFromContent('随便聊聊', topics), isNull);
    });

    test('空内容 → 返回 null', () {
      expect(inferTopicFromContent('', topics), isNull);
      expect(inferTopicFromContent('   ', topics), isNull);
    });

    test('命中多个 → 返回最先出现者', () {
      expect(
        inferTopicFromContent('二次函数与一元二次方程的关系', topics),
        '二次函数',
      );
    });

    test('topic 为空的档案条目不参与匹配', () {
      final empty = [const Profile(topic: '', mastery: MasteryLevel.unknown)];
      expect(inferTopicFromContent('abc', empty), isNull);
    });
  });
}
