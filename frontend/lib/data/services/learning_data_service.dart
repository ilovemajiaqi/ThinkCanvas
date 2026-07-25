// LearningDataService 学习数据底层能力(Sprint 0.5)
// 设置页"清除全部学习数据"调用前就绪:事务清空 chat/profile/favorites/knowledge_items
// 不影响 BYOK 配置(密钥在 flutter_secure_storage,不在此库内)
import '../db/app_schema.dart';
import '../db/db_provider.dart';

class LearningDataService {
  final DbProvider _db;

  LearningDataService({DbProvider? dbProvider})
      : _db = dbProvider ?? defaultDbProvider();

  /// 清除全部学习数据(会话+档案+错题本+知识库)
  /// 返回是否成功;失败不破坏 BYOK 配置
  Future<bool> clearAll() async {
    try {
      final d = await _db();
      await d.transaction((txn) async {
        await txn.delete(kChatTable);
        await txn.delete(kProfileTable);
        await txn.delete(kFavoritesTable);
        await txn.delete(kKnowledgeTable);
      });
      return true;
    } catch (e) {
      // 事务失败整体回滚,数据保持原状
      return false;
    }
  }

  /// 仅清除学习数据(保留会话);供后续按需扩展
  Future<bool> clearLearningOnly() async {
    try {
      final d = await _db();
      await d.transaction((txn) async {
        await txn.delete(kProfileTable);
        await txn.delete(kFavoritesTable);
        await txn.delete(kKnowledgeTable);
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}
