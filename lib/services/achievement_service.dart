import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/achievement.dart';
import '../models/game_progress.dart';

/// Сервис проверки и разблокировки достижений пользователя.
class AchievementService {
  AchievementService(this._database);

  final AppDatabase _database;

  Future<List<Achievement>> getAchievements(int userId) {
    return _database.getAchievements(userId);
  }

  /// Проверяет условия достижений внутри транзакции после прохождения уровня.
  /// Возвращает список только что разблокированных достижений.
  Future<List<Achievement>> checkAndUnlockInTransaction({
    required Transaction txn,
    required int userId,
    required GameProgress progress,
    required int completedLevelId,
  }) async {
    final rows = await txn.query(
      'achievements',
      where: 'user_id = ? AND unlocked_at IS NULL',
      whereArgs: [userId],
    );

    final unlockedNow = <Achievement>[];
    final nowIso = DateTime.now().toIso8601String();

    for (final row in rows) {
      final item = Achievement.fromMap(row);
      bool shouldUnlock = false;

      switch (item.title) {
        case 'Новичок':
          shouldUnlock = progress.levelsCompleted >= 1;
          break;
        case 'Эколог':
          shouldUnlock = progress.dropsCollected >= 100;
          break;
        case 'Игрок':
          shouldUnlock = progress.levelsCompleted >= 5;
          break;
        case 'Заботливый город':
          shouldUnlock = completedLevelId >= 3 || progress.level >= 4;
          break;
      }

      if (shouldUnlock) {
        await txn.update(
          'achievements',
          {'unlocked_at': nowIso},
          where: 'achievement_id = ?',
          whereArgs: [item.achievementId],
        );
        unlockedNow.add(
          Achievement(
            achievementId: item.achievementId,
            userId: item.userId,
            title: item.title,
            description: item.description,
            pointsWorth: item.pointsWorth,
            icon: item.icon,
            unlockedAt: nowIso,
          ),
        );
      }
    }

    return unlockedNow;
  }
}
