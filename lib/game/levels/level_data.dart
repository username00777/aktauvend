import 'package:flutter/material.dart';

/// Тема визуального оформления уровня.
enum LevelThemeType { desert, city, sea, station }

/// Описание платформы (обычной или движущейся).
class PlatformSpec {
  const PlatformSpec({
    required this.x,
    required this.y,
    required this.width,
    this.height = 28,
    this.isGround = false,
    this.moveAxisX = 0,
    this.moveAxisY = 0,
    this.moveSpeed = 60,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final bool isGround;
  final double moveAxisX; // амплитуда движения по X (0 — статичная)
  final double moveAxisY; // амплитуда движения по Y
  final double moveSpeed;
}

/// Описание капли воды или ключа-капли (для уровня 4).
class DropSpec {
  const DropSpec(this.x, this.y, {this.isKey = false});
  final double x;
  final double y;
  final bool isKey;
}

/// Описание игровой монеты (+25 очков).
class CoinSpec {
  const CoinSpec(this.x, this.y);
  final double x;
  final double y;
}

/// Тип препятствия.
enum ObstacleKind { cactus, spike, puddle, bin }

/// Описание препятствия.
class ObstacleSpec {
  const ObstacleSpec({
    required this.x,
    required this.y,
    required this.kind,
    this.width = 36,
    this.height = 44,
  });

  final double x;
  final double y;
  final ObstacleKind kind;
  final double width;
  final double height;
}

/// Описание патрульного врага (наземного или чайки).
class EnemySpec {
  const EnemySpec({
    required this.x,
    required this.y,
    required this.patrolDistance,
    this.speed = 75,
    this.isFlying = false,
  });

  final double x;
  final double y;
  final double patrolDistance;
  final double speed;
  final bool isFlying;
}

/// Подсказка в мире (используется на обучающем уровне 1).
class WorldHintSpec {
  const WorldHintSpec(this.x, this.y, this.text);
  final double x;
  final double y;
  final String text;
}

/// Полное декларативное описание уровня игры «Путь одной капли».
class LevelData {
  const LevelData({
    required this.id,
    required this.title,
    required this.theme,
    required this.skyTopColor,
    required this.skyBottomColor,
    required this.worldWidth,
    required this.groundY,
    required this.playerSpawn,
    required this.finishX,
    required this.finishY,
    required this.platforms,
    required this.drops,
    required this.coins,
    required this.obstacles,
    required this.enemies,
    this.hints = const [],
    this.requiredKeys = 0,
  });

  final int id;
  final String title;
  final LevelThemeType theme;
  final Color skyTopColor;
  final Color skyBottomColor;
  final double worldWidth;
  final double groundY;
  final Offset playerSpawn;
  final double finishX;
  final double finishY;
  final List<PlatformSpec> platforms;
  final List<DropSpec> drops;
  final List<CoinSpec> coins;
  final List<ObstacleSpec> obstacles;
  final List<EnemySpec> enemies;
  final List<WorldHintSpec> hints;
  final int requiredKeys;
}
