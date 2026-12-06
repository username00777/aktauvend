import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import '../widgets/custom_button.dart';
import '../widgets/level_tile.dart';

/// Вкладка 3 — PLAY (ИГРА): персонаж-капелька, 4 уровня с замками и кнопка «Играть».
class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  static const List<String> _levelSubtitles = [
    'Пустыня · Обучение и первые капли',
    'Город Актау · Движущиеся платформы и препятствия',
    'Побережье Каспия · Волны и чайки-враги',
    'Водная станция · Собери 3 ключа-капли и открой шлюз',
  ];

  void _startLevel(BuildContext context, int levelId) {
    Navigator.of(context).pushNamed(AppRoutes.game, arguments: levelId);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final progress = state.gameProgress;
    final rawProgressLevel = (progress?.level ?? 1).clamp(1, 5);
    final playableLevel = rawProgressLevel.clamp(1, 4);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
        children: [
          // Шапка с кубком
          Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.coinOrange,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppConstants.gameTitle,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Рекорд: ${progress?.bestScore ?? 0}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Карточка героя-капельки (подмигивает и показывает палец вверх)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryCardGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 92,
                  height: 98,
                  child: _HeroDropMascot(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Помоги Капельке!',
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Путешествуй по Актау, собирай капли воды и зарабатывай Aqua Coins!',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.92),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Список из 4 уровней
          ...List.generate(AppConstants.levelTitles.length, (index) {
            final levelNum = index + 1;
            final isUnlocked = levelNum <= rawProgressLevel;
            final isCompleted = levelNum < rawProgressLevel;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LevelTile(
                levelNumber: levelNum,
                title: AppConstants.levelTitles[index],
                subtitle: _levelSubtitles[index],
                isUnlocked: isUnlocked,
                isCompleted: isCompleted,
                onPlay: () => _startLevel(context, levelNum),
              ),
            );
          }),

          const SizedBox(height: 8),
          CustomButton(
            label: '${AppConstants.playButton} — Уровень $playableLevel',
            icon: Icons.play_arrow_rounded,
            color: AppColors.coinOrange,
            height: 58,
            onPressed: () => _startLevel(context, playableLevel),
          ),
        ],
      ),
    );
  }
}

/// Персонаж-капелька из assets/images/player/mascot_wink.png (с запасным CustomPainter).
class _HeroDropMascot extends StatelessWidget {
  const _HeroDropMascot();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/player/mascot_wink.png',
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => CustomPaint(
        painter: _MascotPainter(),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.45;
    final cy = size.height * 0.56;

    // Тело-капля
    final dropPath = Path()
      ..moveTo(cx, size.height * 0.06)
      ..cubicTo(
        cx + 34,
        size.height * 0.42,
        cx + 34,
        size.height * 0.88,
        cx,
        size.height * 0.90,
      )
      ..cubicTo(
        cx - 34,
        size.height * 0.88,
        cx - 34,
        size.height * 0.42,
        cx,
        size.height * 0.06,
      )
      ..close();

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9BE7FF), Color(0xFF29B6F6), Color(0xFF0288D1)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(dropPath, bodyPaint);

    // Блик
    final highlightPaint = Paint()..color = Colors.white.withOpacity(0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - 10, cy - 14),
        width: 9,
        height: 16,
      ),
      highlightPaint,
    );

    // Левый глаз (открытый)
    final eyePaint = Paint()..color = AppColors.darkText;
    canvas.drawCircle(Offset(cx - 10, cy), 4.5, eyePaint);
    canvas.drawCircle(
      Offset(cx - 8.8, cy - 1.5),
      1.6,
      Paint()..color = Colors.white,
    );

    // Правый глаз (подмигивает)
    final winkPaint = Paint()
      ..color = AppColors.darkText
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final winkPath = Path()
      ..moveTo(cx + 4, cy)
      ..quadraticBezierTo(cx + 10, cy - 5, cx + 16, cy);
    canvas.drawPath(winkPath, winkPaint);

    // Улыбка
    final smilePath = Path()
      ..moveTo(cx - 9, cy + 12)
      ..quadraticBezierTo(cx, cy + 20, cx + 10, cy + 12);
    canvas.drawPath(smilePath, winkPaint);

    // Ручка с пальцем вверх справа
    final armPaint = Paint()
      ..color = const Color(0xFF4FC3F7)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx + 24, cy + 8),
      Offset(cx + 38, cy - 2),
      armPaint,
    );
    // Поднятый большой палец
    canvas.drawLine(
      Offset(cx + 38, cy - 2),
      Offset(cx + 38, cy - 14),
      armPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
