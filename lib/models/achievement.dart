/// Модель достижения пользователя.
class Achievement {
  const Achievement({
    required this.achievementId,
    required this.userId,
    required this.title,
    required this.description,
    required this.pointsWorth,
    required this.icon,
    this.unlockedAt,
  });

  final int achievementId;
  final int userId;
  final String title;
  final String description;
  final int pointsWorth;
  final String icon;
  final String? unlockedAt;

  bool get isUnlocked => unlockedAt != null && unlockedAt!.isNotEmpty;

  factory Achievement.fromMap(Map<String, Object?> map) {
    return Achievement(
      achievementId: map['achievement_id'] as int,
      userId: map['user_id'] as int,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      pointsWorth: (map['points_worth'] as int?) ?? 0,
      icon: (map['icon'] as String?) ?? 'star',
      unlockedAt: map['unlocked_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'achievement_id': achievementId,
      'user_id': userId,
      'title': title,
      'description': description,
      'points_worth': pointsWorth,
      'icon': icon,
      'unlocked_at': unlockedAt,
    };
  }
}
