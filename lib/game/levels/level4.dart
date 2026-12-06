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
  finishY: 344,
  requiredKeys: 3,
  hints: [
    WorldHintSpec(110, 290, 'Собери 3 ключа-капли'),
  ],
  platforms: [
    PlatformSpec(x: 0, y: 420, width: 460, height: 120, isGround: true),
    // Верхний ярус для ключа №1
    PlatformSpec(x: 300, y: 325, width: 150),
    PlatformSpec(x: 500, y: 245, width: 145),
    PlatformSpec(x: 555, y: 420, width: 445, height: 120, isGround: true),
    // Движущийся мост к ключу №2
    PlatformSpec(x: 1090, y: 350, width: 145, moveAxisX: 90, moveSpeed: 80),
    PlatformSpec(x: 1330, y: 270, width: 155),
    PlatformSpec(x: 1340, y: 420, width: 480, height: 120, isGround: true),
    // Подъёмник к ключу №3 (не опускается ниже 420)
    PlatformSpec(x: 1905, y: 340, width: 145, moveAxisY: 45, moveSpeed: 70),
    PlatformSpec(x: 2140, y: 260, width: 165),
    PlatformSpec(x: 2140, y: 420, width: 710, height: 120, isGround: true),
  ],
  drops: [
    DropSpec(215, 375),
    // Ключ-капля №1
    DropSpec(560, 198, isKey: true),
    DropSpec(680, 375),
    DropSpec(760, 375),
    // Ключ-капля №2
    DropSpec(1395, 222, isKey: true),
    DropSpec(1510, 375),
    DropSpec(1590, 375),
    // Ключ-капля №3
    DropSpec(2210, 212, isKey: true),
    DropSpec(2300, 375),
    DropSpec(2485, 375),
    DropSpec(2565, 375),
  ],
  coins: [
    CoinSpec(365, 280),
    CoinSpec(1145, 295),
    CoinSpec(1965, 250),
    CoinSpec(2525, 330),
  ],
  obstacles: [
    ObstacleSpec(
      x: 865,
      y: 386,
      kind: ObstacleKind.spike,
      width: 36,
      height: 34,
    ),
    ObstacleSpec(
      x: 1660,
      y: 404,
      kind: ObstacleKind.puddle,
      width: 64,
      height: 16,
    ),
    ObstacleSpec(
      x: 2380,
      y: 386,
      kind: ObstacleKind.spike,
      width: 36,
      height: 34,
    ),
  ],
  enemies: [
    EnemySpec(x: 650, y: 380, patrolDistance: 130, speed: 85),
    EnemySpec(x: 1435, y: 380, patrolDistance: 145, speed: 90),
    EnemySpec(x: 1880, y: 205, patrolDistance: 210, speed: 100, isFlying: true),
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
