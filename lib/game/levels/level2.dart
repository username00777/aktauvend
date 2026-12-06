import 'package:flutter/material.dart';

import 'level_data.dart';

/// Уровень 2 — Город Актау «Чистый город»:
/// урны, лужи-препятствия, движущиеся платформы и первые патрульные враги.
const LevelData level2Data = LevelData(
  id: 2,
  title: 'Чистый город',
  theme: LevelThemeType.city,
  skyTopColor: Color(0xFF7FD1FF),
  skyBottomColor: Color(0xFFE3F4FF),
  worldWidth: 2550,
  groundY: 420,
  playerSpawn: Offset(70, 350),
  finishX: 2410,
  finishY: 348,
  platforms: [
    PlatformSpec(x: 0, y: 420, width: 500, height: 120, isGround: true),
    PlatformSpec(x: 590, y: 350, width: 130, moveAxisX: 90, moveSpeed: 70),
    PlatformSpec(x: 820, y: 420, width: 480, height: 120, isGround: true),
    PlatformSpec(x: 960, y: 325, width: 150),
    PlatformSpec(x: 1380, y: 340, width: 130, moveAxisY: 65, moveSpeed: 65),
    PlatformSpec(x: 1590, y: 420, width: 440, height: 120, isGround: true),
    PlatformSpec(x: 1740, y: 315, width: 160),
    PlatformSpec(x: 2120, y: 420, width: 430, height: 120, isGround: true),
  ],
  drops: [
    DropSpec(230, 375),
    DropSpec(320, 375),
    DropSpec(640, 295),
    DropSpec(990, 280),
    DropSpec(1050, 280),
    DropSpec(1430, 250),
    DropSpec(1660, 375),
    DropSpec(1790, 270),
    DropSpec(1850, 270),
    DropSpec(2200, 375),
    DropSpec(2280, 375),
  ],
  coins: [
    CoinSpec(670, 295),
    CoinSpec(1020, 280),
    CoinSpec(1820, 270),
    CoinSpec(2240, 330),
  ],
  obstacles: [
    ObstacleSpec(x: 370, y: 382, kind: ObstacleKind.bin, width: 34, height: 38),
    ObstacleSpec(
      x: 1120,
      y: 404,
      kind: ObstacleKind.puddle,
      width: 64,
      height: 16,
    ),
    ObstacleSpec(x: 1930, y: 382, kind: ObstacleKind.bin, width: 34, height: 38),
  ],
  enemies: [
    EnemySpec(x: 870, y: 382, patrolDistance: 170, speed: 75),
    EnemySpec(x: 1640, y: 382, patrolDistance: 180, speed: 85),
  ],
);
