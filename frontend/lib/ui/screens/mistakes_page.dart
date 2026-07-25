// 错题本页(原型 #page-mistakes)
// 左滑删除 + 复习这道题 + 已掌握(更新档案锁定)(Sprint 3.3-3.6)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/think_canvas_tokens.dart';
import '../../data/models/favorite_item.dart';
import '../../data/models/mastery_level.dart';
import '../../data/repositories/favorite_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/state/favorites_provider.dart';
import '../../data/state/learning_stats_provider.dart';
import '../../data/state/profile_provider.dart';
import '../../utils/relative_time.dart';
import '../widgets/design/tc_card.dart';
import '../widgets/design/tc_chip.dart';
import '../widgets/design/tc_modal.dart';
import '../widgets/design/tc_section_head.dart';
import 'chat_nav.dart';

enum _StatusFilter {
  all,
  reviewing,
  mastered,
}

class MistakesPage extends ConsumerStatefulWidget {
  const MistakesPage({super.key});

  @override
  ConsumerState<MistakesPage> createState() => _MistakesPageState();
}

class _MistakesPageState extends ConsumerState<MistakesPage> {
  _StatusFilter _filter = _StatusFilter.all;

  Future<void> _deleteFavorite(FavoriteItem item) async {
    await FavoriteRepository().removeFavorite(item.id);
    _refresh();
    if (mounted) tcToast(context, '已移出错题本');
  }

  /// 复习这道题(Sprint 3.4):预填原题新建独立会话;档案注入与后处理由 S2/S1 自动生效
  Future<void> _review(FavoriteItem item) async {
    await openNewChat(
      context,
      ref,
      initialPrompt: item.contentSnapshot.trim().isEmpty
          ? '复习这道题'
          : item.contentSnapshot,
    );
  }

  /// 已掌握(Sprint 3.5):档案 topic 置 mastered 且锁定;错题本状态置 mastered
  Future<void> _markMastered(FavoriteItem item) async {
    final ok = await tcConfirm(
      context,
      title: '标记为已掌握?',
      description: '将移出错题本,并把知识点掌握度更新为已掌握(锁定后不受隐式降级影响)。',
      confirmText: '确认',
    );
    if (!ok) return;
    if (item.topic != null) {
      await ProfileRepository().recordStudySession(
        item.topic!,
        newMastery: MasteryLevel.mastered,
        locked: true,
      );
    }
    await FavoriteRepository().markMastered(item.id);
    _refresh();
    if (mounted) tcToast(context, '已标记为已掌握');
  }

  void _refresh() {
    ref.invalidate(favoritesProvider);
    ref.invalidate(favoritesCountProvider);
    ref.invalidate(profileTopicsProvider(null));
    ref.invalidate(profileConsolidatingProvider);
    ref.invalidate(dashboardStatsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favoritesAsync = ref.watch(favoritesProvider);
    final count = ref.watch(favoritesCountProvider).valueOrNull ?? 0;
    final all = favoritesAsync.valueOrNull ?? const [];

    final filtered = all.where((f) {
      return switch (_filter) {
        _StatusFilter.all => true,
        _StatusFilter.reviewing => f.status == 'pending',
        _StatusFilter.mastered => f.status == 'mastered',
      };
    }).toList();

    // 按知识点分组
    final groups = <String, List<dynamic>>{};
    for (final f in filtered) {
      final key = f.topic ?? '未分类';
      groups.putIfAbsent(key, () => []).add(f);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('错题本'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '共 $count 条',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(TcTokens.space4),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in _StatusFilter.values) ...[
                  TcChip(
                    label: switch (f) {
                      _StatusFilter.all => '全部',
                      _StatusFilter.reviewing => '待巩固',
                      _StatusFilter.mastered => '已掌握',
                    },
                    selected: _filter == f,
                    onTap: () => setState(() => _filter = f),
                  ),
                  const SizedBox(width: TcTokens.space2),
                ],
              ],
            ),
          ),
          const SizedBox(height: TcTokens.space3),

          if (favoritesAsync.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (groups.isEmpty)
            TcCard(
              child: Text(
                '当前筛选无错题,在聊天中点击消息右上角星标即可收藏',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
            )
          else
            for (final entry in groups.entries) ...[
              TcSectionHead(
                title: entry.key,
                trailing: Text(
                  '${entry.value.length} 条',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                  ),
                ),
              ),
              const SizedBox(height: TcTokens.space2),
              for (final item in entry.value) ...[
                Dismissible(
                  key: Key('fav-${item.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: TcTokens.danger,
                      borderRadius: BorderRadius.circular(TcTokens.radiusLg),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _deleteFavorite(item),
                  child: _FavoriteCard(
                    snapshot: item.contentSnapshot,
                    collectedAt: item.collectedAt,
                    mastered: item.status == 'mastered',
                    onReview: () => _review(item),
                    onMaster: () => _markMastered(item),
                  ),
                ),
                const SizedBox(height: TcTokens.space2),
              ],
            ],
        ],
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final String snapshot;
  final DateTime collectedAt;
  final bool mastered;
  final VoidCallback onReview;
  final VoidCallback onMaster;

  const _FavoriteCard({
    required this.snapshot,
    required this.collectedAt,
    required this.mastered,
    required this.onReview,
    required this.onMaster,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final display = snapshot.trim().isEmpty ? '（空消息）' : snapshot;
    return TcCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star, size: 16, color: TcTokens.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  display,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.35,
                    color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '收藏于 ${formatRelativeTime(collectedAt.toLocal())} · ${mastered ? '已掌握' : '待巩固'}',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
            ),
          ),
          if (!mastered) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onReview,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('复习这道题', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onMaster,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('已掌握', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
