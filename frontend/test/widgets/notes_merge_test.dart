// 笔记合并去重测试(修复:双源收集重复笔记)
import 'package:flutter_test/flutter_test.dart';

import 'package:thinkcanvas/ui/widgets/notes/notes_view.dart';

void main() {
  group('mergeNotes 去重', () {
    test('双源同一笔记 → 只保留一条', () {
      final merged = mergeNotes(['二次函数要点'], ['二次函数要点']);
      expect(merged, hasLength(1));
    });

    test('尾部空白不同 → 仍按 trim 去重', () {
      final merged = mergeNotes(['二次函数要点'], ['二次函数要点\n']);
      expect(merged, hasLength(1));
    });

    test('不同内容全部保留', () {
      final merged = mergeNotes(['笔记A'], ['笔记B']);
      expect(merged, ['笔记A', '笔记B']);
    });

    test('空串忽略', () {
      expect(mergeNotes([''], ['  ']), isEmpty);
    });

    test('源1 优先于源2', () {
      final merged = mergeNotes(['A'], ['A', 'B']);
      expect(merged, ['A', 'B']);
    });
  });
}
