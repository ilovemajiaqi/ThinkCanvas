// 白板容器 - 根据 pages 渲染多个白板页
// 无页面:空态 / 单页面:全屏 / 多页面:PageView 横滑切换
// 底部可折叠笔记区域(显示当前页的笔记)
import 'package:flutter/material.dart';

import '../../../data/models/page.dart' as models;
import '../../../utils/markdown_latex.dart';
import '../common/empty_state.dart';
import 'ggb_page.dart';
import 'mermaid_page.dart';

class BoardContainer extends StatefulWidget {
  final List<models.Page> pages;

  const BoardContainer({super.key, required this.pages});

  @override
  State<BoardContainer> createState() => _BoardContainerState();
}

class _BoardContainerState extends State<BoardContainer>
    with AutomaticKeepAliveClientMixin {
  late PageController _pageController;
  int _currentIndex = 0;
  bool _notesExpanded = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// 提取指定页面的笔记内容
  String _pageNotes(models.Page page) {
    final notes = <String>[];
    for (final step in page.steps) {
      if (step['type'] == 'note-append') {
        final content = step['options']?['content'] as String?;
        if (content != null && content.isNotEmpty) {
          notes.add(content);
        }
      }
    }
    return notes.join('\n\n');
  }

  Widget _buildNotesBar(models.Page page) {
    final notes = _pageNotes(page);
    final hasNotes = notes.isNotEmpty;

    return GestureDetector(
      onTap: hasNotes ? () => setState(() => _notesExpanded = !_notesExpanded) : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.note_alt_outlined,
                size: 16,
                color: hasNotes
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline),
            const SizedBox(width: 6),
            Text(
              hasNotes ? '笔记' : '暂无笔记',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: hasNotes
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.outline,
                  ),
            ),
            const Spacer(),
            if (hasNotes)
              Icon(
                _notesExpanded
                    ? Icons.keyboard_arrow_down
                    : Icons.keyboard_arrow_up,
                size: 18,
                color: Theme.of(context).colorScheme.outline,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesContent(models.Page page) {
    final notes = _pageNotes(page);
    if (notes.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.25,
      ),
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).colorScheme.surface,
      child: SingleChildScrollView(
        child: SelectionArea(
          child: SafeMarkdownBody(data: notes, selectable: false),
        ),
      ),
    );
  }

  Widget _buildPageWithNotes(models.Page page, {bool showTitle = false}) {
    return Column(
      children: [
        if (showTitle)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(
              page.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Expanded(child: _buildPage(page)),
        _buildNotesBar(page),
        if (_notesExpanded) _buildNotesContent(page),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.pages.isEmpty) {
      return EmptyState(
        icon: Icons.dashboard_outlined,
        title: '等待 AI 生成中',
        subtitle: '让 AI 画流程图或数学画板\n例如:画一个登录流程图',
      );
    }

    if (widget.pages.length == 1) {
      return _buildPageWithNotes(widget.pages.first);
    }

    final currentPage = widget.pages[_currentIndex];
    return Column(
      children: [
        // 页面标题
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Text(
            currentPage.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.pages.length,
            onPageChanged: (i) => setState(() {
              _currentIndex = i;
              _notesExpanded = false;
            }),
            itemBuilder: (context, i) => _buildPage(widget.pages[i]),
          ),
        ),
        // 指示器
        if (widget.pages.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _currentIndex ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _currentIndex
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        _buildNotesBar(currentPage),
        if (_notesExpanded) _buildNotesContent(currentPage),
      ],
    );
  }

  Widget _buildPage(models.Page page) {
    return switch (page.type) {
      'mermaid' => MermaidPage(page: page),
      'ggb' => GgbPage(page: page),
      _ => const Center(child: Text('未知页面类型')),
    };
  }
}
