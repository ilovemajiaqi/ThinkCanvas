// 学生档案摘要生成(Sprint 2.1)
// 将档案知识点转为注入系统提示的紧凑摘要,按掌握度调整讲解深度
// 纯函数可单测;读取由调用方(ProfileRepository)完成
import '../../utils/relative_time.dart';
import '../models/mastery_level.dart';
import '../models/profile.dart';

class ProfileSummarizer {
  ProfileSummarizer._();

  /// 摘要最多保留的知识点个数(PRD 6.4.3)
  static const int maxEntries = 20;

  /// 摘要总字符预算(约 400-600 token,输入侧足够保守)
  static const int maxSummaryChars = 800;

  /// 根据档案生成摘要;空档案返回空串(走标准系统提示,PRD 6.4.3)
  static String buildSummary(List<Profile> topics) {
    if (topics.isEmpty) return '';

    // 待巩固/未掌握优先(按最近学习升序,最久未复习最前);已掌握按最近降序
    final consolidating = _ranked(
      topics.where((p) => p.mastery != MasteryLevel.mastered).toList(),
      ascending: true,
    );
    final mastered = _ranked(
      topics.where((p) => p.mastery == MasteryLevel.mastered).toList(),
      ascending: false,
    );

    // 条数上限:待巩固优先,已掌握补足到 maxEntries
    var consolidatingEntries = consolidating.map(_fmt).toList();
    var masteredEntries = mastered.map(_fmt).toList();
    var total = consolidatingEntries.length;
    if (total > maxEntries) {
      consolidatingEntries.removeRange(maxEntries, total);
      total = maxEntries;
    }
    if (masteredEntries.length > maxEntries - total) {
      masteredEntries.removeRange(maxEntries - total, masteredEntries.length);
    }

    // 字符预算:超了从尾部删(先已掌握最早,后待巩固最近,保最需复习的)
    var result = _reformat(consolidatingEntries, masteredEntries);
    while (result.length > maxSummaryChars && masteredEntries.isNotEmpty) {
      masteredEntries.removeLast();
      result = _reformat(consolidatingEntries, masteredEntries);
    }
    while (result.length > maxSummaryChars && consolidatingEntries.length > 1) {
      consolidatingEntries.removeLast();
      result = _reformat(consolidatingEntries, masteredEntries);
    }
    if (result.length > maxSummaryChars) {
      result = result.substring(0, maxSummaryChars);
    }
    return result;
  }

  static List<Profile> _ranked(List<Profile> list, {required bool ascending}) {
    list.sort((a, b) {
      final at = a.lastStudiedAt;
      final bt = b.lastStudiedAt;
      if (at == null && bt == null) return 0;
      if (at == null) return 1; // 空时间排最后
      if (bt == null) return -1;
      return ascending ? at.compareTo(bt) : bt.compareTo(at);
    });
    return list;
  }

  static String _reformat(List<String> consolidating, List<String> mastered) {
    final sb = StringBuffer('## 学生档案(AI 感知)\n');
    if (consolidating.isNotEmpty) {
      sb.writeln('- 待巩固/未掌握:${consolidating.join('、')}');
    }
    if (mastered.isNotEmpty) {
      sb.writeln('- 已掌握:${mastered.join('、')}');
    }
    sb.write(
        '- 讲解要求:已掌握知识点直接引用过往结论、一句带过;待巩固展开细讲;未掌握从基础讲起。');
    return sb.toString();
  }

  static String _fmt(Profile p) {
    if (p.lastStudiedAt == null) return p.topic;
    return '${p.topic}(上次 ${formatRelativeTime(p.lastStudiedAt!.toLocal())})';
  }
}
