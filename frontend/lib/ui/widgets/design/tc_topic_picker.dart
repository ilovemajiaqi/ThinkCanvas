// 可搜索知识点选择器(Sprint 5.2/5.6 采纳与编辑共用)
// 纯输入组件:topics + initialTopic,不直接访问 DB;写回命名空间由调用方(adoptNote/updateTopic)完成
// 返回 TopicPickerResult:null 表示取消;result.topic 为 null 表示"未分类"
import 'package:flutter/material.dart';

import '../../../core/think_canvas_tokens.dart';
import '../../../utils/topic_namespace.dart';

/// 选择结果(topic 为 null 表示未分类)
class TopicPickerResult {
  const TopicPickerResult(this.topic);

  final String? topic;
}

/// 弹出知识点选择对话框
Future<TopicPickerResult?> showTcTopicPicker(
  BuildContext context, {
  required List<String> topics,
  String? initialTopic,
  String? title,
}) {
  return showDialog<TopicPickerResult>(
    context: context,
    builder: (_) => TcTopicPickerDialog(
      topics: topics,
      initialTopic: initialTopic,
      title: title,
    ),
  );
}

class TcTopicPickerDialog extends StatefulWidget {
  final List<String> topics;
  final String? initialTopic;
  final String? title;

  const TcTopicPickerDialog({
    super.key,
    required this.topics,
    this.initialTopic,
    this.title,
  });

  @override
  State<TcTopicPickerDialog> createState() => _TcTopicPickerDialogState();
}

class _TcTopicPickerDialogState extends State<TcTopicPickerDialog> {
  late String? _selected;
  final _queryCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  bool _creating = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.initialTopic;
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _newCtrl.dispose();
    super.dispose();
  }

  List<String> get _filtered {
    final q = _query.trim();
    final list = widget.topics.where((t) => q.isEmpty || t.contains(q)).toList();
    // 当前选中的 topic 即使不匹配搜索也固定展示在顶部,避免"选中项消失"
    final sel = _selected;
    if (sel != null && sel.isNotEmpty && !list.contains(sel)) {
      return [sel, ...list];
    }
    return list;
  }

  void _confirm() {
    if (_creating) {
      final t = normalizeTopic(_newCtrl.text);
      if (t.isNotEmpty) {
        Navigator.pop(context, TopicPickerResult(t));
        return;
      }
    }
    Navigator.pop(context, TopicPickerResult(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _filtered;
    return AlertDialog(
      title: Text(
        widget.title ?? '选择知识点',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isDark ? TcTokens.darkForeground : TcTokens.foreground,
        ),
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      content: SizedBox(
        width: double.maxFinite,
        height: 340,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _queryCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: '搜索已有知识点…',
                prefixIcon: const Icon(Icons.search, size: 18),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                  borderSide: BorderSide(
                    color: isDark ? TcTokens.darkOutline : TcTokens.outline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: [
                  _OptionTile(
                    label: '未分类',
                    icon: Icons.folder_off_outlined,
                    selected: !_creating && _selected == null,
                    onTap: () => setState(() {
                      _creating = false;
                      _selected = null;
                    }),
                  ),
                  for (final t in filtered) ...[
                    _OptionTile(
                      label: t,
                      icon: Icons.tag,
                      selected: !_creating && _selected == t,
                      onTap: () => setState(() {
                        _creating = false;
                        _selected = t;
                      }),
                    ),
                  ],
                  _OptionTile(
                    label: '新建知识点',
                    icon: Icons.add,
                    selected: _creating,
                    onTap: () => setState(() => _creating = true),
                  ),
                  if (_creating) ...[
                    const SizedBox(height: 4),
                    TextField(
                      controller: _newCtrl,
                      autofocus: true,
                      maxLength: kMaxTopicLength,
                      decoration: const InputDecoration(
                        hintText: '输入新知识点名称',
                        isDense: true,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消', style: TextStyle(color: TcTokens.mutedForeground)),
        ),
        FilledButton(onPressed: _confirm, child: const Text('确定')),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(TcTokens.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? (isDark
                  ? TcTokens.darkSurfaceContainer
                  : TcTokens.primaryContainer)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(TcTokens.radiusMd),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? TcTokens.primary : TcTokens.mutedForeground,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? (isDark ? TcTokens.darkForeground : TcTokens.foreground)
                      : (isDark
                          ? TcTokens.darkMutedForeground
                          : TcTokens.mutedForeground),
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, size: 16, color: TcTokens.primary),
          ],
        ),
      ),
    );
  }
}
