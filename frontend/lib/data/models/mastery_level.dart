// MasteryLevel 枚举(PRD 6.1.5: mastered / reviewing / unknown)
// 序列化采用枚举 name,与 DB 存储值一致
enum MasteryLevel {
  unknown,
  reviewing,
  mastered,
}

extension MasteryLevelX on MasteryLevel {
  String get wireValue => name;

  static MasteryLevel fromWireValue(String? value) {
    for (final level in MasteryLevel.values) {
      if (level.wireValue == value) return level;
    }
    return MasteryLevel.unknown;
  }
}
