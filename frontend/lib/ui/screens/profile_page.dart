// 学习档案页(原型 #page-profile / Sprint 1.6)
// 头部统计 + 筛选 + 知识点地图 + 详情展开 + 复习入口
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/think_canvas_tokens.dart';
import '../../data/models/mastery_level.dart';
import '../../data/models/profile.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/state/learning_stats_provider.dart';
import '../../data/state/profile_provider.dart';
import '../../utils/relative_time.dart';
import '../widgets/design/tc_card.dart';
import '../widgets/design/tc_chip.dart';
import '../widgets/design/tc_mastery_pill.dart';
import '../widgets/design/tc_modal.dart';
import '../widgets/design/tc_review_bar.dart';
import '../widgets/design/tc_stat_cell.dart';
import 'chat_nav.dart';

enum _ProfileFilter {
  all,
  mastered,
  reviewing,
  unknown,
}

extension _FilterX on _ProfileFilter {
  MasteryLevel? get mastery => switch (this) {
        _ProfileFilter.all => null,
        _ProfileFilter.mastered => MasteryLevel.mastered,
        _ProfileFilter.reviewing => MasteryLevel.reviewing,
        _ProfileFilter.unknown => MasteryLevel.unknown,
      };

  String get label => switch (this) {
        _ProfileFilter.all => '全部',
        _ProfileFilter.mastered => '已掌握',
        _ProfileFilter.reviewing => '待巩固',
        _ProfileFilter.unknown => '未掌握',
      };
}

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  static const reviewPrompt = '请针对我待巩固的知识点出题讲解';

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  _ProfileFilter _filter = _ProfileFilter.all;
  final Set<String> _expanded = {};

  @override
  void initState() {
    super.initState();
    // 打开页面时刷新档案/统计(后处理可能刚完成,provider 需失效才取最新)
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  void _refresh() {
    ref.invalidate(profileTopicsProvider(null));
    ref.invalidate(profileTopicsProvider(_filter.mastery));
    ref.invalidate(profileConsolidatingProvider);
    ref.invalidate(dashboardStatsProvider);
  }

  /// 手动设置掌握度(独立于错题本;已掌握→锁定,其余→解锁)
  Future<void> _setMastery(Profile p, MasteryLevel mastery) async {
    await ProfileRepository().setMastery(p.topic, mastery);
    _refresh();
    if (mounted) {
      tcToast(
        context,
        mastery == MasteryLevel.mastered ? '已标记为已掌握' : '掌握度已更新',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final topicsAsync = ref.watch(profileTopicsProvider(_filter.mastery));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = statsAsync.valueOrNull;
    final topics = topicsAsync.valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('学习档案')),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(TcTokens.space4),
          children: [
          // 头部统计
          Row(
            children: [
              Expanded(
                child: TcStatCell(value: '${stats?.topicCount ?? 0}', label: '知识点'),
              ),
              const SizedBox(width: TcTokens.space2),
              Expanded(
                child: TcStatCell(value: '${stats?.streakDays ?? 0}', label: '连续天数'),
              ),
              const SizedBox(width: TcTokens.space2),
              Expanded(
                child: TcStatCell(value: '${stats?.sessionCount ?? 0}', label: '会话'),
              ),
            ],
          ),
          const SizedBox(height: TcTokens.space4),

          // 筛选
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in _ProfileFilter.values) ...[
                  TcChip(
                    label: f.label,
                    selected: _filter == f,
                    onTap: () => setState(() => _filter = f),
                  ),
                  const SizedBox(width: TcTokens.space2),
                ],
              ],
            ),
          ),
          const SizedBox(height: TcTokens.space3),

          // 知识点地图
          Text(
            '知识点地图',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
            ),
          ),
          const SizedBox(height: TcTokens.space2),
          if (topicsAsync.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (topics.isEmpty)
            TcCard(
              child: Text(
                '还没有知识点,完成一次对话后这里会展示你的学习轨迹',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
            )
          else
            for (final p in topics) ...[
              TcCard(
                onTap: () => setState(() {
                  if (_expanded.contains(p.topic)) {
                    _expanded.remove(p.topic);
                  } else {
                    _expanded.add(p.topic);
                  }
                }),
                child: Column(
                  children: [
                    _TopicRow(
                      topic: p.topic,
                      sessionCount: p.sessionCount,
                      lastStudiedAt: p.lastStudiedAt,
                      expanded: _expanded.contains(p.topic),
                    ),
                    if (_expanded.contains(p.topic)) ...[
                      const SizedBox(height: TcTokens.space2),
                      _TopicDetail(
                        topic: p.topic,
                        profile: p,
                        onSetMastery: (m) => _setMastery(p, m),
                        onRelearn: () => openNewChat(
                          context,
                          ref,
                          initialPrompt: '重新学习:${p.topic}',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: TcTokens.space2),
            ],

          const SizedBox(height: TcTokens.space4),

          // 复习入口
          TcReviewBar(
            text: '待巩固知识点复习',
            buttonLabel: '去复习',
            onReview: () => openNewChat(context, ref, initialPrompt: ProfilePage.reviewPrompt),
          ),
        ],
        ),
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  final String topic;
  final int sessionCount;
  final DateTime? lastStudiedAt;
  final bool expanded;

  const _TopicRow({
    required this.topic,
    required this.sessionCount,
    required this.lastStudiedAt,
    required this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final last = lastStudiedAt != null ? formatRelativeTime(lastStudiedAt!.toLocal()) : '未学习';
    return Row(
      children: [
        Icon(Icons.trending_up, size: 18, color: TcTokens.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                topic,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                ),
              ),
              Text(
                '$sessionCount 次会话 · 最近 $last',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        Icon(
          expanded ? Icons.expand_less : Icons.expand_more,
          size: 18,
          color: isDark ? TcTokens.darkOutline : const Color(0xFFA8A29E),
        ),
      ],
    );
  }
}

class _TopicDetail extends StatelessWidget {
  final String topic;
  final Profile profile;
  final ValueChanged<MasteryLevel> onSetMastery;
  final VoidCallback onRelearn;

  const _TopicDetail({
    required this.topic,
    required this.profile,
    required this.onSetMastery,
    required this.onRelearn,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final history = profile.masteryHistory;
    final recent = history.length > 3 ? history.sublist(history.length - 3) : history;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(TcTokens.space3),
      decoration: BoxDecoration(
        color: isDark ? TcTokens.darkSurfaceContainer : TcTokens.surfaceContainer,
        borderRadius: BorderRadius.circular(TcTokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '当前掌握度',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
            ),
          ),
          const SizedBox(height: 4),
          TcMasteryPill(mastery: profile.mastery),
          const SizedBox(height: TcTokens.space2),
          // 手动设置掌握程度(独立于错题本;已掌握→锁定)
          Text(
            '掌握程度(手动)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final m in const [
                MasteryLevel.mastered,
                MasteryLevel.reviewing,
                MasteryLevel.unknown,
              ]) ...[
                TcChip(
                  label: switch (m) {
                    MasteryLevel.mastered => '已掌握',
                    MasteryLevel.reviewing => '待巩固',
                    MasteryLevel.unknown => '未掌握',
                  },
                  selected: profile.mastery == m,
                  onTap: () => onSetMastery(m),
                ),
                const SizedBox(width: TcTokens.space2),
              ],
            ],
          ),
          const SizedBox(height: TcTokens.space2),
          Text(
            '会话次数:${profile.sessionCount}',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
            ),
          ),
          Text(
            '最近学习:${profile.lastStudiedAt != null ? formatRelativeTime(profile.lastStudiedAt!.toLocal()) : '未学习'}',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
            ),
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: TcTokens.space2),
            Text(
              '掌握度变化',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
              ),
            ),
            const SizedBox(height: 4),
            for (final entry in recent.reversed)
              Text(
                '${formatRelativeTime(parseIso(entry['at'] as String?))}  ${_levelName(entry['from'] as String?)} → ${_levelName(entry['to'] as String?)}',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                ),
              ),
          ],
          const SizedBox(height: TcTokens.space2),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: onRelearn,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(80, 32),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: const Text('重新学习', style: TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }

  String _levelName(String? value) {
    return switch (value) {
      'mastered' => '已掌握',
      'reviewing' => '待巩固',
      'unknown' || null => '未掌握',
      _ => value,
    };
  }}
