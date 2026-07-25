// 学习进度视图(PRD 6.3.1,重构学习 tab)
// 本周学习(会话/时长/题目) + 连续天数 + 学习资产 + 最近会话时间线 + 待巩固清单
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/think_canvas_tokens.dart';
import '../../data/models/mastery_level.dart';
import '../../data/state/chat_list_provider.dart';
import '../../data/state/learning_stats_provider.dart';
import '../../data/state/profile_provider.dart';
import '../../utils/relative_time.dart';
import '../widgets/design/tc_card.dart';
import '../widgets/design/tc_list_row.dart';
import '../widgets/design/tc_section_head.dart';
import '../widgets/design/tc_stat_cell.dart';
import 'chat_nav.dart';
import 'chat_screen.dart';
import 'knowledge_page.dart';
import 'mistakes_page.dart';
import 'profile_page.dart';

class LearnPage extends ConsumerWidget {
  const LearnPage({super.key});

  static const _reviewPrompt = '请针对我待巩固的知识点出题讲解';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statsAsync = ref.watch(statsProvider);
    final weeklyAsync = ref.watch(weeklyStatsProvider);
    final consolidatingAsync = ref.watch(profileConsolidatingProvider);
    final masteredAsync = ref.watch(profileTopicsProvider(MasteryLevel.mastered));
    final chatsAsync = ref.watch(chatListProvider);

    final stats = statsAsync.valueOrNull;
    final weekly = weeklyAsync.valueOrNull;
    final consolidating = consolidatingAsync.valueOrNull ?? const [];
    final chats = chatsAsync.valueOrNull ?? const [];

    // 复习进度(与档案页同源 dashboardStatsProvider / profileTopicsProvider)
    final dash = ref.watch(dashboardStatsProvider).valueOrNull;
    final topicTotal = dash?.topicCount ?? 0;
    final masteredCount = masteredAsync.valueOrNull?.length ?? 0;
    final progress = topicTotal == 0 ? 0 : (masteredCount / topicTotal * 100).round();

    return Scaffold(
      backgroundColor: isDark ? TcTokens.darkBackground : TcTokens.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TcTokens.space4),
          children: [
            const SizedBox(height: 8),
            Text(
              '学习',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
              ),
            ),
            const SizedBox(height: TcTokens.space3),

            // 本周学习
            const TcSectionHead(title: '本周学习'),
            const SizedBox(height: TcTokens.space2),
            Row(
              children: [
                Expanded(
                  child: TcStatCell(
                    value: '${weekly?.sessionCount ?? 0}',
                    label: '会话',
                  ),
                ),
                const SizedBox(width: TcTokens.space2),
                Expanded(
                  child: TcStatCell(
                    value: _formatMinutes(weekly?.duration),
                    label: '时长(分)',
                  ),
                ),
                const SizedBox(width: TcTokens.space2),
                Expanded(
                  child: TcStatCell(
                    value: '${weekly?.questionCount ?? 0}',
                    label: '题目',
                  ),
                ),
              ],
            ),
            const SizedBox(height: TcTokens.space2),

            // 连续学习天数(与档案页同源 statsProvider)
            TcCard(
              child: Row(
                children: [
                  Icon(Icons.local_fire_department, color: TcTokens.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '连续学习',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                      ),
                    ),
                  ),
                  Text(
                    '${stats?.streakDays ?? 0} 天',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: TcTokens.primary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TcTokens.space4),

            // 学习资产(原型)
            const TcSectionHead(title: '学习资产'),
            const SizedBox(height: TcTokens.space2),
            TcListRow(
              icon: Icons.star_outline,
              title: '错题本',
              subtitle: '收藏与复习',
              trailingText: '待复习',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MistakesPage()),
              ),
            ),
            const SizedBox(height: TcTokens.space2),
            TcListRow(
              icon: Icons.book_outlined,
              title: '知识库',
              subtitle: '沉淀采纳笔记',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const KnowledgePage()),
              ),
            ),
            const SizedBox(height: TcTokens.space2),
            TcListRow(
              icon: Icons.trending_up,
              title: '学习档案',
              subtitle: '掌握度与知识点地图',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              ),
            ),
            const SizedBox(height: TcTokens.space4),

            // 最近会话时间线
            const TcSectionHead(title: '最近会话'),
            const SizedBox(height: TcTokens.space2),
            if (chats.isEmpty)
              TcCard(
                child: Text(
                  '完成一次对话后,这里会展示你的学习轨迹',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                  ),
                ),
              )
            else
              for (final chat in chats.take(6)) ...[
                TcListRow(
                  icon: Icons.chat_bubble_outline,
                  title: chat['title'] as String? ?? '',
                  subtitle: formatRelativeTime(parseIso(chat['updatedAt'] as String?)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(chatId: chat['id'] as String),
                    ),
                  ),
                ),
                const SizedBox(height: TcTokens.space2),
              ],
            const SizedBox(height: TcTokens.space4),

            // 待巩固清单
            TcSectionHead(
              title: '待巩固清单(${consolidating.length})',
              trailing: Text(
                '$progress%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: TcTokens.primary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: TcTokens.space2),
            // 复习进度条
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: isDark ? TcTokens.darkSurfaceContainer : TcTokens.surfaceContainer,
                borderRadius: BorderRadius.circular(TcTokens.radiusFull),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: topicTotal == 0 ? 0 : (progress / 100),
                child: Container(
                  decoration: BoxDecoration(
                    color: TcTokens.primary,
                    borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                  ),
                ),
              ),
            ),
            const SizedBox(height: TcTokens.space3),

            if (consolidating.isEmpty)
              TcCard(
                child: Text(
                  '暂无待巩固知识点',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? TcTokens.darkMutedForeground
                        : TcTokens.mutedForeground,
                  ),
                ),
              )
            else
              for (final p in consolidating.take(5)) ...[
                TcListRow(
                  icon: Icons.error_outline,
                  title: p.topic,
                  subtitle: p.lastStudiedAt != null
                      ? '上次 ${formatRelativeTime(p.lastStudiedAt!.toLocal())}'
                      : '尚未学习',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: TcTokens.primary,
                      borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                    ),
                    child: const Text(
                      '去复习',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  onTap: () => openNewChat(
                    context,
                    ref,
                    initialPrompt: _reviewPrompt,
                  ),
                ),
                const SizedBox(height: TcTokens.space2),
              ],
          ],
        ),
      ),
    );
  }

  static String _formatMinutes(Duration? d) {
    if (d == null || d == Duration.zero) return '0';
    return '${d.inMinutes}';
  }
}
