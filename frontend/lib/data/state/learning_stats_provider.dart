// 学习统计共享 Provider(Sprint 4.6 一致性:档案页/学习页同源)
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/learning_stats.dart';
import '../repositories/study_stats_repository.dart';
import 'profile_provider.dart';

final statsProvider = FutureProvider<LearningStats>((ref) {
  return StudyStatsRepository().computeStats();
});

/// 本周学习统计(PRD 6.3.1:会话/时长/题目,周一为周起点)
final weeklyStatsProvider = FutureProvider<WeekStats>((ref) {
  return StudyStatsRepository().computeWeeklyStats();
});

/// 学习页/档案页共用的三格数据:知识点数 / 连续天数 / 会话数
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final stats = await ref.watch(statsProvider.future);
  final topics = await ref.watch(profileTopicsProvider(null).future);
  return DashboardStats(
    topicCount: topics.length,
    streakDays: stats.streakDays,
    sessionCount: stats.completedSessionCount,
  );
});

class DashboardStats {
  final int topicCount;
  final int streakDays;
  final int sessionCount;

  const DashboardStats({
    this.topicCount = 0,
    this.streakDays = 0,
    this.sessionCount = 0,
  });
}
