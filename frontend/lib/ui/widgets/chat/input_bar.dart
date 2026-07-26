// 输入栏组件 - 文本输入 + 拍照 + 相册 + 发送/停止(设计系统样式)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/think_canvas_tokens.dart';
import '../../../data/state/camera_provider.dart';

class InputBar extends ConsumerStatefulWidget {
  final bool isRunning;
  final void Function(String prompt, List<dynamic> resources) onSend;
  final VoidCallback onAbort;
  final String? initialText;

  const InputBar({
    super.key,
    required this.isRunning,
    required this.onSend,
    required this.onAbort,
    this.initialText,
  });

  @override
  ConsumerState<InputBar> createState() => _InputBarState();
}

class _InputBarState extends ConsumerState<InputBar> {
  late final TextEditingController _controller;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText ?? '');
    _hasText = (_controller.text.trim().isNotEmpty);
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    final images = ref.read(selectedImagesProvider);
    if (text.isEmpty && images.isEmpty) return;
    widget.onSend(text, images); // 作为 List<dynamic> 传递
    _controller.clear();
    ref.read(selectedImagesProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final selectedImages = ref.watch(selectedImagesProvider);
    final cameraState = ref.watch(cameraActionProvider);
    final isBusy = cameraState.isLoading;

    return Container(
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 已选图片预览
          if (selectedImages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: selectedImages.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final res = selectedImages[i]; // ProcessedImage
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            res.thumbnailBytes,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 64,
                              height: 64,
                              color: Colors.grey[300],
                            ),
                          ),
                        ),
                        Positioned(
                          right: -4,
                          top: -4,
                          child: IconButton(
                            icon: const Icon(Icons.cancel, size: 18),
                            onPressed: () => ref
                                .read(selectedImagesProvider.notifier)
                                .removeAt(i),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          Row(
            children: [
              // 拍照按钮(拍照→裁剪→压缩)
              _CircleIconButton(
                icon: isBusy ? Icons.hourglass_top : Icons.camera_alt_outlined,
                onTap: isBusy
                    ? null
                    : () => ref
                        .read(cameraActionProvider.notifier)
                        .takePhoto(context),
              ),
              const SizedBox(width: 4),
              // 相册按钮
              _CircleIconButton(
                icon: isBusy ? Icons.hourglass_top : Icons.photo_outlined,
                onTap: isBusy
                    ? null
                    : () => ref
                        .read(cameraActionProvider.notifier)
                        .pickFromGallery(),
              ),
              const SizedBox(width: 4),
              // 文本输入
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLines: 5,
                  minLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  enabled: !widget.isRunning,
                  decoration: InputDecoration(
                    hintText: widget.isRunning ? 'AI 思考中...' : '输入问题...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(TcTokens.radiusFull),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // 发送/停止按钮(品牌橙圆形)
              widget.isRunning
                  ? _SendButton(
                      icon: Icons.stop,
                      color: TcTokens.danger,
                      onTap: widget.onAbort,
                    )
                  : _SendButton(
                      icon: Icons.send,
                      color: TcTokens.primary,
                      enabled: _hasText || selectedImages.isNotEmpty,
                      onTap: _send,
                    ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 圆形浅橙图标按钮(相机/相册)
class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CircleIconButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(TcTokens.radiusFull),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? TcTokens.darkSurfaceContainer : TcTokens.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: TcTokens.primary),
      ),
    );
  }
}

/// 品牌橙圆形发送/停止按钮
class _SendButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _SendButton({
    required this.icon,
    required this.color,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(TcTokens.radiusFull),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 22, color: Colors.white),
      ),
    );
  }
}
