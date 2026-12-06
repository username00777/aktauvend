import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../widgets/custom_button.dart';

/// Аргументы экрана результата уровня.
class LevelResultArgs {
  const LevelResultArgs({
    required this.levelId,
    required this.victory,
    required this.score,
    required this.dropsCollected,
    required this.deaths,
    required this.coinsEarned,
  });

  final int levelId;
  final bool victory;
  final int score;
  final int dropsCollected;
  final int deaths;
  final int coinsEarned;
}

/// Экран результата после победы или поражения в игре «Путь одной капли».
class LevelResultScreen extends StatelessWidget {
  const LevelResultScreen({super.key, required this.args});

  final LevelResultArgs args;

  int get _stars {
    if (!args.victory) return 0;
    if (args.deaths == 0 && args.dropsCollected >= 6) return 3;
    if (args.deaths <= 1) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasNextLevel = args.levelId < 4;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Персонаж-капелька при победе (или иконка поражения)
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: (args.victory
                                ? AppColors.softSurface
                                : AppColors.error.withOpacity(0.15)),
                        shape: BoxShape.circle,
                      ),
                      child: args.victory
                          ? Padding(
                              padding: const EdgeInsets.all(8),
                              child: Image.asset(
                                'assets/images/player/mascot_happy.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.emoji_events_rounded,
                                  size: 48,
                                  color: AppColors.coinOrange,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.sentiment_dissatisfied_rounded,
                              size: 48,
                              color: AppColors.error,
                            ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      args.victory
                          ? AppConstants.victoryTitle
                          : AppConstants.defeatTitle,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),

                    // Звёзды 1–3 при победе
                    if (args.victory)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final active = i < _stars;
                          return Icon(
                            active
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: active
                                ? AppColors.coinYellow
                                : AppColors.disabledGrey,
                            size: 38,
                          );
                        }),
                      ),
                    const SizedBox(height: 18),

                    // Итоговые метрики
                    _ResultRow(
                      label: AppConstants.scoreLabel,
                      value: '${args.score}',
                    ),
                    const SizedBox(height: 8),
                    _ResultRow(
                      label: AppConstants.dropsCollectedLabel,
                      value: '${args.dropsCollected} 💧',
                    ),
                    if (args.victory) ...[
                      const SizedBox(height: 8),
                      _ResultRow(
                        label: 'Награда',
                        value: '+${args.coinsEarned} ${AppConstants.currencyName}',
                        highlight: true,
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Кнопки перехода
                    if (args.victory && hasNextLevel)
                      CustomButton(
                        label: AppConstants.nextLevelButton,
                        icon: Icons.play_arrow_rounded,
                        color: AppColors.success,
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(
                            AppRoutes.game,
                            arguments: args.levelId + 1,
                          );
                        },
                      )
                    else
                      CustomButton(
                        label: AppConstants.restartButton,
                        icon: Icons.replay_rounded,
                        color: AppColors.primaryBlue,
                        onPressed: () {
                          Navigator.of(context).pushReplacementNamed(
                            AppRoutes.game,
                            arguments: args.levelId,
                          );
                        },
                      ),
                    const SizedBox(height: 12),
                    CustomButton(
                      label: AppConstants.toMenuButton,
                      color: AppColors.turquoise,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.coinYellow.withOpacity(0.24)
            : AppColors.softSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodyLarge),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: highlight ? AppColors.primaryBlue : AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}
