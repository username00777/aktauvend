/// Модель ежедневного задания.
class DailyTask {
  const DailyTask({
    required this.taskId,
    required this.userId,
    required this.taskName,
    required this.goalCount,
    required this.currentCount,
    required this.status,
    required this.points,
    required this.taskDate,
  });

  final int taskId;
  final int userId;
  final String taskName;
  final int goalCount;
  final int currentCount;
  final String status; // 'active' | 'completed'
  final int points;
  final String taskDate; // формат YYYY-MM-DD

  bool get isCompleted => status == 'completed';

  double get progress {
    if (goalCount <= 0) return 0;
    return (currentCount / goalCount).clamp(0.0, 1.0);
  }

  factory DailyTask.fromMap(Map<String, Object?> map) {
    return DailyTask(
      taskId: map['task_id'] as int,
      userId: map['user_id'] as int,
      taskName: map['task_name'] as String,
      goalCount: (map['goal_count'] as int?) ?? 1,
      currentCount: (map['current_count'] as int?) ?? 0,
      status: (map['status'] as String?) ?? 'active',
      points: (map['points'] as int?) ?? 0,
      taskDate: (map['task_date'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'task_id': taskId,
      'user_id': userId,
      'task_name': taskName,
      'goal_count': goalCount,
      'current_count': currentCount,
      'status': status,
      'points': points,
      'task_date': taskDate,
    };
  }
}
