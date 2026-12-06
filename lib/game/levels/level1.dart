import 'package:flutter/material.dart';

import 'level_data.dart';

/// Уровень 1 — Пустыня «Вода — жизнь» (обучение, без врагов, длина ~3 экрана).
const LevelData level1Data = LevelData(
  id: 1,
  title: 'Вода — жизнь',
  theme: LevelThemeType.desert,
  skyTopColor: Color(0xFF9BE7FF),
  skyBottomColor: Color(0xFFFFF1C1),
  worldWidth: 2250,
  groundY: 420,
  playerSpawn: Offset(70, 350),
  finishX: 2110,
  finishY: 348,
  hints: [
    WorldHintSpec(110, 290, 'Двигайся ◀ ▶'),
    WorldHintSpec(470, 275, 'Прыгай!'),
    WorldHintSpec(900, 250, 'Собирай капли 💧'),
  ],
  platforms: [
    // Стартовая земля
    PlatformSpec(x: 0, y: 420, width: 520, height: 120, isGround: true),
    // Пропасть №1 (~95 px)
    PlatformSpec(x: 615, y: 420, width: 460, height: 120, isGround: true),
    // Парящие платформы
    PlatformSpec(x: 760, y: 330, width: 140),
    PlatformSpec(x: 940, y: 270, width: 140),
    // Пропасть №2 (~100 px)
    PlatformSpec(x: 1175, y: 420, width: 440, height: 120, isGround: true),
    PlatformSpec(x: 1320, y: 325, width: 150),
    // Пропасть №3 (~95 px)
    PlatformSpec(x: 1710, y: 420, width: 540, height: 120, isGround: true),
    PlatformSpec(x: 1840, y: 330, width: 130),
  ],
  drops: [
    DropSpec(260, 375),
    DropSpec(330, 375),
    DropSpec(560, 320),
    DropSpec(800, 285),
    DropSpec(850, 285),
    DropSpec(990, 225),
    DropSpec(1260, 375),
    DropSpec(1380, 280),
    DropSpec(1510, 375),
    DropSpec(1890, 285),
    DropSpec(1990, 375),
  ],
  coins: [
    CoinSpec(1015, 225),
    CoinSpec(1425, 280),
    CoinSpec(1920, 285),
  ],
  obstacles: [
    ObstacleSpec(x: 410, y: 376, kind: ObstacleKind.cactus),
    ObstacleSpec(x: 1460, y: 376, kind: ObstacleKind.cactus),
    ObstacleSpec(x: 1785, y: 376, kind: ObstacleKind.cactus),
  ],
  enemies: [],
);
