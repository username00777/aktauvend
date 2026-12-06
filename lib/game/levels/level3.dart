import 'package:flutter/material.dart';

import 'level_data.dart';

/// Уровень 3 — Побережье Каспия «Экология Актау»:
/// пляж, платформы над водой и летающие чайки-враги.
const LevelData level3Data = LevelData(
  id: 3,
  title: 'Экология Актау',
  theme: LevelThemeType.sea,
  skyTopColor: Color(0xFF4FC3F7),
  skyBottomColor: Color(0xFFB3E5FC),
  worldWidth: 2700,
  groundY: 420,
  playerSpawn: Offset(70, 350),
  finishX: 2560,
  finishY: 348,
  platforms: [
    PlatformSpec(x: 0, y: 420, width: 420, height: 120, isGround: true),
    // Платформы над Каспийским морем
    PlatformSpec(x: 510, y: 380, width: 150),
    PlatformSpec(x: 740, y: 335, width: 140, moveAxisX: 80, moveSpeed: 75),
    PlatformSpec(x: 990, y: 380, width: 170),
    PlatformSpec(x: 1240, y: 420, width: 360, height: 120, isGround: true),
    PlatformSpec(x: 1690, y: 365, width: 150, moveAxisY: 55, moveSpeed: 70),
    PlatformSpec(x: 1930, y: 325, width: 160),
    PlatformSpec(x: 2170, y: 380, width: 140),
    PlatformSpec(x: 2370, y: 420, width: 330, height: 120, isGround: true),
  ],
  drops: [
    DropSpec(240, 375),
    DropSpec(560, 335),
    DropSpec(610, 335),
    DropSpec(800, 285),
    DropSpec(1050, 335),
    DropSpec(1350, 375),
    DropSpec(1450, 375),
    DropSpec(1740, 290),
    DropSpec(1990, 280),
    DropSpec(2040, 280),
    DropSpec(2230, 335),
    DropSpec(2450, 375),
  ],
  coins: [
    CoinSpec(810, 240),
    CoinSpec(1400, 320),
    CoinSpec(2015, 240),
    CoinSpec(2240, 290),
  ],
  obstacles: [
    ObstacleSpec(x: 330, y: 386, kind: ObstacleKind.spike, width: 36, height: 34),
    ObstacleSpec(
      x: 1490,
      y: 404,
      kind: ObstacleKind.puddle,
      width: 64,
      height: 16,
    ),
  ],
  enemies: [
    EnemySpec(x: 560, y: 255, patrolDistance: 210, speed: 95, isFlying: true),
    EnemySpec(x: 1290, y: 382, patrolDistance: 150, speed: 85),
    EnemySpec(x: 1850, y: 235, patrolDistance: 240, speed: 105, isFlying: true),
  ],
);
