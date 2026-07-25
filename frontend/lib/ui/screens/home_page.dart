// 首页(原型 #page-home):hero 拍照提问 + 工具宫格 + 最近会话
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/think_canvas_tokens.dart';
import '../../data/models/chat.dart';
import '../../data/state/camera_provider.dart';
import '../../data/state/chat_list_provider.dart';
import '../../utils/relative_time.dart';
import '../widgets/design/mascot_avatar.dart';
import '../widgets/design/tc_card.dart';
import '../widgets/design/tc_section_head.dart';
import '../widgets/design/tc_tool_cell.dart';
import 'chat_list_screen.dart';
import 'chat_screen.dart';
import 'chat_search_page.dart';
import 'knowledge_page.dart';
import 'mistakes_page.dart';
import 'profile_page.dart';
import 'settings_screen.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _newChat(BuildContext context, WidgetRef ref) async {
    final id = await ref.read(chatListProvider.notifier).createChat();
    if (id == null || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(chatId: id)),
    );
  }

  void _openChat(BuildContext context, String chatId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(chatId: chatId)),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  /// 拍照提问:直接打开相机 → 裁剪 → 压缩 → 新建会话并携带图片
  Future<void> _photoQuestion(BuildContext context, WidgetRef ref) async {
    final img = await takePhotoWithCrop(context);
    if (img == null || !context.mounted) return;
    final id = await ref.read(chatListProvider.notifier).createChat();
    if (id == null || !context.mounted) return;
    ref.read(selectedImagesProvider.notifier).clear();
    ref.read(selectedImagesProvider.notifier).add(img);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(chatId: id)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chatsAsync = ref.watch(chatListProvider);
    final chats = chatsAsync.valueOrNull ?? const [];

    return Scaffold(
      backgroundColor: isDark ? TcTokens.darkBackground : TcTokens.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TcTokens.space4),
          children: [
            // 头部:品牌 + 设置
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: Row(
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Think',
                      children: [
                        TextSpan(
                          text: 'Canvas',
                          style: TextStyle(color: TcTokens.primary),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                    ),
                  ),
                  const Spacer(),
                  _IconBtn(
                    icon: Icons.search,
                    onTap: () => _push(context, const ChatSearchPage()),
                  ),
                  const SizedBox(width: 8),
                  _IconBtn(
                    icon: Icons.settings_outlined,
                    onTap: () => _push(context, const SettingsScreen()),
                  ),
                ],
              ),
            ),

            // hero 对话学习(新建 AI 会话)
            _HeroCard(
              title: '对话学习',
              subtitle: '乐乐陪你,AI 边讲边画',
              onTap: () => _newChat(context, ref),
            ),

            const SizedBox(height: TcTokens.space4),

            // 工具宫格
            Row(
              children: [
                Expanded(
                  child: TcToolCell(
                    icon: Icons.photo_camera_outlined,
                    title: '拍照提问',
                    subtitle: '拍照后裁剪提问',
                    onTap: () => _photoQuestion(context, ref),
                  ),
                ),
                const SizedBox(width: TcTokens.space2),
                Expanded(
                  child: TcToolCell(
                    icon: Icons.star_outline,
                    title: '错题本',
                    subtitle: '收藏与复习',
                    onTap: () => _push(context, const MistakesPage()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: TcTokens.space2),
            Row(
              children: [
                Expanded(
                  child: TcToolCell(
                    icon: Icons.book_outlined,
                    title: '知识库',
                    subtitle: '沉淀采纳笔记',
                    onTap: () => _push(context, const KnowledgePage()),
                  ),
                ),
                const SizedBox(width: TcTokens.space2),
                Expanded(
                  child: TcToolCell(
                    icon: Icons.trending_up,
                    title: '学习档案',
                    subtitle: '掌握度与知识点',
                    onTap: () => _push(context, const ProfilePage()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: TcTokens.space4),

            // 最近会话
            TcSectionHead(
              title: '最近会话',
              linkText: '查看全部',
              onLink: () => _push(context, const ChatListScreen()),
            ),
            const SizedBox(height: TcTokens.space2),
            if (chats.isEmpty)
              TcCard(
                child: Text(
                  '还没有对话,点击"拍照提问"开始学习',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? TcTokens.darkMutedForeground
                        : TcTokens.mutedForeground,
                  ),
                ),
              )
            else
              for (final chat in chats.take(5)) ...[
                TcCard(
                  onTap: () => _openChat(context, chat['id'] as String),
                  child: _SessionRow(chat: ChatMeta.fromJson(chat)),
                ),
                const SizedBox(height: TcTokens.space2),
              ],
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TcTokens.radiusLg),
        child: Ink(
          height: 96,
          padding: const EdgeInsets.all(TcTokens.space5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TcTokens.radiusLg),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [TcTokens.primary, Color(0xFFFBBF24)],
            ),
          ),
          child: Row(
            children: [
              const MascotAvatar(size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.35,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: Colors.white, height: 1.5),
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chevron_right, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final ChatMeta chat;

  const _SessionRow({required this.chat});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final running = chat.status == 'running';
    return Row(
      children: [
        Icon(
          running ? Icons.hourglass_top : Icons.trending_up,
          size: 18,
          color: running ? TcTokens.primary : TcTokens.mutedForeground,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chat.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                ),
              ),
              Text(
                formatRelativeTime(parseIso(chat.updatedAt)),
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? TcTokens.darkMutedForeground : TcTokens.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        if (running)
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: TcTokens.primary,
              shape: BoxShape.circle,
            ),
          )
        else
          Icon(
            Icons.chevron_right,
            size: 18,
            color: isDark ? TcTokens.darkOutline : const Color(0xFFA8A29E),
          ),
      ],
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(TcTokens.radiusFull),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark ? TcTokens.darkSurface : TcTokens.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: TcTokens.primary),
      ),
    );
  }
}
