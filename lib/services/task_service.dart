import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/daily_task.dart';

/// Сервис ежедневных заданий (обновление раз в сутки по task_date).
class TaskService {
  TaskService(this._database);

  final AppDatabase _database;

  /// Загружает задания на дату [date]. Если на эту дату заданий ещё нет,
  /// сбрасывает старые и генерирует новый дневной набор (бизнес-правило 2).
  Future<List<DailyTask>> getOrRefreshDailyTasks(
    int userId, {
    DateTime? now,
  }) async {
    final dateStr = AppDatabase.todayDateString(now);
    final existing = await _database.getDailyTasks(userId, dateStr);
    if (existing.isNotEmpty) return existing;

    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.delete(
        'daily_tasks',
        where: 'user_id = ? AND task_date != ?',
        whereArgs: [userId, dateStr],
      );
      await _database.seedDailyTasksForUser(txn, userId, dateStr);
    });

    return _database.getDailyTasks(userId, dateStr);
  }

  /// Отметить посещение водной станции (кнопка «Я у водомата» на карточке).
  /// Возвращает количество начисленных монет (0, если задание уже выполнено).
  Future<int> markStationVisited(int userId, {DateTime? now}) async {
    final dateStr = AppDatabase.todayDateString(now);
    await getOrRefreshDailyTasks(userId, now: now);

    final db = await _database.database;
    return db.transaction<int>((txn) async {
      return advanceTaskInTransaction(
        txn: txn,
        userId: userId,
        taskDate: dateStr,
        nameSubstring: 'Посетите водную станцию',
        incrementBy: 1,
        bonusType: 'visit',
      );
    });
  }

  /// Внутренний метод обновления прогресса задания внутри уже открытой транзакции.
  /// Если задание завершается, начисляет монеты и пишет операцию в bonuses.
  Future<int> advanceTaskInTransaction({
    required Transaction txn,
    required int userId,
    required String taskDate,
    required String nameSubstring,
    required int incrementBy,
    String bonusType = 'daily_task',
  }) async {
    if (incrementBy <= 0) return 0;

    final rows = await txn.query(
      'daily_tasks',
      where: 'user_id = ? AND task_date = ? AND status = ?',
      whereArgs: [userId, taskDate, 'active'],
    );

    int totalEarned = 0;
    final nowIso = DateTime.now().toIso8601String();

    for (final row in rows) {
      final task = DailyTask.fromMap(row);
      if (!task.taskName.contains(nameSubstring)) continue;

      final nextCount =
          (task.currentCount + incrementBy).clamp(0, task.goalCount);
      final isNowCompleted = nextCount >= task.goalCount;

      await txn.update(
        'daily_tasks',
        {
          'current_count': nextCount,
          'status': isNowCompleted ? 'completed' : 'active',
        },
        where: 'task_id = ?',
        whereArgs: [task.taskId],
      );

      if (isNowCompleted && task.points > 0) {
        final userRows = await txn.query(
          'users',
          columns: ['total_points'],
          where: 'user_id = ?',
          whereArgs: [userId],
          limit: 1,
        );
        if (userRows.isNotEmpty) {
          final currentBalance = (userRows.first['total_points'] as int?) ?? 0;
          await txn.update(
            'users',
            {'total_points': currentBalance + task.points},
            where: 'user_id = ?',
            whereArgs: [userId],
          );
          await txn.insert('bonuses', {
            'user_id': userId,
            'bonus_type': bonusType,
            'amount': task.points,
            'description': 'Задание: ${task.taskName}',
            'granted_at': nowIso,
          });
          totalEarned += task.points;
        }
      }
    }

    return totalEarned;
  }
}
