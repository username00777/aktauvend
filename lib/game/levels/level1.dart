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
  finishY: 344,
  hints: [
    WorldHintSpec(110, 290, 'Двигайся влево / вправо'),
    WorldHintSpec(470, 275, 'Прыгай!'),
    WorldHintSpec(900, 220, 'Собирай капли'),
  ],
  platforms: [
    // Стартовая земля
    PlatformSpec(x: 0, y: 420, width: 520, height: 120, isGround: true),
    // Пропасть №1 (95 px)
    PlatformSpec(x: 615, y: 420, width: 460, height: 120, isGround: true),
    // Парящие платформы
    PlatformSpec(x: 750, y: 335, width: 140),
    PlatformSpec(x: 930, y: 270, width: 140),
    // Пропасть №2 (100 px)
    PlatformSpec(x: 1175, y: 420, width: 440, height: 120, isGround: true),
    PlatformSpec(x: 1295, y: 330, width: 150),
    // Пропасть №3 (95 px)
    PlatformSpec(x: 1710, y: 420, width: 540, height: 120, isGround: true),
    PlatformSpec(x: 1900, y: 330, width: 140),
  ],
  drops: [
    DropSpec(230, 375),
    DropSpec(295, 375),
    DropSpec(555, 320),
    DropSpec(790, 290),
    DropSpec(840, 290),
    DropSpec(975, 225),
    DropSpec(1245, 375),
    DropSpec(1345, 285),
    DropSpec(1545, 375),
    DropSpec(1940, 285),
    DropSpec(2040, 375),
  ],
  coins: [
    CoinSpec(1015, 225),
    CoinSpec(1395, 285),
    CoinSpec(1985, 285),
  ],
  obstacles: [
    ObstacleSpec(
      x: 380,
      y: 372,
      kind: ObstacleKind.cactus,
      width: 36,
      height: 48,
    ),
    ObstacleSpec(
      x: 1475,
      y: 372,
      kind: ObstacleKind.cactus,
      width: 36,
      height: 48,
    ),
    ObstacleSpec(
      x: 1805,
      y: 372,
      kind: ObstacleKind.cactus,
      width: 36,
      height: 48,
    ),
  ],
  enemies: [],
);
