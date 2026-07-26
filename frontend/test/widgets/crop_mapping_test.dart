// 裁剪坐标映射纯函数测试(纯 Flutter 裁剪页)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/ui/screens/crop_image_page.dart';

void main() {
  test('恒等变换:viewport 坐标直接映射到图像像素', () {
    final r = CropImagePage.mapCropRectToImage(
      transform: Matrix4.identity(),
      viewportSize: const Size(2000, 2000),
      childSize: const Size(1000, 1000),
      imageSize: const Size(1000, 1000),
      cropRect: const Rect.fromLTWH(250, 250, 500, 500),
    );
    expect(r.x, 250);
    expect(r.y, 250);
    expect(r.width, 500);
    expect(r.height, 500);
  });

  test('2x 缩放:裁剪框对应更小的图像区域', () {
    final r = CropImagePage.mapCropRectToImage(
      transform: Matrix4.diagonal3Values(2, 2, 1),
      viewportSize: const Size(2000, 2000),
      childSize: const Size(1000, 1000),
      imageSize: const Size(1000, 1000),
      cropRect: const Rect.fromLTWH(200, 200, 400, 400),
    );
    expect(r.x, 100);
    expect(r.y, 100);
    expect(r.width, 200);
    expect(r.height, 200);
  });

  test('平移:child 居中后裁剪框映射', () {
    final r = CropImagePage.mapCropRectToImage(
      transform: Matrix4.translationValues(500, 500, 0),
      viewportSize: const Size(2000, 2000),
      childSize: const Size(1000, 1000),
      imageSize: const Size(1000, 1000),
      cropRect: const Rect.fromLTWH(500, 500, 400, 400),
    );
    expect(r.x, 0);
    expect(r.y, 0);
    expect(r.width, 400);
    expect(r.height, 400);
  });

  test('越界钳制到图像边界', () {
    final r = CropImagePage.mapCropRectToImage(
      transform: Matrix4.identity(),
      viewportSize: const Size(1000, 1000),
      childSize: const Size(500, 500),
      imageSize: const Size(500, 500),
      cropRect: const Rect.fromLTWH(-100, -100, 800, 800),
    );
    expect(r.x, 0);
    expect(r.y, 0);
    expect(r.width, 500);
    expect(r.height, 500);
  });

  test('组合:平移+缩放 同时生效', () {
    final t = Matrix4.identity()..translateByDouble(100, 50, 0, 1)..scaleByDouble(2, 2, 1, 1);
    final r = CropImagePage.mapCropRectToImage(
      transform: t,
      viewportSize: const Size(2000, 2000),
      childSize: const Size(1000, 1000),
      imageSize: const Size(2000, 2000),
      cropRect: const Rect.fromLTWH(300, 250, 400, 400),
    );
    // child 坐标 = (viewport - translate) / scale
    // x: (300-100)/2 = 100, y: (250-50)/2 = 100
    // 图像 2000x2000, child 1000x1000 → scale 2
    expect(r.x, 200);
    expect(r.y, 200);
    expect(r.width, 400);
    expect(r.height, 400);
  });

  group('裁剪框拖拽/缩放(applyGrab)', () {
    const base = Rect.fromLTWH(100, 100, 300, 200);

    test('move:整体平移', () {
      final r = CropImagePage.applyGrab(base, const Offset(10, -5), _grabOf('move'));
      expect(r, const Rect.fromLTWH(110, 95, 300, 200));
    });

    test('bottomRight:右下角缩放', () {
      final r = CropImagePage.applyGrab(base, const Offset(20, 30), _grabOf('bottomRight'));
      expect(r, const Rect.fromLTWH(100, 100, 320, 230));
    });

    test('topLeft:左上角缩放', () {
      final r = CropImagePage.applyGrab(base, const Offset(10, 20), _grabOf('topLeft'));
      expect(r, const Rect.fromLTWH(110, 120, 290, 180));
    });

    test('right:右边缩放', () {
      final r = CropImagePage.applyGrab(base, const Offset(15, 0), _grabOf('right'));
      expect(r, const Rect.fromLTWH(100, 100, 315, 200));
    });
  });

  group('裁剪框钳制(clampCropRect)', () {
    test('移出边界被拉回', () {
      final r = CropImagePage.clampCropRect(
        const Rect.fromLTWH(-50, -30, 200, 150),
        const Size(400, 600),
      );
      expect(r.left, 0);
      expect(r.top, 0);
    });

    test('右/下越界被拉回', () {
      final r = CropImagePage.clampCropRect(
        const Rect.fromLTWH(350, 500, 200, 200),
        const Size(400, 600),
      );
      expect(r.right, 400);
      expect(r.bottom, 600);
    });

    test('保证最小尺寸', () {
      final r = CropImagePage.clampCropRect(
        const Rect.fromLTWH(0, 0, 10, 10),
        const Size(400, 600),
      );
      expect(r.width, 60);
      expect(r.height, 60);
    });
  });

  group('比例吸附(fitAspect)', () {
    test('正方形吸附:保持中心,宽高相等', () {
      final r = CropImagePage.fitAspect(
        const Rect.fromLTWH(100, 100, 200, 200),
        const Size(400, 600),
        1.0,
      );
      expect(r.width, r.height);
      expect(r.center, const Offset(200, 200));
    });

    test('3:4 竖版吸附:宽高比正确', () {
      final r = CropImagePage.fitAspect(
        const Rect.fromLTWH(100, 100, 200, 200),
        const Size(400, 600),
        3 / 4,
      );
      expect(r.width / r.height, closeTo(3 / 4, 1e-6));
      expect(r.center, const Offset(200, 200));
    });

    test('超出裁剪区时收缩到区内', () {
      final r = CropImagePage.fitAspect(
        const Rect.fromLTWH(0, 0, 500, 500),
        const Size(400, 400),
        1.0,
      );
      expect(r.width, 400);
      expect(r.height, 400);
    });
  });
}

CropGrab _grabOf(String name) => CropGrab.values.byName(name);
