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
  finishY: 344,
  platforms: [
    PlatformSpec(x: 0, y: 420, width: 500, height: 120, isGround: true),
    PlatformSpec(x: 590, y: 355, width: 135, moveAxisX: 85, moveSpeed: 70),
    PlatformSpec(x: 820, y: 420, width: 480, height: 120, isGround: true),
    PlatformSpec(x: 960, y: 325, width: 150),
    // Вертикальный подъёмник (не опускается ниже 420)
    PlatformSpec(x: 1380, y: 345, width: 135, moveAxisY: 40, moveSpeed: 65),
    PlatformSpec(x: 1590, y: 420, width: 440, height: 120, isGround: true),
    PlatformSpec(x: 1740, y: 320, width: 160),
    PlatformSpec(x: 2120, y: 420, width: 430, height: 120, isGround: true),
  ],
  drops: [
    DropSpec(210, 375),
    DropSpec(280, 375),
    DropSpec(640, 300),
    DropSpec(990, 280),
    DropSpec(1050, 280),
    DropSpec(1435, 260),
    DropSpec(1650, 375),
    DropSpec(1790, 275),
    DropSpec(1850, 275),
    DropSpec(2310, 375),
    DropSpec(2360, 375),
  ],
  coins: [
    CoinSpec(675, 300),
    CoinSpec(1020, 280),
    CoinSpec(1820, 275),
    CoinSpec(2335, 325),
  ],
  obstacles: [
    ObstacleSpec(x: 365, y: 382, kind: ObstacleKind.bin, width: 34, height: 38),
    ObstacleSpec(
      x: 1155,
      y: 404,
      kind: ObstacleKind.puddle,
      width: 64,
      height: 16,
    ),
    ObstacleSpec(
      x: 2215,
      y: 382,
      kind: ObstacleKind.bin,
      width: 34,
      height: 38,
    ),
  ],
  enemies: [
    EnemySpec(x: 915, y: 380, patrolDistance: 150, speed: 75),
    EnemySpec(x: 1685, y: 380, patrolDistance: 160, speed: 80),
  ],
);
