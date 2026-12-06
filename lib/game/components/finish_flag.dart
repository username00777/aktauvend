import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Финишный флаг / водный источник.
/// На уровне 4 работает как шлюз, открывающийся после сбора 3 ключей-капель.
class FinishFlagComponent extends PositionComponent {
  FinishFlagComponent({
    required Vector2 position,
    this.isLocked = false,
    this.sprite,
  }) : super(position: position, size: Vector2(60, 76));

  bool isLocked;
  final Sprite? sprite;
  double _waveTime = 0;

  Rect get aabb => Rect.fromLTWH(position.x, position.y, size.x, size.y);

  @override
  void update(double dt) {
    super.update(dt);
    _waveTime += dt * 4.0;
  }

  @override
  void render(Canvas canvas) {
    if (sprite != null) {
      sprite!.render(
        canvas,
        size: size,
        overridePaint: isLocked
            ? (Paint()..color = Colors.white.withOpacity(0.5))
            : null,
      );
      if (isLocked) {
        canvas.drawCircle(
          Offset(size.x / 2, size.y * 0.35),
          10,
          Paint()..color = const Color(0xFFE74C3C),
        );
      }
      return;
    }
    // Постамент-источник
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, size.y - 16, size.x - 8, 16),
        const Radius.circular(6),
      ),
      Paint()
        ..color = isLocked ? const Color(0xFF90A4AE) : const Color(0xFF19B5C9),
    );

    // Флагшток
    canvas.drawLine(
      Offset(14, size.y - 16),
      const Offset(14, 6),
      Paint()
        ..color = const Color(0xFF0D2B5C)
        ..strokeWidth = 4,
    );

    // Полотно флага
    final wave = math.sin(_waveTime) * 3;
    final flagPath = Path()
      ..moveTo(16, 8)
      ..quadraticBezierTo(34, 6 + wave, 50, 14)
      ..lineTo(50, 34)
      ..quadraticBezierTo(34, 28 + wave, 16, 32)
      ..close();

    canvas.drawPath(
      flagPath,
      Paint()
        ..color = isLocked ? const Color(0xFFB0BEC5) : const Color(0xFF2ECC71),
    );

    // Капля или замок на флаге
    canvas.drawCircle(
      const Offset(32, 20),
      5,
      Paint()..color = isLocked ? const Color(0xFFE74C3C) : Colors.white,
    );
  }
}
