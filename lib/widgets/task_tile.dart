import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/daily_task.dart';

/// Плитка ежедневного задания с прогресс-баром и наградой в Aqua Coins.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    this.onTap,
  });

  final DailyTask task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: task.isCompleted
                    ? AppColors.success.withOpacity(0.15)
                    : AppColors.primaryBlue.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                task.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.flag_rounded,
                color: task.isCompleted
                    ? AppColors.success
                    : AppColors.primaryBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.taskName,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: task.progress,
                      minHeight: 7,
                      backgroundColor: AppColors.softSurface,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        task.isCompleted
                            ? AppColors.success
                            : AppColors.turquoise,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${task.currentCount} / ${task.goalCount}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.coinYellow.withOpacity(0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '+${task.points}',
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.darkText,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
