// 学习数据统一异常与降级守卫(Sprint 0.3)
// 所有 Repository 方法经 guard 包裹:失败时返回降级值,不向上抛破主流程
import 'package:flutter/foundation.dart';

class LearningDataException implements Exception {
  final String message;
  final Object? cause;

  const LearningDataException(this.message, [this.cause]);

  @override
  String toString() =>
      'LearningDataException: $message${cause != null ? ' (cause: $cause)' : ''}';
}

/// 将任意异常归一化为 LearningDataException
LearningDataException wrapError(Object error, {String? message}) {
  if (error is LearningDataException) return error;
  return LearningDataException(message ?? '学习数据访问失败', error);
}

/// 守卫:执行动作,失败时记录日志并返回 fallback
Future<T> guard<T>(
  Future<T> Function() action, {
  required T fallback,
  String? message,
}) async {
  try {
    return await action();
  } catch (e, st) {
    final ex = wrapError(e, message: message);
    debugPrint('[LearningData] $ex');
    debugPrint('[LearningData] $st');
    return fallback;
  }
}
