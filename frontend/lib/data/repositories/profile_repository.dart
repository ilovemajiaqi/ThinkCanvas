// ProfileRepository 学生档案 Repository(Sprint 0.3/0.4)
// 统一异常处理 + 知识点命名空间 find-or-create
// 掌握度双向升降规则(unknown→reviewing→mastered)由 Sprint 1 完善
import '../db/profile_dao.dart';
import '../models/mastery_level.dart';
import '../models/profile.dart';
import '../../utils/topic_namespace.dart';
import 'repository_guard.dart';

class ProfileRepository {
  final ProfileDao _dao;

  ProfileRepository({ProfileDao? dao}) : _dao = dao ?? ProfileDao();

  /// 查询全部知识点,可按掌握度过滤;失败降级为空列表
  Future<List<Profile>> listTopics({MasteryLevel? mastery}) {
    return guard(() => _dao.list(mastery: mastery), fallback: const []);
  }

  /// 待巩固清单(PRD 6.3.3:reviewing/unknown,最久未复习在前)
  Future<List<Profile>> listConsolidating() {
    return guard(() => _dao.listConsolidating(), fallback: const []);
  }

  Future<Profile?> getTopic(String topic) {
    return guard(() => _dao.get(topic), fallback: null);
  }

  Future<bool> existsTopic(String topic) {
    return guard(() => _dao.exists(topic), fallback: false);
  }

  Future<bool> upsertTopic(Profile profile) {
    return guard(() async {
      await _dao.upsert(profile);
      return true;
    }, fallback: false);
  }

  Future<bool> deleteTopic(String topic) {
    return guard(() async {
      await _dao.delete(topic);
      return true;
    }, fallback: false);
  }

  /// 知识点统一命名空间:规范化后精确匹配复用,未匹配则新建(PRD 6.1.6)
  /// 失败返回 null(降级)
  Future<String?> findOrCreateTopic(String rawTopic) {
    return guard(() async {
      final topic = normalizeTopic(rawTopic);
      if (topic.isEmpty) return null;
      final exists = await _dao.exists(topic);
      if (exists) return topic;
      await _dao.upsert(Profile(topic: topic));
      return topic;
    }, fallback: null);
  }

  /// 手动设置掌握度(不计数会话,独立于错题本)
  /// 已掌握→锁定(免疫隐式降级);待巩固/未掌握→解锁恢复隐式推断(PRD 6.1.3)
  Future<bool> setMastery(String rawTopic, MasteryLevel mastery) {
    return guard(() async {
      final topic = normalizeTopic(rawTopic);
      if (topic.isEmpty) return false;
      await _dao.updateMastery(
        topic,
        newMastery: mastery,
        locked: mastery == MasteryLevel.mastered,
        lastStudiedAt: DateTime.now().toUtc(),
      );
      return true;
    }, fallback: false);
  }

  /// 记录一次学习会话:更新掌握度/会话次数/最近学习时间,并追加历史
  /// locked=true 时拒绝隐式降级(PRD 6.1.5);若 topic 不存在则自动创建
  /// [locked] 为 null 时保持既有锁定状态(后处理等隐式推断不应解锁/改锁,PRD 6.1.3)
  Future<bool> recordStudySession(
    String rawTopic, {
    required MasteryLevel newMastery,
    bool? locked,
    DateTime? studiedAt,
  }) {
    return guard(() async {
      final topic = normalizeTopic(rawTopic);
      if (topic.isEmpty) return false;
      final at = studiedAt ?? DateTime.now().toUtc();
      final current = await _dao.get(topic);
      if (current == null) {
        await _dao.upsert(Profile(
          topic: topic,
          mastery: newMastery,
          sessionCount: 1,
          lastStudiedAt: at,
          masteryHistory: [MasteryRecord(at: at, to: newMastery).toJson()],
          locked: locked ?? false,
        ));
        return true;
      }
      // 手动锁定的 topic 不被隐式降级
      final effectiveMastery =
          current.locked && _lowerThan(newMastery, current.mastery)
              ? current.mastery
              : newMastery;
      await _dao.updateMastery(
        topic,
        newMastery: effectiveMastery,
        locked: locked ?? current.locked,
        sessionIncrement: 1,
        lastStudiedAt: at,
      );
      return true;
    }, fallback: false);
  }
}

bool _lowerThan(MasteryLevel a, MasteryLevel b) {
  return _rank(a) < _rank(b);
}

int _rank(MasteryLevel level) {
  return switch (level) {
    MasteryLevel.unknown => 0,
    MasteryLevel.reviewing => 1,
    MasteryLevel.mastered => 2,
  };
}
