// FavoriteItem 错题本模型(PRD 6.2.5)
import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_message.dart';

part 'favorite_item.freezed.dart';
part 'favorite_item.g.dart';

/// 错题本收藏条目(收藏时复制内容快照,独立于原会话)
@freezed
class FavoriteItem with _$FavoriteItem {
  const factory FavoriteItem({
    required String id,
    required String sessionId,
    required String messageId,
    @Default(MessageType.user) String messageType,
    required String contentSnapshot,
    String? topic,
    required DateTime collectedAt,
    @Default('pending') String status, // pending(待巩固) | mastered(已掌握)
  }) = _FavoriteItem;

  factory FavoriteItem.fromJson(Map<String, dynamic> json) =>
      _$FavoriteItemFromJson(json);
}
