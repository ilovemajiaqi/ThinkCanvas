// 错题本 Provider(Sprint 0.3 数据 → 错题本页)
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/favorite_item.dart';
import '../repositories/favorite_repository.dart';

final favoriteRepositoryProvider =
    Provider<FavoriteRepository>((ref) => FavoriteRepository());

final favoritesProvider =
    FutureProvider<List<FavoriteItem>>((ref) async {
  return ref.watch(favoriteRepositoryProvider).listFavorites();
});

/// 收藏总数(展示"共 N 条")
final favoritesCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(favoriteRepositoryProvider).countFavorites();
});

/// 某会话内已收藏消息 id 集合(聊天流星标常驻态)
final favoriteCollectedIdsProvider =
    FutureProvider.family<Set<String>, String>((ref, chatId) async {
  final ids = await ref.watch(favoriteRepositoryProvider).collectedMessageIds(chatId);
  return ids.toSet();
});
