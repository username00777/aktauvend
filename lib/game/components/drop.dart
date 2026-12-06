import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Собираемая капля воды (+1 капля, +10 очков) или ключ-капля для уровня 4.
class WaterDropItem extends PositionComponent {
  WaterDropItem({
    required Vector2 position,
    this.isKey = false,
    this.sprite,
  }) : super(
          position: position,
          size: Vector2(isKey ? 34 : 26, isKey ? 38 : 30),
        ) {
    _baseY = position.y;
  }

  final bool isKey;
  final Sprite? sprite;
  late final double _baseY;
  double _time = 0;
  bool collected = false;

  Rect get aabb => Rect.fromLTWH(position.x, position.y, size.x, size.y);

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt * 3.5;
    position.y = _baseY + math.sin(_time) * 4.5;
  }

  @override
  void render(Canvas canvas) {
    if (collected) return;
    if (sprite != null) {
      sprite!.render(canvas, size: size);
      return;
    }
    final cx = size.x / 2;
    final path = Path()
      ..moveTo(cx, 1)
      ..cubicTo(size.x, size.y * 0.55, size.x, size.y, cx, size.y)
      ..cubicTo(0, size.y, 0, size.y * 0.55, cx, 1)
      ..close();

    final paint = Paint()
      ..color = isKey ? const Color(0xFFFFC83D) : const Color(0xFF29B6F6);
    canvas.drawPath(path, paint);

    // Блик
    canvas.drawCircle(
      Offset(cx - 4, size.y * 0.55),
      2.5,
      Paint()..color = Colors.white.withOpacity(0.75),
    );

    // Если это ключ-капля на уровне 4 — рисуем ободок ключа
    if (isKey) {
      canvas.drawCircle(
        Offset(cx, size.y * 0.62),
        5,
        Paint()
          ..color = const Color(0xFF0D2B5C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }
}

/// Искры при сборе капли или монеты.
class CollectSparkEffect extends PositionComponent {
  CollectSparkEffect({
    required Vector2 origin,
    required this.color,
  }) : super(position: origin);

  final Color color;
  double _age = 0;
  static const double _duration = 0.35;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_age / _duration).clamp(0.0, 1.0);
    final alpha = (1.0 - t).clamp(0.0, 1.0);
    final paint = Paint()..color = color.withOpacity(alpha);

    for (int i = 0; i < 6; i++) {
      final angle = (math.pi * 2 / 6) * i;
      final dist = 8 + t * 24;
      final dx = math.cos(angle) * dist;
      final dy = math.sin(angle) * dist;
      canvas.drawCircle(Offset(dx, dy), 3.2 * (1 - t * 0.5), paint);
    }
  }
}
