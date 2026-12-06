import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../levels/level_data.dart';

/// Препятствие (шипы, грязная лужа, городская урна).
class ObstacleComponent extends PositionComponent {
  ObstacleComponent({required this.spec, this.sprite})
      : super(
          position: Vector2(spec.x, spec.y),
          size: Vector2(spec.width, spec.height),
        );

  final ObstacleSpec spec;
  final Sprite? sprite;

  Rect get aabb => Rect.fromLTWH(
        position.x + 6,
        position.y + 6,
        size.x - 12,
        size.y - 6,
      );

  @override
  void render(Canvas canvas) {
    if (sprite != null) {
      sprite!.render(canvas, size: size);
      return;
    }
    switch (spec.kind) {
      case ObstacleKind.spike:
        final paint = Paint()..color = const Color(0xFFE74C3C);
        final path = Path()
          ..moveTo(0, size.y)
          ..lineTo(size.x * 0.25, 2)
          ..lineTo(size.x * 0.5, size.y)
          ..lineTo(size.x * 0.75, 2)
          ..lineTo(size.x, size.y)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case ObstacleKind.puddle:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            size.toRect(),
            const Radius.circular(10),
          ),
          Paint()..color = const Color(0xFF5D4037),
        );
        break;
      case ObstacleKind.bin:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(4, 8, size.x - 8, size.y - 8),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFF37474F),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 2, size.x, 8),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF78909C),
        );
        break;
      case ObstacleKind.cactus:
        canvas.drawRRect(
          RRect.fromRectAndRadius(size.toRect(), const Radius.circular(6)),
          Paint()..color = const Color(0xFF2E7D32),
        );
        break;
    }
  }
}
