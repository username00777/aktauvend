import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Плитка уровня на экране PLAY с прогресс-баром, замком и кнопкой запуска.
class LevelTile extends StatelessWidget {
  const LevelTile({
    super.key,
    required this.levelNumber,
    required this.title,
    required this.subtitle,
    required this.isUnlocked,
    required this.isCompleted,
    required this.onPlay,
  });

  final int levelNumber;
  final String title;
  final String subtitle;
  final bool isUnlocked;
  final bool isCompleted;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progressValue = isCompleted ? 1.0 : (isUnlocked ? 0.25 : 0.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isUnlocked
            ? AppColors.cardSurface
            : AppColors.cardSurface.withOpacity(0.75),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: isUnlocked ? AppTheme.primaryCardGradient : null,
              color: isUnlocked ? null : AppColors.disabledGrey.withOpacity(0.45),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: isUnlocked
                  ? Text(
                      '$levelNumber',
                      style: textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    )
                  : const Icon(
                      Icons.lock_rounded,
                      color: AppColors.mutedText,
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$levelNumber. $title',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isUnlocked ? AppColors.darkText : AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    minHeight: 6,
                    backgroundColor: AppColors.softSurface,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCompleted ? AppColors.success : AppColors.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 48,
            height: 48,
            child: Material(
              color: isUnlocked
                  ? AppColors.primaryBlue
                  : AppColors.disabledGrey.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: isUnlocked ? onPlay : null,
                borderRadius: BorderRadius.circular(16),
                child: Icon(
                  isUnlocked ? Icons.play_arrow_rounded : Icons.lock_outline,
                  color: isUnlocked ? Colors.white : AppColors.mutedText,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
