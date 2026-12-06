import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Игровая золотая монета Aqua Coin (+25 очков).
class GameCoinItem extends PositionComponent {
  GameCoinItem({required Vector2 position, this.sprite})
      : super(position: position, size: Vector2(28, 28)) {
    _baseY = position.y;
  }

  final Sprite? sprite;

  late final double _baseY;
  double _time = 0;
  bool collected = false;

  Rect get aabb => Rect.fromLTWH(position.x, position.y, size.x, size.y);

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt * 4.2;
    position.y = _baseY + math.cos(_time) * 3.5;
  }

  @override
  void render(Canvas canvas) {
    if (collected) return;
    if (sprite != null) {
      sprite!.render(canvas, size: size);
      return;
    }
    final center = Offset(size.x / 2, size.y / 2);
    canvas.drawCircle(center, 12, Paint()..color = const Color(0xFFFFC83D));
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      Offset(center.dx - 3, center.dy - 3),
      2.5,
      Paint()..color = Colors.white.withOpacity(0.8),
    );
  }
}
