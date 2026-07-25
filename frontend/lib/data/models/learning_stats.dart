// LearningStats 学习统计结果(PRD 6.3 口径,由 StudyStatsDao 实时计算,不落库)
class LearningStats {
  /// 完成的会话数(排除中止与从未发消息的空会话)
  final int completedSessionCount;

  /// 用户消息题目数(含文字与图片提问)
  final int questionCount;

  /// 累计学习时长(会话创建到结束/中止的时间差累加)
  final Duration totalDuration;

  /// 连续学习天数(自最近会话日期向前连续存在会话的天数,上限 365)
  final int streakDays;

  const LearningStats({
    this.completedSessionCount = 0,
    this.questionCount = 0,
    this.totalDuration = Duration.zero,
    this.streakDays = 0,
  });
}

/// 本周学习统计(PRD 6.3.1:会话次数/累计时长/题目数,周一为周起点)
class WeekStats {
  /// 本周完成的会话数(排除中止与空会话)
  final int sessionCount;

  /// 本周累计学习时长(会话时间窗与本周窗口的交集,跨天/跨周正确切分)
  final Duration duration;

  /// 本周创建会话内的用户消息题目数
  final int questionCount;

  const WeekStats({
    this.sessionCount = 0,
    this.duration = Duration.zero,
    this.questionCount = 0,
  });
}
