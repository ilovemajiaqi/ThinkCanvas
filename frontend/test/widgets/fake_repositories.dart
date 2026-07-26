// 内存版 Repository(无 FFI/DB)供 widget 测试
// sqflite_common_ffi 依赖真实 isolate,在 testWidgets 的 FakeAsync 区内不会完成,
// 因此 DB 相关 widget 测试统一改用本假实现,保持确定性且不卡住测试。
import 'package:thinkcanvas/data/models/knowledge_item.dart';
import 'package:thinkcanvas/data/models/mastery_level.dart';
import 'package:thinkcanvas/data/models/profile.dart';
import 'package:thinkcanvas/data/repositories/knowledge_repository.dart';
import 'package:thinkcanvas/data/repositories/profile_repository.dart';
import 'package:thinkcanvas/utils/topic_namespace.dart';

/// 内存版档案 Repository
class FakeProfileRepository extends ProfileRepository {
  final List<Profile> topics;

  FakeProfileRepository({List<String> seed = const []})
      : topics = [for (final t in seed) Profile(topic: t)];

  @override
  Future<List<Profile>> listTopics({MasteryLevel? mastery}) async {
    if (mastery == null) return List.unmodifiable(topics);
    return topics.where((p) => p.mastery == mastery).toList();
  }

  @override
  Future<String?> findOrCreateTopic(String rawTopic) async {
    final t = normalizeTopic(rawTopic);
    if (t.isEmpty) return null;
    if (!topics.any((p) => p.topic == t)) {
      topics.add(Profile(topic: t));
    }
    return t;
  }
}

/// 内存版知识库 Repository(与 FakeProfileRepository 共享命名空间)
class FakeKnowledgeRepository extends KnowledgeRepository {
  final FakeProfileRepository profile;
  final List<KnowledgeItem> notes = [];
  int _seq = 0;

  FakeKnowledgeRepository(this.profile);

  @override
  Future<KnowledgeItem?> adoptNote({
    required String contentSnapshot,
    required String sessionId,
    String? topic,
    DateTime? adoptedAt,
  }) async {
    String? resolved;
    if (topic != null && topic.trim().isNotEmpty) {
      resolved = await profile.findOrCreateTopic(topic);
    }
    final item = KnowledgeItem(
      id: 'k${++_seq}',
      contentSnapshot: contentSnapshot,
      sessionId: sessionId,
      topic: resolved,
      adoptedAt: adoptedAt ?? DateTime.now().toUtc(),
    );
    notes.add(item);
    return item;
  }

  @override
  Future<List<KnowledgeItem>> listNotes({String? topic}) async {
    if (topic == null) return List.unmodifiable(notes);
    return notes.where((n) => n.topic == topic).toList();
  }

  @override
  Future<List<KnowledgeItem>> listNotesBySession(String sessionId) async {
    return notes.where((n) => n.sessionId == sessionId).toList();
  }

  @override
  Future<int> countNotes() async => notes.length;

  @override
  Future<bool> isAdopted(String sessionId, String contentSnapshot) async {
    return notes.any(
      (n) => n.sessionId == sessionId && n.contentSnapshot == contentSnapshot,
    );
  }

  @override
  Future<bool> removeNote(String id) async {
    final before = notes.length;
    notes.removeWhere((n) => n.id == id);
    return notes.length < before;
  }

  @override
  Future<bool> updateTopic(String id, String? topic) async {
    final i = notes.indexWhere((n) => n.id == id);
    if (i == -1) return false;
    String? resolved;
    if (topic != null && topic.trim().isNotEmpty) {
      resolved = await profile.findOrCreateTopic(topic);
    }
    notes[i] = notes[i].copyWith(topic: resolved);
    return true;
  }
}
