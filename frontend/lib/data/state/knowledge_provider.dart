// 知识库 Provider(Sprint 0.3 数据 → 知识库页)
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/knowledge_item.dart';
import '../repositories/knowledge_repository.dart';

final knowledgeRepositoryProvider =
    Provider<KnowledgeRepository>((ref) => KnowledgeRepository());

final knowledgeNotesProvider =
    FutureProvider<List<KnowledgeItem>>((ref) async {
  return ref.watch(knowledgeRepositoryProvider).listNotes();
});

/// 某会话内已采纳笔记内容集合(笔记页"已存入"态标记,Sprint 5)
final adoptedNoteContentsProvider =
    FutureProvider.family<Set<String>, String>((ref, sessionId) async {
  final notes =
      await ref.watch(knowledgeRepositoryProvider).listNotesBySession(sessionId);
  return {for (final n in notes) n.contentSnapshot.trim()};
});
