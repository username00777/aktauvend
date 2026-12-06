import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../levels/level_data.dart';

/// Платформа (земля, парящая или движущаяся).
class GamePlatform extends PositionComponent {
  GamePlatform({
    required this.spec,
    required this.theme,
    this.tileSprite,
  }) : super(
          position: Vector2(spec.x, spec.y),
          size: Vector2(spec.width, spec.height),
        ) {
    _origin = Vector2(spec.x, spec.y);
  }

  final PlatformSpec spec;
  final LevelThemeType theme;
  final Sprite? tileSprite;

  late final Vector2 _origin;
  double _elapsed = 0;
  Vector2 lastDelta = Vector2.zero();

  Rect get aabb => Rect.fromLTWH(position.x, position.y, size.x, size.y);

  @override
  void update(double dt) {
    super.update(dt);
    if (spec.moveAxisX == 0 && spec.moveAxisY == 0) {
      lastDelta.setZero();
      return;
    }

    final prevX = position.x;
    final prevY = position.y;
    _elapsed += dt * (spec.moveSpeed / 60.0);

    position.x = _origin.x + math.sin(_elapsed) * spec.moveAxisX;
    position.y = _origin.y + math.sin(_elapsed) * spec.moveAxisY;
    lastDelta.setValues(position.x - prevX, position.y - prevY);
  }

  @override
  void render(Canvas canvas) {
    if (tileSprite != null) {
      if (spec.isGround) {
        // Для земли рисуем верхний тайл полосой и плотный фундамент снизу
        final bodyColor = switch (theme) {
          LevelThemeType.desert => const Color(0xFFD9943B),
          LevelThemeType.city => const Color(0xFF455A64),
          LevelThemeType.sea => const Color(0xFFE0A840),
          LevelThemeType.station => const Color(0xFF0D47A1),
        };
        canvas.drawRect(size.toRect(), Paint()..color = bodyColor);
        const double tileW = 140;
        const double tileH = 38;
        for (double x = 0; x < size.x; x += tileW) {
          final drawW = math.min(tileW, size.x - x);
          tileSprite!.render(
            canvas,
            position: Vector2(x, 0),
            size: Vector2(drawW, tileH),
          );
        }
      } else {
        tileSprite!.render(canvas, size: size);
      }
      return;
    }

    final topColor = switch (theme) {
      LevelThemeType.desert => const Color(0xFFF6C25B),
      LevelThemeType.city => const Color(0xFF607D8B),
      LevelThemeType.sea => const Color(0xFFFFD54F),
      LevelThemeType.station => const Color(0xFF19B5C9),
    };
    final bodyColor = switch (theme) {
      LevelThemeType.desert => const Color(0xFFD9943B),
      LevelThemeType.city => const Color(0xFF455A64),
      LevelThemeType.sea => const Color(0xFFE0A840),
      LevelThemeType.station => const Color(0xFF0D47A1),
    };

    final rect = size.toRect();
    final radius = spec.isGround ? 8.0 : 12.0;

    // Основное тело платформы
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = bodyColor,
    );

    // Верхняя кромка
    final capRect = Rect.fromLTWH(0, 0, size.x, math.min(10, size.y * 0.45));
    canvas.drawRRect(
      RRect.fromRectAndRadius(capRect, Radius.circular(radius)),
      Paint()..color = topColor,
    );
  }
}
