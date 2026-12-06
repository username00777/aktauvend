/// Модель игрового прогресса пользователя в «Путь одной капли».
class GameProgress {
  const GameProgress({
    required this.progressId,
    required this.userId,
    required this.level,
    required this.currentXp,
    required this.bestScore,
    required this.levelsCompleted,
    required this.dropsCollected,
    required this.lastPlayed,
  });

  final int progressId;
  final int userId;
  final int level; // максимальный открытый уровень (1..4)
  final int currentXp;
  final int bestScore;
  final int levelsCompleted;
  final int dropsCollected;
  final String lastPlayed;

  GameProgress copyWith({
    int? progressId,
    int? userId,
    int? level,
    int? currentXp,
    int? bestScore,
    int? levelsCompleted,
    int? dropsCollected,
    String? lastPlayed,
  }) {
    return GameProgress(
      progressId: progressId ?? this.progressId,
      userId: userId ?? this.userId,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      bestScore: bestScore ?? this.bestScore,
      levelsCompleted: levelsCompleted ?? this.levelsCompleted,
      dropsCollected: dropsCollected ?? this.dropsCollected,
      lastPlayed: lastPlayed ?? this.lastPlayed,
    );
  }

  factory GameProgress.fromMap(Map<String, Object?> map) {
    return GameProgress(
      progressId: map['progress_id'] as int,
      userId: map['user_id'] as int,
      level: (map['level'] as int?) ?? 1,
      currentXp: (map['current_xp'] as int?) ?? 0,
      bestScore: (map['best_score'] as int?) ?? 0,
      levelsCompleted: (map['levels_completed'] as int?) ?? 0,
      dropsCollected: (map['drops_collected'] as int?) ?? 0,
      lastPlayed: (map['last_played'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'progress_id': progressId,
      'user_id': userId,
      'level': level,
      'current_xp': currentXp,
      'best_score': bestScore,
      'levels_completed': levelsCompleted,
      'drops_collected': dropsCollected,
      'last_played': lastPlayed,
    };
  }
}
