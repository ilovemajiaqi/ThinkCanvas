// FavoriteRepository 错题本 Repository(Sprint 0.3)
// 收藏时复制内容快照;topic 走统一命名空间(PRD 6.2.5/6.2.6)
import 'package:uuid/uuid.dart';

import '../db/favorite_dao.dart';
import '../models/favorite_item.dart';
import 'profile_repository.dart';
import 'repository_guard.dart';

const _uuid = Uuid();

/// 未关联知识点的收藏归入"未分类"
const String kUnclassified = '未分类';

class FavoriteRepository {
  final FavoriteDao _dao;
  final ProfileRepository _profile;

  FavoriteRepository({FavoriteDao? dao, ProfileRepository? profile})
      : _dao = dao ?? FavoriteDao(),
        _profile = profile ?? ProfileRepository();

  /// 收藏一条消息(快照独立存储);失败返回 null(降级)
  Future<FavoriteItem?> addFavorite({
    required String sessionId,
    required String messageId,
    required String messageType,
    required String contentSnapshot,
    String? topic,
    DateTime? collectedAt,
  }) {
    return guard(() async {
      final resolvedTopic = topic != null
          ? await _profile.findOrCreateTopic(topic)
          : null;
      final item = FavoriteItem(
        id: _uuid.v4(),
        sessionId: sessionId,
        messageId: messageId,
        messageType: messageType,
        contentSnapshot: contentSnapshot,
        topic: resolvedTopic,
        collectedAt: collectedAt ?? DateTime.now().toUtc(),
      );
      await _dao.insert(item);
      return item;
    }, fallback: null);
  }

  Future<List<FavoriteItem>> listFavorites({String? status}) {
    return guard(() => _dao.list(status: status), fallback: const []);
  }

  Future<int> countFavorites({String? status}) {
    return guard(() => _dao.count(status: status), fallback: 0);
  }

  Future<bool> isCollected(String sessionId, String messageId) {
    return guard(() => _dao.isCollected(sessionId, messageId), fallback: false);
  }

  /// 按会话+消息查找收藏记录
  Future<FavoriteItem?> getByMessage(String sessionId, String messageId) {
    return guard(
      () => _dao.getByMessage(sessionId, messageId),
      fallback: null,
    );
  }

  /// 按会话+消息移除收藏(取消星标)
  Future<bool> removeByMessage(String sessionId, String messageId) {
    return guard(() async {
      final item = await _dao.getByMessage(sessionId, messageId);
      if (item == null) return false;
      await _dao.delete(item.id);
      return true;
    }, fallback: false);
  }

  /// 某会话内已收藏消息 id 集合(星标常驻态)
  Future<List<String>> collectedMessageIds(String sessionId) {
    return guard(
      () => _dao.listMessageIdsBySession(sessionId),
      fallback: const [],
    );
  }

  Future<bool> removeFavorite(String id) {
    return guard(() async {
      await _dao.delete(id);
      return true;
    }, fallback: false);
  }

  /// 标记已掌握(移出错题本前由调用方读取;状态置 mastered)
  Future<bool> markMastered(String id) {
    return guard(() async {
      await _dao.updateStatus(id, 'mastered');
      return true;
    }, fallback: false);
  }

  /// 重新关联知识点(统一命名空间)
  Future<bool> updateTopic(String id, String? topic) {
    return guard(() async {
      final resolvedTopic =
          topic != null ? await _profile.findOrCreateTopic(topic) : null;
      await _dao.updateTopic(id, resolvedTopic);
      return true;
    }, fallback: false);
  }
}
