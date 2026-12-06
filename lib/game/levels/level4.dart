import 'package:flutter/material.dart';

import 'level_data.dart';

/// Уровень 4 — Водная станция «Вместе к будущему» (финал):
/// головоломка — нужно собрать 3 «ключа-капли», чтобы открыть шлюз и завершить уровень.
const LevelData level4Data = LevelData(
  id: 4,
  title: 'Вместе к будущему',
  theme: LevelThemeType.station,
  skyTopColor: Color(0xFF1E88E5),
  skyBottomColor: Color(0xFFBFE9FF),
  worldWidth: 2850,
  groundY: 420,
  playerSpawn: Offset(70, 350),
  finishX: 2700,
  finishY: 348,
  requiredKeys: 3,
  hints: [
    WorldHintSpec(120, 290, 'Собери 3 ключа-капли 🔑'),
  ],
  platforms: [
    PlatformSpec(x: 0, y: 420, width: 460, height: 120, isGround: true),
    // Верхний ярус для ключа №1
    PlatformSpec(x: 310, y: 320, width: 150),
    PlatformSpec(x: 510, y: 245, width: 140),
    PlatformSpec(x: 560, y: 420, width: 440, height: 120, isGround: true),
    // Движущийся мост к ключу №2
    PlatformSpec(x: 1090, y: 350, width: 140, moveAxisX: 100, moveSpeed: 85),
    PlatformSpec(x: 1330, y: 270, width: 150),
    PlatformSpec(x: 1340, y: 420, width: 480, height: 120, isGround: true),
    // Подъёмник к ключу №3
    PlatformSpec(x: 1910, y: 340, width: 140, moveAxisY: 75, moveSpeed: 75),
    PlatformSpec(x: 2140, y: 255, width: 160),
    PlatformSpec(x: 2140, y: 420, width: 710, height: 120, isGround: true),
  ],
  drops: [
    DropSpec(230, 375),
    // Ключ-капля №1
    DropSpec(575, 200, isKey: true),
    DropSpec(680, 375),
    DropSpec(760, 375),
    // Ключ-капля №2
    DropSpec(1400, 225, isKey: true),
    DropSpec(1510, 375),
    DropSpec(1600, 375),
    // Ключ-капля №3
    DropSpec(2210, 210, isKey: true),
    DropSpec(2320, 375),
    DropSpec(2440, 375),
    DropSpec(2540, 375),
  ],
  coins: [
    CoinSpec(375, 275),
    CoinSpec(1140, 295),
    CoinSpec(1970, 240),
    CoinSpec(2490, 330),
  ],
  obstacles: [
    ObstacleSpec(x: 840, y: 386, kind: ObstacleKind.spike, width: 36, height: 34),
    ObstacleSpec(
      x: 1680,
      y: 404,
      kind: ObstacleKind.puddle,
      width: 64,
      height: 16,
    ),
    ObstacleSpec(x: 2380, y: 386, kind: ObstacleKind.spike, width: 36, height: 34),
  ],
  enemies: [
    EnemySpec(x: 620, y: 382, patrolDistance: 170, speed: 90),
    EnemySpec(x: 1410, y: 382, patrolDistance: 210, speed: 95),
    EnemySpec(x: 2210, y: 315, patrolDistance: 220, speed: 105, isFlying: true),
  ],
);

/// Утилита получения уровня по номеру (1..4).
LevelData getLevelDataById(int id) {
  switch (id) {
    case 1:
      return level1Data;
    case 2:
      return level2Data;
    case 3:
      return level3Data;
    case 4:
      return level4Data;
    default:
      return level1Data;
  }
}
