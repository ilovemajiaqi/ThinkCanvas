// 纯 Flutter 图片裁剪页(替换 image_cropper,避免 Android 原生闪退)
// 交互:图片居中可拖动/双指缩放;裁剪框可整体拖动、可拖 8 个角/边手柄自由缩放
// 比例预设(自由/3:4/1:1/4:3)一键吸附;确定后按变换矩阵映射像素坐标裁剪
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// 打开裁剪页,返回裁剪后的临时文件;取消返回 null
Future<File?> showCropImagePage(BuildContext context, File imageFile) {
  return Navigator.of(context).push<File>(
    MaterialPageRoute(builder: (_) => CropImagePage(imageFile: imageFile)),
  );
}

/// 裁剪框拖拽/缩放时被抓取的位置
enum CropGrab { move, top, bottom, left, right, topLeft, topRight, bottomLeft, bottomRight }

class CropImagePage extends StatefulWidget {
  final File imageFile;

  const CropImagePage({super.key, required this.imageFile});

  /// 把 viewport 内裁剪框映射为原始图像像素矩形(纯函数,可单测)
  static ({int x, int y, int width, int height}) mapCropRectToImage({
    required Matrix4 transform,
    required Size viewportSize,
    required Size childSize,
    required Size imageSize,
    required Rect cropRect,
  }) {
    final inv = transform.clone()..invert();
    final tl = MatrixUtils.transformPoint(inv, cropRect.topLeft);
    final br = MatrixUtils.transformPoint(inv, cropRect.bottomRight);
    final scaleX = imageSize.width / childSize.width;
    final scaleY = imageSize.height / childSize.height;
    var x = tl.dx * scaleX;
    var y = tl.dy * scaleY;
    var w = (br.dx - tl.dx) * scaleX;
    var h = (br.dy - tl.dy) * scaleY;
    x = x.clamp(0, imageSize.width).toDouble();
    y = y.clamp(0, imageSize.height).toDouble();
    w = w.clamp(1, imageSize.width - x).toDouble();
    h = h.clamp(1, imageSize.height - y).toDouble();
    return (
      x: x.round(),
      y: y.round(),
      width: w.round(),
      height: h.round(),
    );
  }

  /// 按拖拽模式应用增量(纯函数,可单测)
  static Rect applyGrab(Rect r, Offset delta, CropGrab grab) {
    switch (grab) {
      case CropGrab.move:
        return r.shift(delta);
      case CropGrab.topLeft:
        return Rect.fromLTRB(r.left + delta.dx, r.top + delta.dy, r.right, r.bottom);
      case CropGrab.topRight:
        return Rect.fromLTRB(r.left, r.top + delta.dy, r.right + delta.dx, r.bottom);
      case CropGrab.bottomLeft:
        return Rect.fromLTRB(r.left + delta.dx, r.top, r.right, r.bottom + delta.dy);
      case CropGrab.bottomRight:
        return Rect.fromLTRB(r.left, r.top, r.right + delta.dx, r.bottom + delta.dy);
      case CropGrab.top:
        return Rect.fromLTRB(r.left, r.top + delta.dy, r.right, r.bottom);
      case CropGrab.bottom:
        return Rect.fromLTRB(r.left, r.top, r.right, r.bottom + delta.dy);
      case CropGrab.left:
        return Rect.fromLTRB(r.left + delta.dx, r.top, r.right, r.bottom);
      case CropGrab.right:
        return Rect.fromLTRB(r.left, r.top, r.right + delta.dx, r.bottom);
    }
  }

  /// 把裁剪框钳制在裁剪区内并保证最小尺寸(纯函数,可单测)
  static Rect clampCropRect(Rect r, Size area, {double minSide = 60}) {
    if (r.width < minSide) {
      r = Rect.fromLTRB(r.left, r.top, r.left + minSide, r.bottom);
    }
    if (r.height < minSide) {
      r = Rect.fromLTRB(r.left, r.top, r.right, r.top + minSide);
    }
    var left = r.left.clamp(0.0, area.width - r.width).toDouble();
    var top = r.top.clamp(0.0, area.height - r.height).toDouble();
    return Rect.fromLTWH(left, top, r.width, r.height);
  }

