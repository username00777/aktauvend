import '../core/constants.dart';
import '../database/app_database.dart';
import '../models/achievement.dart';
import '../models/game_progress.dart';
import 'achievement_service.dart';
import 'task_service.dart';

/// Итоговая сводка после завершения уровня игры.
class LevelCompletionSummary {
  const LevelCompletionSummary({
    required this.levelId,
    required this.score,
    required this.dropsCollected,
    required this.deaths,
    required this.levelCoinsEarned,
    required this.taskCoinsEarned,
    required this.newBalance,
    required this.updatedProgress,
    required this.unlockedAchievements,
  });

  final int levelId;
  final int score;
  final int dropsCollected;
  final int deaths;
  final int levelCoinsEarned;
  final int taskCoinsEarned;
  final int newBalance;
  final GameProgress updatedProgress;
  final List<Achievement> unlockedAchievements;

  int get totalCoinsEarned => levelCoinsEarned + taskCoinsEarned;
}

/// Сервис сохранения игрового прогресса и атомарного начисления наград.
class GameService {
  GameService(
    this._database,
    this._taskService,
    this._achievementService,
  );

  final AppDatabase _database;
  final TaskService _taskService;
  final AchievementService _achievementService;

  /// Формула расчёта награды за уровень (бизнес-правило 7):
  /// базовая награда уровня (20 + (level-1)*5) + drops * 1 + 10 за прохождение без поражений.
  static int calculateLevelReward({
    required int levelId,
    required int dropsCollected,
    required int deaths,
  }) {
    final baseReward = 20 + (levelId - 1) * 5;
    final dropsBonus = dropsCollected;
    final flawlessBonus = deaths == 0 ? 10 : 0;
    return baseReward + dropsBonus + flawlessBonus;
  }

  Future<GameProgress?> getProgress(int userId) {
    return _database.getGameProgress(userId);
  }

  /// Сохраняет результат победы на уровне в ОДНОЙ транзакции SQLite:
  /// 1) считает награду по правилу 7;
  /// 2) создаёт запись в bonuses и увеличивает users.total_points;
  /// 3) обновляет game_progress и открывает следующий уровень;
  /// 4) записывает level_results;
  /// 5) обновляет ежедневные задания;
  /// 6) проверяет и разблокирует достижения.
  Future<LevelCompletionSummary> completeLevel({
    required int userId,
    required int levelId,
    required int score,
    required int dropsCollected,
    required int deaths,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final nowIso = timestamp.toIso8601String();
    final today = AppDatabase.todayDateString(timestamp);

    // Гарантируем, что на сегодня задания уже созданы
    await _taskService.getOrRefreshDailyTasks(userId, now: timestamp);

    final levelCoins = calculateLevelReward(
      levelId: levelId,
      dropsCollected: dropsCollected,
      deaths: deaths,
    );

    final levelTitle = (levelId >= 1 && levelId <= AppConstants.levelTitles.length)
        ? AppConstants.levelTitles[levelId - 1]
        : 'Уровень $levelId';

    final db = await _database.database;

    return db.transaction<LevelCompletionSummary>((txn) async {
      // 1. Читаем текущий баланс
      final userRows = await txn.query(
        'users',
        columns: ['total_points'],
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (userRows.isEmpty) {
        throw StateError('Пользователь #$userId не найден.');
      }
      final currentBalance = (userRows.first['total_points'] as int?) ?? 0;
      final balanceAfterLevel = currentBalance + levelCoins;

      // 2. Обновляем баланс и пишем историю бонусов
      await txn.update(
        'users',
        {'total_points': balanceAfterLevel},
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      await txn.insert('bonuses', {
        'user_id': userId,
        'bonus_type': 'game_level',
        'amount': levelCoins,
        'description': 'Уровень $levelId «$levelTitle»',
        'granted_at': nowIso,
      });

      // 3. Обновляем game_progress
      final progRows = await txn.query(
        'game_progress',
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      late GameProgress updatedProgress;
      if (progRows.isEmpty) {
        final nextLevel = (levelId + 1).clamp(1, 5);
        final progressId = await txn.insert('game_progress', {
          'user_id': userId,
          'level': nextLevel,
          'current_xp': score,
          'best_score': score,
          'levels_completed': 1,
          'drops_collected': dropsCollected,
          'last_played': nowIso,
        });
        updatedProgress = GameProgress(
          progressId: progressId,
          userId: userId,
          level: nextLevel,
          currentXp: score,
          bestScore: score,
          levelsCompleted: 1,
          dropsCollected: dropsCollected,
          lastPlayed: nowIso,
        );
      } else {
        final current = GameProgress.fromMap(progRows.first);
        final unlockedLevel =
            (levelId + 1 > current.level ? levelId + 1 : current.level)
                .clamp(1, 5);
        final bestScore = score > current.bestScore ? score : current.bestScore;
        final newLevelsCompleted = current.levelsCompleted + 1;
        final newDropsTotal = current.dropsCollected + dropsCollected;
        final newXp = current.currentXp + score;

        await txn.update(
          'game_progress',
          {
            'level': unlockedLevel,
            'current_xp': newXp,
            'best_score': bestScore,
            'levels_completed': newLevelsCompleted,
            'drops_collected': newDropsTotal,
            'last_played': nowIso,
          },
          where: 'user_id = ?',
          whereArgs: [userId],
        );

        updatedProgress = current.copyWith(
          level: unlockedLevel,
          currentXp: newXp,
          bestScore: bestScore,
          levelsCompleted: newLevelsCompleted,
          dropsCollected: newDropsTotal,
          lastPlayed: nowIso,
        );
      }

      // 4. Записываем level_results
      await txn.insert('level_results', {
        'user_id': userId,
        'level_id': levelId,
        'score': score,
        'drops': dropsCollected,
        'coins_earned': levelCoins,
        'played_at': nowIso,
      });

      // 5. Обновляем ежедневные задания
      int taskCoins = 0;
      taskCoins += await _taskService.advanceTaskInTransaction(
        txn: txn,
        userId: userId,
        taskDate: today,
        nameSubstring: 'Играйте в игру',
        incrementBy: 1,
      );
      if (dropsCollected > 0) {
        taskCoins += await _taskService.advanceTaskInTransaction(
          txn: txn,
          userId: userId,
          taskDate: today,
          nameSubstring: 'Соберите 20 капель',
          incrementBy: dropsCollected,
        );
      }

      // 6. Проверяем достижения
      final unlocked = await _achievementService.checkAndUnlockInTransaction(
        txn: txn,
        userId: userId,
        progress: updatedProgress,
        completedLevelId: levelId,
      );

      final finalBalance = balanceAfterLevel + taskCoins;

      return LevelCompletionSummary(
        levelId: levelId,
        score: score,
        dropsCollected: dropsCollected,
        deaths: deaths,
        levelCoinsEarned: levelCoins,
        taskCoinsEarned: taskCoins,
        newBalance: finalBalance,
        updatedProgress: updatedProgress,
        unlockedAchievements: unlocked,
      );
    });
  }
}
