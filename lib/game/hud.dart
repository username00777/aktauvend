import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'aqua_game.dart';

/// Игровой HUD: счёт, капли, ключи (для уровня 4), сердечки, пауза и мобильные кнопки управления.
class GameHudOverlay extends StatelessWidget {
  const GameHudOverlay({
    super.key,
    required this.game,
    required this.onPausePressed,
  });

  final AquaGame game;
  final VoidCallback onPausePressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          // Верхняя панель статуса
          Positioned(
            top: 10,
            left: 14,
            right: 14,
            child: Row(
              children: [
                // Сердечки (3 жизни)
                ValueListenableBuilder<int>(
                  valueListenable: game.livesNotifier,
                  builder: (_, lives, __) {
                    return _HudPill(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (i) {
                          final full = i < lives;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Icon(
                              full
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: full
                                  ? AppColors.error
                                  : AppColors.disabledGrey,
                              size: 20,
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),

                // Собранные капли
                ValueListenableBuilder<int>(
                  valueListenable: game.dropsNotifier,
                  builder: (_, drops, __) {
                    return _HudPill(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.water_drop_rounded,
                            color: AppColors.secondaryBlue,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$drops',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppColors.darkText,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),

                // Ключи-капли (только на уровне 4)
                if (game.levelData.requiredKeys > 0) ...[
                  ValueListenableBuilder<int>(
                    valueListenable: game.keysNotifier,
                    builder: (_, keys, __) {
                      return _HudPill(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.key_rounded,
                              color: AppColors.coinOrange,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$keys/${game.levelData.requiredKeys}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                ],

                // Счёт
                ValueListenableBuilder<int>(
                  valueListenable: game.scoreNotifier,
                  builder: (_, score, __) {
                    return _HudPill(
                      child: Text(
                        'Счёт: $score',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.darkText,
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),

                // Кнопка паузы (48×48)
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Material(
                    color: Colors.white.withOpacity(0.92),
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onPausePressed,
                      child: const Icon(
                        Icons.pause_rounded,
                        color: AppColors.darkText,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Всплывающее игровое сообщение (например, о ключах/шлюзе)
          Positioned(
            top: 72,
            left: 24,
            right: 24,
            child: ValueListenableBuilder<String?>(
              valueListenable: game.bannerMessageNotifier,
              builder: (_, msg, __) {
                if (msg == null) return const SizedBox.shrink();
                return Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkText.withOpacity(0.84),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      msg,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Мобильное управление снизу: ◀ ▶ слева, «Прыжок» справа
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _ControlPadButton(
                      icon: Icons.arrow_left_rounded,
                      onPressChange: game.setLeftPressed,
                    ),
                    const SizedBox(width: 14),
                    _ControlPadButton(
                      icon: Icons.arrow_right_rounded,
                      onPressChange: game.setRightPressed,
                    ),
                  ],
                ),
                GestureDetector(
                  onTapDown: (_) => game.triggerJump(),
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryCardGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withOpacity(0.42),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                        Text(
                          'Прыжок',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkText.withOpacity(0.10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ControlPadButton extends StatelessWidget {
  const _ControlPadButton({
    required this.icon,
    required this.onPressChange,
  });

  final IconData icon;
  final void Function(bool pressed) onPressChange;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onPressChange(true),
      onTapUp: (_) => onPressChange(false),
      onTapCancel: () => onPressChange(false),
      child: Container(
        width: 66,
        height: 66,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.88),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primaryBlue, width: 2.5),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Icon(icon, size: 42, color: AppColors.primaryBlue),
      ),
    );
  }
}
