import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/achievement.dart';

/// Бейдж достижения на экране Профиль (заблокированные отображаются серыми).
class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    super.key,
    required this.achievement,
  });

  final Achievement achievement;

  IconData _resolveIcon(String name) {
    switch (name) {
      case 'water_drop':
        return Icons.water_drop_rounded;
      case 'eco':
        return Icons.eco_rounded;
      case 'sports_esports':
        return Icons.sports_esports_rounded;
      case 'location_city':
        return Icons.location_city_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.isUnlocked;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
        border: unlocked
            ? Border.all(color: AppColors.coinYellow, width: 1.8)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: unlocked
                  ? AppColors.coinYellow.withOpacity(0.24)
                  : AppColors.disabledGrey.withOpacity(0.28),
            ),
            child: Icon(
              _resolveIcon(achievement.icon),
              size: 28,
              color: unlocked ? AppColors.primaryBlue : AppColors.disabledGrey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            achievement.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: unlocked ? AppColors.darkText : AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            achievement.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
