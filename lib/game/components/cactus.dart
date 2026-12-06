import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Кактус — классическое препятствие для пустынного уровня 1 «Вода — жизнь».
class CactusComponent extends PositionComponent {
  CactusComponent({required Vector2 position, this.sprite})
      : super(position: position, size: Vector2(36, 48));

  final Sprite? sprite;

  Rect get aabb => Rect.fromLTWH(
        position.x + 5,
        position.y + 4,
        size.x - 10,
        size.y - 4,
      );

  @override
  void render(Canvas canvas) {
    if (sprite != null) {
      sprite!.render(canvas, size: size);
      return;
    }
    final paint = Paint()..color = const Color(0xFF2E7D32);
    // Ствол
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(11, 2, 10, 42),
        const Radius.circular(5),
      ),
      paint,
    );
    // Левая ветка
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 14, 10, 7),
        const Radius.circular(3),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 8, 6, 12),
        const Radius.circular(3),
      ),
      paint,
    );
    // Правая ветка
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(20, 18, 10, 7),
        const Radius.circular(3),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(24, 11, 6, 13),
        const Radius.circular(3),
      ),
      paint,
    );
  }
}