  /// 按比例吸附裁剪框(保持中心,适配裁剪区,纯函数可单测)
  static Rect fitAspect(Rect current, Size area, double aspect) {
    final center = current.center;
    var w = current.width;
    var h = current.height;
    if (w / h > aspect) {
      w = h * aspect;
    } else {
      h = w / aspect;
    }
    if (w > area.width) {
      w = area.width;
      h = w / aspect;
    }
    if (h > area.height) {
      h = area.height;
      w = h * aspect;
    }
    return Rect.fromCenter(center: center, width: w, height: h);
  }

  @override
  State<CropImagePage> createState() => _CropImagePageState();
}

class _CropImagePageState extends State<CropImagePage> {
  final TransformationController _transform = TransformationController();
  img.Image? _decoded;
  double? _aspect; // null = 自由
  Rect? _cropRect;
  bool _inited = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final bytes = await widget.imageFile.readAsBytes();
      var decoded = img.decodeImage(bytes);
      if (decoded == null) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      decoded = img.bakeOrientation(decoded);
      setState(() => _decoded = decoded);
    } catch (_) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  /// 图片在裁剪区内的基础显示尺寸(适配 viewport 并保持比例)
  (double, double) _baseSize(img.Image image, Size viewport) {
    final imgAspect = image.width / image.height;
    var baseH = viewport.height * 0.9;
    var baseW = baseH * imgAspect;
    if (baseW > viewport.width * 0.92) {
      baseW = viewport.width * 0.92;
      baseH = baseW / imgAspect;
    }
    return (baseW, baseH);
  }

  Future<void> _confirm() async {
    final decoded = _decoded;
    final rect = _cropRect;
    if (decoded == null || rect == null) return;
    // 图片 transform 需要视口与 child 尺寸,从当前 build 时已存储的尺寸取
    final area = _areaSize;
    if (area == null) return;
    final (baseW, baseH) = _baseSize(decoded, area);
    final mapped = CropImagePage.mapCropRectToImage(
      transform: _transform.value,
      viewportSize: area,
      childSize: Size(baseW, baseH),
      imageSize: Size(decoded.width.toDouble(), decoded.height.toDouble()),
      cropRect: rect,
    );
    final cropped = img.copyCrop(
      decoded,
      x: mapped.x,
      y: mapped.y,
      width: mapped.width,
      height: mapped.height,
    );
    final jpg = img.encodeJpg(cropped, quality: 95);
    final dir = await getTemporaryDirectory();
    final out = File('${dir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await out.writeAsBytes(jpg, flush: true);
    if (mounted) Navigator.of(context).pop(out);
  }

  Size? _areaSize;

  @override
  Widget build(BuildContext context) {
    final decoded = _decoded;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: decoded == null
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : LayoutBuilder(
                builder: (context, constraints) {
                  final area = constraints.biggest;
                  _areaSize = area;
                  final (baseW, baseH) = _baseSize(decoded, area);
                  // 首次布局:图片固定居中(背景不可移动)+ 初始化裁剪框(居中,约占高度 70%)
                  if (!_inited) {
                    _inited = true;
                    _transform.value = Matrix4.translationValues(
                      (area.width - baseW) / 2,
                      (area.height - baseH) / 2,
                      0,
                    );
                    final h = area.height * 0.7;
                    final w = area.width * 0.7;
                    _cropRect = Rect.fromCenter(
                      center: Offset(area.width / 2, area.height / 2),
                      width: w,
                      height: h,
                    );
                  }
                  final rect = _cropRect ?? Rect.zero;
                  return Column(
                    children: [
                      _topBar(context),
                      Expanded(
                        child: Stack(
                          children: [
                            // 固定居中的图片(背景不可移动,只裁剪框可拖动/缩放)
                            Positioned(
                              left: (area.width - baseW) / 2,
                              top: (area.height - baseH) / 2,
                              width: baseW,
                              height: baseH,
                              child: Image.file(
                                widget.imageFile,
                                fit: BoxFit.fill,
                              ),
                            ),
                            // 框外压暗(不拦截手势)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _DimPainter(rect, area),
                                ),
                              ),
                            ),
                            // 可拖动/缩放的裁剪框
                            Positioned.fromRect(
                              rect: rect,
                              child: _CropFrameWidget(
                                size: rect.size,
                                onChanged: (delta, grab) {
                                  setState(() {
                                    _cropRect = CropImagePage.clampCropRect(
                                      CropImagePage.applyGrab(rect, delta, grab),
                                      area,
                                    );
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      _bottomBar(
                        context,
                        aspect: _aspect,
                        onAspect: (a) => setState(() {
                          _aspect = a;
                          if (a != null) {
                            _cropRect = CropImagePage.fitAspect(
                              _cropRect ?? Rect.zero,
                              area,
                              a,
                            );
                          }
                        }),
                        onConfirm: _confirm,
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消', style: TextStyle(color: Colors.white)),
          ),
          const Spacer(),
          const Text('拖动框移动,拖角/边缩放大小',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _bottomBar(
    BuildContext context, {
    required double? aspect,
    required ValueChanged<double?> onAspect,
    required VoidCallback onConfirm,
  }) {
    final presets = <(double?, String)>[
      (null, '自由'),
      (3 / 4, '3:4'),
      (1.0, '1:1'),
      (4 / 3, '4:3'),
    ];
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final p in presets) ...[
            _aspectBtn(
              label: p.$2,
              selected: aspect == p.$1,
              onTap: () => onAspect(p.$1),
            ),
            const SizedBox(width: 8),
          ],
          const Spacer(),
          FilledButton(
            onPressed: onConfirm,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF97316),
              foregroundColor: Colors.white,
            ),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  Widget _aspectBtn({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF97316) : Colors.white24,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/// 可拖动/缩放的裁剪框:整体拖动移动,8 个角/边手柄缩放
class _CropFrameWidget extends StatefulWidget {
  final Size size;
  final void Function(Offset delta, CropGrab grab) onChanged;

  const _CropFrameWidget({required this.size, required this.onChanged});

  @override
  State<_CropFrameWidget> createState() => _CropFrameWidgetState();
}

class _CropFrameWidgetState extends State<_CropFrameWidget> {
  CropGrab _grab = CropGrab.move;

  CropGrab _grabAt(Offset pos, Size size) {
    const hit = 28.0;
    final left = pos.dx < hit;
    final right = pos.dx > size.width - hit;
    final top = pos.dy < hit;
    final bottom = pos.dy > size.height - hit;
    if (top && left) return CropGrab.topLeft;
    if (top && right) return CropGrab.topRight;
    if (bottom && left) return CropGrab.bottomLeft;
    if (bottom && right) return CropGrab.bottomRight;
    if (top) return CropGrab.top;
    if (bottom) return CropGrab.bottom;
    if (left) return CropGrab.left;
    if (right) return CropGrab.right;
    return CropGrab.move;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (d) => _grab = _grabAt(d.localPosition, widget.size),
      onPanUpdate: (d) => widget.onChanged(d.delta, _grab),
      onPanEnd: (_) => _grab = CropGrab.move,
      child: CustomPaint(painter: _FramePainter()),
    );
  }
}

/// 框线 + 九宫格 + 角/边手柄
class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final border = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final frame = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(frame, border);

    // 九宫格线
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 0.8;
    for (var i = 1; i < 3; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), grid);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), grid);
    }

    // 8 个手柄
    final handleFill = Paint()..color = Colors.white;
    final handleStroke = Paint()
      ..color = const Color(0xFFF97316)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    const hs = 8.0;
    void corner(Offset c) {
      canvas.drawRect(Rect.fromCenter(center: c, width: hs, height: hs), handleFill);
      canvas.drawRect(Rect.fromCenter(center: c, width: hs, height: hs), handleStroke);
    }

    corner(Offset(0, 0));
    corner(Offset(size.width, 0));
    corner(Offset(0, size.height));
    corner(Offset(size.width, size.height));

    void edge(Offset c, double w, double h) {
      canvas.drawRect(Rect.fromCenter(center: c, width: w, height: h), handleFill);
      canvas.drawRect(Rect.fromCenter(center: c, width: w, height: h), handleStroke);
    }

    edge(Offset(size.width / 2, 0), hs, 3);
    edge(Offset(size.width / 2, size.height), hs, 3);
    edge(Offset(0, size.height / 2), 3, hs);
    edge(Offset(size.width, size.height / 2), 3, hs);
  }

  @override
  bool shouldRepaint(covariant _FramePainter oldDelegate) => true;
}

/// 框外压暗
class _DimPainter extends CustomPainter {
  final Rect frame;
  final Size area;

  _DimPainter(this.frame, this.area);

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()..color = Colors.black.withValues(alpha: 0.55);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & area),
        Path()..addRect(frame),
      ),
      dim,
    );
  }

  @override
  bool shouldRepaint(covariant _DimPainter oldDelegate) {
    return oldDelegate.frame != frame || oldDelegate.area != area;
  }
}

