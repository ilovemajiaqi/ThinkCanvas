// 我的页(原型 #page-me):用户头 + 统计 + AI 配置 + 外观 + 学习数据 + 关于
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/think_canvas_tokens.dart';
import '../../core/harness/llm_client.dart';
import '../../data/models/action.dart';
import '../../data/services/learning_data_service.dart';
import '../../data/state/chat_list_provider.dart';
import '../../data/state/favorites_provider.dart';
import '../../data/state/knowledge_provider.dart';
import '../../data/state/learning_stats_provider.dart';
import '../../data/state/profile_provider.dart';
import '../../data/state/settings_provider.dart';
import '../widgets/design/mascot_avatar.dart';
import '../widgets/design/tc_modal.dart';
import '../widgets/design/tc_setting_group.dart';
import '../widgets/design/tc_stat_cell.dart';
import 'settings_screen.dart';

class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = ref.watch(dashboardStatsProvider).valueOrNull;
    final notes = ref.watch(knowledgeNotesProvider).valueOrNull?.length ?? 0;
    final byok = ref.watch(byokProvider).valueOrNull;

    return Scaffold(
      backgroundColor: isDark ? TcTokens.darkBackground : TcTokens.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TcTokens.space4),
          children: [
            const SizedBox(height: 8),

            // 用户头
            Row(
              children: [
                const MascotAvatar(size: 64),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ThinkCanvas 用户',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                        ),
                      ),
                      Text(
                        '本机模式 · 数据不出设备',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? TcTokens.darkMutedForeground
                              : TcTokens.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: TcTokens.space4),

            // 学习统计
            const _SectionLabel('学习统计'),
            const SizedBox(height: TcTokens.space2),
            Row(
              children: [
                Expanded(
                  child: TcStatCell(
                    value: '${stats?.topicCount ?? 0}',
                    label: '知识点',
                  ),
                ),
                const SizedBox(width: TcTokens.space2),
                Expanded(
                  child: TcStatCell(
                    value: '${stats?.sessionCount ?? 0}',
                    label: '会话',
                  ),
                ),
                const SizedBox(width: TcTokens.space2),
                Expanded(
                  child: TcStatCell(
                    value: '$notes',
                    label: '笔记',
                  ),
                ),
              ],
            ),
            const SizedBox(height: TcTokens.space4),

            // AI 配置
            const _SectionLabel('AI 配置'),
            const SizedBox(height: TcTokens.space2),
            TcSettingGroup(
              rows: [
                TcSettingRow(
                  icon: Icons.auto_awesome,
                  label: '模型',
                  value: byok?.model ?? '未配置',
                  onTap: () => _openSettings(context),
                ),
                _ConnectionTestRow(
                  byok: byok,
                  onTapSettings: () => _openSettings(context),
                ),
              ],
            ),
            const SizedBox(height: TcTokens.space4),

            // 外观
            const _SectionLabel('外观'),
            const SizedBox(height: TcTokens.space2),
            TcSettingGroup(
              rows: [
                TcSettingRow(
                  icon: Icons.palette_outlined,
                  label: '主题',
                  value: '跟随系统',
                  onTap: () => _openSettings(context),
                ),
                const TcSettingRow(
                  icon: Icons.language,
                  label: '语言',
                  value: '中文',
                ),
              ],
            ),
            const SizedBox(height: TcTokens.space4),

            // 学习数据
            const _SectionLabel('学习数据'),
            const SizedBox(height: TcTokens.space2),
            TcSettingGroup(
              rows: [
                TcSettingRow(
                  icon: Icons.delete_outline,
                  label: '清除全部学习数据',
                  danger: true,
                  onTap: () => _clearLearningData(context, ref),
                ),
              ],
            ),
            const SizedBox(height: TcTokens.space4),

            // 关于
            const _SectionLabel('关于'),
            const SizedBox(height: TcTokens.space2),
            TcSettingGroup(
              rows: const [
                TcSettingRow(
                  icon: Icons.info_outline,
                  label: '版本',
                  value: 'v2.0.0',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _clearLearningData(BuildContext context, WidgetRef ref) async {
    final ok = await tcConfirm(
      context,
      title: '清除全部学习数据?',
      description: '将删除会话、学习档案、错题本与知识库,此操作不可恢复。',
      confirmText: '确认清除',
      danger: true,
    );
    if (!ok) return;
    final success = await LearningDataService().clearAll();
    // 刷新所有相关数据源
    ref.invalidate(statsProvider);
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(profileTopicsProvider(null));
    ref.invalidate(profileConsolidatingProvider);
    ref.invalidate(favoritesProvider);
    ref.invalidate(favoritesCountProvider);
    ref.invalidate(knowledgeNotesProvider);
    ref.read(chatListProvider.notifier).refresh();
    if (context.mounted) {
      tcToast(context, success ? '学习数据已清除' : '清除失败,请重试');
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
      ),
    );
  }
}

/// 测试连接行(有状态:点击后真实 ping,显示 可用/连接失败/未配置)
class _ConnectionTestRow extends StatefulWidget {
  final ByokConfig? byok;
  final VoidCallback onTapSettings;

  const _ConnectionTestRow({required this.byok, required this.onTapSettings});

  @override
  State<_ConnectionTestRow> createState() => _ConnectionTestRowState();
}

class _ConnectionTestRowState extends State<_ConnectionTestRow> {
  String _status = '未测试';
  bool _checking = false;
  Color _statusColor = TcTokens.mutedForeground;

  Future<void> _test() async {
    if (_checking) return;
    final byok = widget.byok;
    if (byok == null) {
      if (mounted) {
        tcToast(context, '请先配置 API Key');
        widget.onTapSettings();
      }
      return;
    }
    setState(() {
      _checking = true;
      _status = '测试中...';
      _statusColor = TcTokens.mutedForeground;
    });
    var ok = false;
    var errMsg = '';
    try {
      final client = LlmClient(apiKey: byok.apiKey, baseURL: byok.baseURL, model: byok.model);
      // 连通性探测:能完成一次非流式请求即视为可用(不传 max_tokens,避免部分服务拒绝该参数)
      await client
          .completeChat(
            [
              {'role': 'user', 'content': 'ping'},
            ],
          )
          .timeout(const Duration(seconds: 45));
      ok = true;
    } catch (e) {
      ok = false;
      errMsg = e.toString().replaceAll('\n', ' ');
      if (errMsg.length > 60) errMsg = '${errMsg.substring(0, 60)}…';
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _status = ok ? '可用' : '连接失败';
      _statusColor = ok ? TcTokens.success : TcTokens.danger;
    });
    tcToast(context, ok ? '连接可用' : '连接失败: $errMsg');
  }

  @override
  Widget build(BuildContext context) {
    return TcSettingRow(
      icon: _checking ? Icons.hourglass_top : Icons.check_circle_outline,
      label: '测试连接',
      value: _status,
      valueColor: _statusColor,
      onTap: _test,
    );
  }
}
