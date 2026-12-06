import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../levels/level_data.dart';

/// Враг-патрульный (наземная клякса или летающая чайка на побережье Каспия).
class PatrolEnemy extends PositionComponent {
  PatrolEnemy({required this.spec, this.sprite})
      : super(
          position: Vector2(spec.x, spec.y),
          size: Vector2(spec.isFlying ? 46 : 40, spec.isFlying ? 32 : 40),
        ) {
    _startX = spec.x;
    _startY = spec.y;
  }

  final EnemySpec spec;
  final Sprite? sprite;
  late final double _startX;
  late final double _startY;
  double _dir = 1.0;
  double _flapTime = 0;

  Rect get aabb => Rect.fromLTWH(
        position.x + 7,
        position.y + 7,
        size.x - 14,
        size.y - 12,
      );

  @override
  void update(double dt) {
    super.update(dt);
    _flapTime += dt * 8;
    position.x += _dir * spec.speed * dt;
    if (position.x > _startX + spec.patrolDistance) {
      position.x = _startX + spec.patrolDistance;
      _dir = -1.0;
    } else if (position.x < _startX) {
      position.x = _startX;
      _dir = 1.0;
    }

    if (spec.isFlying) {
      position.y = _startY + math.sin(_flapTime * 0.7) * 14;
    }
  }

  @override
  void render(Canvas canvas) {
    if (sprite != null) {
      canvas.save();
      if (_dir < 0) {
        canvas.translate(size.x, 0);
        canvas.scale(-1, 1);
      }
      sprite!.render(canvas, size: size);
      canvas.restore();
      return;
    }
    if (spec.isFlying) {
      // Чайка
      final wingY = math.sin(_flapTime) * 6;
      final bodyPaint = Paint()..color = Colors.white;
      canvas.drawOval(
        Rect.fromLTWH(6, 10, size.x - 12, 14),
        bodyPaint,
      );
      final wingPaint = Paint()
        ..color = const Color(0xFF90A4AE)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(size.x / 2, 14),
        Offset(4, 6 + wingY),
        wingPaint,
      );
      canvas.drawLine(
        Offset(size.x / 2, 14),
        Offset(size.x - 4, 6 + wingY),
        wingPaint,
      );
      // Клюв
      canvas.drawCircle(
        Offset(_dir > 0 ? size.x - 5 : 5, 16),
        3,
        Paint()..color = const Color(0xFFFF9800),
      );
    } else {
      // Наземный враг-загрязнитель
      canvas.drawRRect(
        RRect.fromRectAndRadius(size.toRect(), const Radius.circular(14)),
        Paint()..color = const Color(0xFF6D4C41),
      );
      final eyePaint = Paint()..color = Colors.white;
      canvas.drawCircle(const Offset(12, 14), 4, eyePaint);
      canvas.drawCircle(const Offset(24, 14), 4, eyePaint);
      final pupilPaint = Paint()..color = const Color(0xFFE74C3C);
      canvas.drawCircle(const Offset(12, 14), 2, pupilPaint);
      canvas.drawCircle(const Offset(24, 14), 2, pupilPaint);
    }
  }
}
