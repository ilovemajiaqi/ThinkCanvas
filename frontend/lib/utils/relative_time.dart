// 相对时间文案(今天 HH:mm / 昨天 HH:mm / N 天前 / YYYY-MM-DD)
DateTime? _parseUtc(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  return DateTime.tryParse(iso)?.toLocal();
}

/// 会话/收藏等时间展示
String formatRelativeTime(DateTime? dt) {
  if (dt == null) return '';
  final local = dt.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final diffDays = today.difference(day).inDays;
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');

  if (diffDays == 0) return '今天 $hh:$mm';
  if (diffDays == 1) return '昨天 $hh:$mm';
  if (diffDays < 7) return '$diffDays 天前';
  final mo = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$mo-$d';
}

/// 解析 DB 中的 ISO8601 字符串(容忍 UTC)
DateTime? parseIso(String? iso) => _parseUtc(iso);
