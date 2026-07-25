// StudyStatsRepository 学习统计 Repository(Sprint 0.3)
// 实时计算统计,失败降级为空统计
import '../db/study_stats_dao.dart';
import '../models/learning_stats.dart';
import 'repository_guard.dart';

class StudyStatsRepository {
  final StudyStatsDao _dao;

  StudyStatsRepository({StudyStatsDao? dao}) : _dao = dao ?? StudyStatsDao();

  Future<LearningStats> computeStats() {
    return guard(
      () => _dao.compute(),
      fallback: const LearningStats(),
      message: '学习统计计算失败,降级为空统计',
    );
  }

  /// 本周统计(PRD 6.3.1);失败降级为空统计
  Future<WeekStats> computeWeeklyStats({DateTime? now}) {
    return guard(
      () => _dao.weeklyStats(now: now),
      fallback: const WeekStats(),
      message: '本周统计计算失败,降级为空统计',
    );
  }
}
