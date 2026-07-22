// 输入栏组件 - 文本输入 + 拍照 + 相册 + 发送/停止
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/state/camera_provider.dart';

class InputBar extends ConsumerStatefulWidget {
  final bool isRunning;
  final void Function(String prompt, List<dynamic> resources) onSend;
  final VoidCallback onAbort;

  const InputBar({
    super.key,
    required this.isRunning,
    required this.onSend,
    required this.onAbort,
  });

  @override
  ConsumerState<InputBar> createState() => _InputBarState();
}

class _InputBarState extends ConsumerState<InputBar> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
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
    if (text.isEmpty) return;
    final images = ref.read(selectedImagesProvider); // List<ProcessedImage>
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
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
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
                            errorBuilder: (_, __, ___) => Container(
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
              // 拍照按钮
              IconButton(
                onPressed: isBusy
                    ? null
                    : () => ref
                        .read(cameraActionProvider.notifier)
                        .takePhoto(),
                icon: isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.camera_alt_outlined),
                tooltip: '拍照',
              ),
              // 相册按钮
              IconButton(
                onPressed: isBusy
                    ? null
                    : () => ref
                        .read(cameraActionProvider.notifier)
                        .pickFromGallery(),
                icon: const Icon(Icons.photo_outlined),
                tooltip: '相册',
              ),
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
                      borderRadius: BorderRadius.circular(24),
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
              const SizedBox(width: 4),
              // 发送/停止按钮
              widget.isRunning
                  ? IconButton.filled(
                      onPressed: widget.onAbort,
                      icon: const Icon(Icons.stop),
                      style: IconButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.error,
                      ),
                    )
                  : IconButton.filled(
                      onPressed: _hasText ? _send : null,
                      icon: const Icon(Icons.send),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
