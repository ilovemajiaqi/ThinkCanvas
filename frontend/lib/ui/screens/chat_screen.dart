// 对话主页(D14: 三 Tab + PageView 横滑 + IndexedStack 保活)
// 进入时校验 BYOK 配置(纯本地,无需后端)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/camera_service.dart';
import '../../data/state/chat_detail_provider.dart';
import '../../data/state/settings_provider.dart';
import '../widgets/board/board_container.dart';
import '../widgets/chat/chat_view.dart';
import '../widgets/chat/input_bar.dart';
import '../widgets/notes/notes_view.dart';
import 'settings_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({super.key, required this.chatId});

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

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(chatDetailProvider(widget.chatId));

    return Scaffold(
      appBar: AppBar(
        title: detailAsync.when(
          loading: () => const Text('加载中...'),
          error: (_, __) => const Text('加载失败'),
          data: (state) => Text(_titleFromState(state)),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.chat_outlined), text: '聊天'),
            Tab(icon: Icon(Icons.dashboard_outlined), text: '白板'),
            Tab(icon: Icon(Icons.note_alt_outlined), text: '笔记'),
          ],
        ),
        actions: [
          // Agent 运行状态指示(isRunning 绿点 / 空闲灰点)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: detailAsync.valueOrNull?.isRunning == true
                      ? Colors.green
                      : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
      body: detailAsync.when(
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
                  ),
                ],
              ),
              // Tab 1: 白板
              BoardContainer(pages: state.pages),
              // Tab 2: 笔记
              NotesView(messages: state.messages, pages: state.pages),
            ],
            onPageChanged: (i) {
              if (_tabController.index != i) {
                _tabController.animateTo(i);
              }
            },
          );
        },
      ),
    );
  }

  String _titleFromState(ChatDetailState state) {
    // 标题简化:显示消息数或状态
    if (state.isRunning) return '思考中...';
    return '对话';
  }

}
