// 学生档案 Provider(Sprint 1.6,衔接 Sprint 0 ProfileRepository)
// mastery 为 null 表示全部
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mastery_level.dart';
import '../models/profile.dart';
import '../repositories/profile_repository.dart';

final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) => ProfileRepository());

/// 知识点列表,按掌握度过滤(传入 null 查全部)
final profileTopicsProvider = FutureProvider.family<List<Profile>, MasteryLevel?>(
  (ref, mastery) {
    return ref.watch(profileRepositoryProvider).listTopics(mastery: mastery);
  },
);

/// 待巩固清单(reviewing/unknown,最久未复习在前)
final profileConsolidatingProvider = FutureProvider<List<Profile>>((ref) {
  return ref.watch(profileRepositoryProvider).listConsolidating();
});
