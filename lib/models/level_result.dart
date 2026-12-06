/// Модель результата прохождения игрового уровня.
class LevelResultRecord {
  const LevelResultRecord({
    required this.resultId,
    required this.userId,
    required this.levelId,
    required this.score,
    required this.drops,
    required this.coinsEarned,
    required this.playedAt,
  });

  final int resultId;
  final int userId;
  final int levelId;
  final int score;
  final int drops;
  final int coinsEarned;
  final String playedAt;

  factory LevelResultRecord.fromMap(Map<String, Object?> map) {
    return LevelResultRecord(
      resultId: map['result_id'] as int,
      userId: map['user_id'] as int,
      levelId: map['level_id'] as int,
      score: map['score'] as int,
      drops: map['drops'] as int,
      coinsEarned: map['coins_earned'] as int,
      playedAt: (map['played_at'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'result_id': resultId,
      'user_id': userId,
      'level_id': levelId,
      'score': score,
      'drops': drops,
      'coins_earned': coinsEarned,
      'played_at': playedAt,
    };
  }
}
