// KnowledgeRepository 知识库 Repository(Sprint 0.3)
// 采纳时复制笔记快照;topic 走统一命名空间(PRD 6.10.5)
import 'package:uuid/uuid.dart';

import '../db/knowledge_dao.dart';
import '../models/knowledge_item.dart';
import 'profile_repository.dart';
import 'repository_guard.dart';

const _uuid = Uuid();

class KnowledgeRepository {
  final KnowledgeDao _dao;
  final ProfileRepository _profile;

  KnowledgeRepository({KnowledgeDao? dao, ProfileRepository? profile})
      : _dao = dao ?? KnowledgeDao(),
        _profile = profile ?? ProfileRepository();

  /// 采纳一条笔记进知识库(快照独立存储);失败返回 null(降级)
  Future<KnowledgeItem?> adoptNote({
    required String contentSnapshot,
    required String sessionId,
    String? topic,
    DateTime? adoptedAt,
  }) {
    return guard(() async {
      final resolvedTopic = topic != null
          ? await _profile.findOrCreateTopic(topic)
          : null;
      final item = KnowledgeItem(
        id: _uuid.v4(),
        contentSnapshot: contentSnapshot,
        sessionId: sessionId,
        topic: resolvedTopic,
        adoptedAt: adoptedAt ?? DateTime.now().toUtc(),
      );
      await _dao.insert(item);
      return item;
    }, fallback: null);
  }

  Future<List<KnowledgeItem>> listNotes({String? topic}) {
    return guard(() => _dao.list(topic: topic), fallback: const []);
  }

  /// 某会话下的知识库记录(笔记页"已存入"态标记)
  Future<List<KnowledgeItem>> listNotesBySession(String sessionId) {
    return guard(() => _dao.listBySession(sessionId), fallback: const []);
  }

  /// 是否已采纳过同会话同内容的笔记(重复采纳去重)
  Future<bool> isAdopted(String sessionId, String contentSnapshot) {
    return guard(
      () => _dao.existsBySnapshot(sessionId, contentSnapshot),
      fallback: false,
    );
  }

  Future<int> countNotes() {
    return guard(() => _dao.count(), fallback: 0);
  }

  Future<bool> removeNote(String id) {
    return guard(() async {
      await _dao.delete(id);
      return true;
    }, fallback: false);
  }

  /// 重新关联知识点或移入未分类
  Future<bool> updateTopic(String id, String? topic) {
    return guard(() async {
      final resolvedTopic =
          topic != null ? await _profile.findOrCreateTopic(topic) : null;
      await _dao.updateTopic(id, resolvedTopic);
      return true;
    }, fallback: false);
  }
}
