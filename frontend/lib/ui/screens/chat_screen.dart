// 对话主页(D14: 三 Tab + PageView 横滑 + IndexedStack 保活)
// 进入时校验 BYOK 配置(纯本地,无需后端)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/think_canvas_tokens.dart';
import '../../data/models/client_message.dart';
import '../../data/services/camera_service.dart';
import '../../data/state/chat_detail_provider.dart';
import '../../data/state/favorites_provider.dart';
import '../../data/state/settings_provider.dart';
import '../widgets/board/board_container.dart';
import '../widgets/chat/chat_view.dart';
import '../widgets/chat/input_bar.dart';
import '../widgets/design/tc_modal.dart';
import '../widgets/notes/notes_view.dart';
import 'settings_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String? initialPrompt;

  const ChatScreen({super.key, required this.chatId, this.initialPrompt});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final PageController _pageController;
  bool _byokPromptShown = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _pageController = PageController();
    _tabController.addListener(_syncPageView);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initByokCheck());
  }

  void _initByokCheck() {
    // 监听 BYOK 状态变化(加载完成时触发)
    ref.listen(byokProvider, (previous, next) {
      next.whenData((byok) {
        if (byok == null && mounted && !_byokPromptShown) {
          _byokPromptShown = true;
          _showByokPrompt();
        }
      });
    });
    // 也检查当前状态(可能已加载完成)
    final current = ref.read(byokProvider);
    current.whenData((byok) {
      if (byok == null && mounted && !_byokPromptShown) {
        _byokPromptShown = true;
        _showByokPrompt();
      }
    });
  }

  void _showByokPrompt() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('请先配置 API Key')),
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    ).then((_) => ref.read(chatDetailProvider(widget.chatId).notifier).load());
  }

  void _syncPageView() {
    if (_tabController.indexIsChanging) {
      _pageController.jumpToPage(_tabController.index);
      setState(() {});  // 触发 IndexedStack/PageView 重建,确保切换生效
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_syncPageView);
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onSend(String prompt, List<dynamic> resources) {
    // resources 实际是 List<ProcessedImage>(来自 input_bar)
    final images = resources.cast<ProcessedImage>();
    ref.read(chatDetailProvider(widget.chatId).notifier).sendUserInput(prompt, images);
  }

  void _onAbort() {
    ref.read(chatDetailProvider(widget.chatId).notifier).abort();
  }

  Future<void> _onToggleFavorite(ClientMessage message) async {
    final added = await ref
        .read(chatDetailProvider(widget.chatId).notifier)
        .toggleFavorite(message);
    if (mounted) {
      tcToast(context, added ? '已加入错题本' : '已移出错题本');
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(chatDetailProvider(widget.chatId));
    final collectedIds =
        ref.watch(favoriteCollectedIdsProvider(widget.chatId)).valueOrNull ??
            const <String>{};

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 自定义头部:返回 + 居中标题 + 运行态
            _ChatHeader(
              title: detailAsync.when(
                loading: () => '加载中...',
                error: (_, _) => '加载失败',
                data: (state) => _titleFromState(state),
              ),
              running: detailAsync.valueOrNull?.isRunning == true,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            // 胶囊 Tab 导航(聊天/白板/笔记)
            _PillTabBar(
              index: _tabController.index,
              onChanged: (i) {
                _tabController.animateTo(i);
                _pageController.jumpToPage(i);
              },
            ),
            // 内容区
            Expanded(
              child: detailAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('加载失败: $e')),
                data: (state) {
                  // PageView 替代 IndexedStack:避免后台 WebView 持续 build
                  // physics: NeverScrollableScrollPhysics 禁用横滑,只走 TabBar
                  return PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // Tab 0: 聊天
                      Column(
                        children: [
                          Expanded(
                            child: ChatView(
                              messages: state.messages,
                              collectedIds: collectedIds,
                              onToggleFavorite: _onToggleFavorite,
                              onNavigateToBoard: (pageId) {
                                _tabController.animateTo(1);
                                _pageController.jumpToPage(1);
                              },
                            ),
                          ),
                          InputBar(
                            isRunning: state.isRunning,
                            onSend: _onSend,
                            onAbort: _onAbort,
                            initialText: widget.initialPrompt,
                          ),
                        ],
                      ),
                      // Tab 1: 白板
                      BoardContainer(pages: state.pages),
                      // Tab 2: 笔记
                      NotesView(
                        messages: state.messages,
                        pages: state.pages,
                        sessionId: widget.chatId,
                      ),
                    ],
                    onPageChanged: (i) {
                      if (_tabController.index != i) {
                        _tabController.animateTo(i);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _titleFromState(ChatDetailState state) {
    // 标题简化:显示消息数或状态
    if (state.isRunning) return '思考中...';
    return '对话';
  }

}

/// 会话页头部:返回 + 居中标题 + 运行绿点
class _ChatHeader extends StatelessWidget {
  final String title;
  final bool running;
  final VoidCallback onBack;

  const _ChatHeader({
    required this.title,
    required this.running,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? TcTokens.darkBackground : TcTokens.background,
        border: Border(
          bottom: BorderSide(
            color: isDark ? TcTokens.darkOutline : TcTokens.outline,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(TcTokens.radiusFull),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDark ? TcTokens.darkSurface : TcTokens.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chevron_left, color: TcTokens.primary),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
                ),
              ),
            ),
          ),
          // 右侧占位保持标题居中 + 运行态绿点
          SizedBox(
            width: 36,
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: running ? const Color(0xFF16A34A) : const Color(0xFFA8A29E),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 胶囊 Tab 导航(聊天/白板/笔记)
class _PillTabBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _PillTabBar({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = <(IconData, String)>[
      (Icons.chat_bubble_outline, '聊天'),
      (Icons.dashboard_outlined, '白板'),
      (Icons.note_alt_outlined, '笔记'),
    ];
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? TcTokens.darkBackground : TcTokens.background,
        border: Border(
          bottom: BorderSide(
            color: isDark ? TcTokens.darkOutline : TcTokens.outline,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                child: Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: index == i
                        ? (isDark
                            ? TcTokens.darkSurfaceContainer
                            : TcTokens.primaryContainer)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        tabs[i].$1,
                        size: 18,
                        color: index == i
                            ? TcTokens.primary
                            : (isDark
                                ? TcTokens.darkMutedForeground
                                : TcTokens.mutedForeground),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tabs[i].$2,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              index == i ? FontWeight.w600 : FontWeight.w400,
                          color: index == i
                              ? TcTokens.primary
                              : (isDark
                                  ? TcTokens.darkMutedForeground
                                  : TcTokens.mutedForeground),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
