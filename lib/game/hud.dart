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
          // Верхняя панель статуса (защищена от переполнения на узких экранах)
          Positioned(
            top: 10,
            left: 14,
            right: 14,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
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
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 2),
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

                      // Ключи-капли (только на уровне 4)
                      if (game.levelData.requiredKeys > 0)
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
                    ],
                  ),
                ),
                const SizedBox(width: 8),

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
            top: 66,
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

          // Мобильное управление снизу (через Listener для идеального мультитача без отмены жестов)
          Positioned(
            left: 18,
            right: 18,
            bottom: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _ControlPadButton(
                      icon: Icons.keyboard_arrow_left_rounded,
                      onPressChange: game.setLeftPressed,
                    ),
                    const SizedBox(width: 14),
                    _ControlPadButton(
                      icon: Icons.keyboard_arrow_right_rounded,
                      onPressChange: game.setRightPressed,
                    ),
                  ],
                ),
                Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) => game.triggerJump(),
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
                          Icons.keyboard_arrow_up_rounded,
                          color: Colors.white,
                          size: 32,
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

class _ControlPadButton extends StatefulWidget {
  const _ControlPadButton({
    required this.icon,
    required this.onPressChange,
  });

  final IconData icon;
  final void Function(bool pressed) onPressChange;

  @override
  State<_ControlPadButton> createState() => _ControlPadButtonState();
}

class _ControlPadButtonState extends State<_ControlPadButton> {
  final Set<int> _activePointers = <int>{};

  void _handleDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    setState(() {});
    widget.onPressChange(true);
  }

  void _handleUpOrCancel(int pointer) {
    _activePointers.remove(pointer);
    setState(() {});
    if (_activePointers.isEmpty) {
      widget.onPressChange(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _activePointers.isNotEmpty;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _handleDown,
      onPointerUp: (e) => _handleUpOrCancel(e.pointer),
      onPointerCancel: (e) => _handleUpOrCancel(e.pointer),
      child: AnimatedScale(
        scale: pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 70),
        child: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: pressed
                ? AppColors.softSurface
                : Colors.white.withOpacity(0.90),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primaryBlue, width: 2.5),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Icon(widget.icon, size: 42, color: AppColors.primaryBlue),
        ),
      ),
    );
  }
}
