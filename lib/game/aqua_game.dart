import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'components/cactus.dart';
import 'components/coin.dart';
import 'components/drop.dart';
import 'components/enemy.dart';
import 'components/finish_flag.dart';
import 'components/obstacle.dart';
import 'components/platform.dart';
import 'components/player.dart';
import 'game_audio.dart';
import 'levels/level_data.dart';
import 'levels/level4.dart';

/// Результат сессии игры, возвращаемый в GameScreen.
class GameRunResult {
  const GameRunResult({
    required this.levelId,
    required this.victory,
    required this.score,
    required this.dropsCollected,
    required this.deaths,
  });

  final int levelId;
  final bool victory;
  final int score;
  final int dropsCollected;
  final int deaths;
}

/// 2D-платформер «Путь одной капли» на движке Flame.
class AquaGame extends FlameGame with KeyboardEvents {
  AquaGame({
    required this.levelId,
    required this.audio,
    required this.onGameFinished,
  }) : levelData = getLevelDataById(levelId);

  final int levelId;
  final LevelData levelData;
  final GameAudio audio;
  final void Function(GameRunResult result) onGameFinished;

  // Реактивные нотификаторы для HUD
  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> dropsNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> livesNotifier = ValueNotifier<int>(3);
  final ValueNotifier<int> keysNotifier = ValueNotifier<int>(0);
  final ValueNotifier<String?> bannerMessageNotifier = ValueNotifier<String?>(null);

  late DropPlayer _player;
  late FinishFlagComponent _finishFlag;
  final List<GamePlatform> _platforms = [];
  final List<WaterDropItem> _drops = [];
  final List<GameCoinItem> _coins = [];
  final List<CactusComponent> _cacti = [];
  final List<ObstacleComponent> _obstacles = [];
  final List<PatrolEnemy> _enemies = [];

  static const double worldHeight = 540.0;

  double _cameraX = 0;
  int _deaths = 0;
  bool _finished = false;
  bool _leftPressed = false;
  bool _rightPressed = false;
  double _bannerTimer = 0;
  GamePlatform? _standingPlatform;
  late Vector2 _lastSafeCheckpoint;

  // Загруженные спрайты из assets/images/ (с безопасным fallback на null)
  Sprite? _bgSprite;
  Sprite? _playerIdleSprite;
  Sprite? _playerJumpSprite;
  Sprite? _tileSprite;
  Sprite? _dropSprite;
  Sprite? _keyDropSprite;
  Sprite? _coinSprite;
  Sprite? _cactusSprite;
  Sprite? _binSprite;
  Sprite? _spikesSprite;
  Sprite? _slimeSprite;
  Sprite? _seagullSprite;
  Sprite? _finishSprite;

  Future<Sprite?> _tryLoadSprite(String relativePath) async {
    try {
      final image = await images.load(relativePath);
      return Sprite(image);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final bgPath = switch (levelData.theme) {
      LevelThemeType.desert => 'backgrounds/bg_level1_desert.png',
      LevelThemeType.city => 'backgrounds/bg_level2_city.png',
      LevelThemeType.sea => 'backgrounds/bg_level3_sea.png',
      LevelThemeType.station => 'backgrounds/bg_level4_station.png',
    };
    final tilePath = switch (levelData.theme) {
      LevelThemeType.desert => 'tiles/tile_desert.png',
      LevelThemeType.city => 'tiles/tile_city.png',
      LevelThemeType.sea => 'tiles/tile_sea.png',
      LevelThemeType.station => 'tiles/tile_station.png',
    };

    _bgSprite = await _tryLoadSprite(bgPath);
    _tileSprite = await _tryLoadSprite(tilePath);
    _playerIdleSprite = await _tryLoadSprite('player/player_idle.png');
    _playerJumpSprite = await _tryLoadSprite('player/player_jump.png');
    _dropSprite = await _tryLoadSprite('objects/drop.png');
    _keyDropSprite = await _tryLoadSprite('objects/key_drop.png');
    _coinSprite = await _tryLoadSprite('objects/coin.png');
    _cactusSprite = await _tryLoadSprite('objects/cactus.png');
    _binSprite = await _tryLoadSprite('objects/obstacle_bin.png');
    _spikesSprite = await _tryLoadSprite('objects/obstacle_spikes.png');
    _slimeSprite = await _tryLoadSprite('objects/enemy_slime.png');
    _seagullSprite = await _tryLoadSprite('objects/enemy_seagull.png');
    _finishSprite = await _tryLoadSprite('objects/finish_flag.png');

    _buildLevel();
  }

  void _buildLevel() {
    world.removeAll(world.children.toList());
    _platforms.clear();
    _drops.clear();
    _coins.clear();
    _cacti.clear();
    _obstacles.clear();
    _enemies.clear();

    scoreNotifier.value = 0;
    dropsNotifier.value = 0;
    livesNotifier.value = 3;
    keysNotifier.value = 0;
    bannerMessageNotifier.value = null;
    _deaths = 0;
    _finished = false;
    _cameraX = 0;
    _standingPlatform = null;
    _lastSafeCheckpoint = Vector2(
      levelData.playerSpawn.dx,
      levelData.playerSpawn.dy,
    );

    // 1. Подсказки обучения (уровень 1 и 4)
    for (final hint in levelData.hints) {
      world.add(
        TextComponent(
          text: hint.text,
          position: Vector2(hint.x, hint.y),
          textRenderer: TextPaint(
            style: const TextStyle(
              color: Color(0xFF0D2B5C),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }

    // 2. Платформы
    for (final spec in levelData.platforms) {
      final plat = GamePlatform(
        spec: spec,
        theme: levelData.theme,
        tileSprite: _tileSprite,
      );
      _platforms.add(plat);
      world.add(plat);
    }

    // 3. Капли и ключи-капли
    for (final spec in levelData.drops) {
      final drop = WaterDropItem(
        position: Vector2(spec.x, spec.y),
        isKey: spec.isKey,
        sprite: spec.isKey ? _keyDropSprite : _dropSprite,
      );
      _drops.add(drop);
      world.add(drop);
    }

    // 4. Игровые монеты
    for (final spec in levelData.coins) {
      final coin = GameCoinItem(
        position: Vector2(spec.x, spec.y),
        sprite: _coinSprite,
      );
      _coins.add(coin);
      world.add(coin);
    }

    // 5. Препятствия (кактусы / шипы / урны / лужи)
    for (final spec in levelData.obstacles) {
      if (spec.kind == ObstacleKind.cactus) {
        final cactus = CactusComponent(
          position: Vector2(spec.x, spec.y),
          sprite: _cactusSprite,
        );
        _cacti.add(cactus);
        world.add(cactus);
      } else {
        final obsSprite = switch (spec.kind) {
          ObstacleKind.bin => _binSprite,
          ObstacleKind.spike => _spikesSprite,
          _ => null,
        };
        final obs = ObstacleComponent(spec: spec, sprite: obsSprite);
        _obstacles.add(obs);
        world.add(obs);
      }
    }

    // 6. Враги
    for (final spec in levelData.enemies) {
      final enemy = PatrolEnemy(
        spec: spec,
        sprite: spec.isFlying ? _seagullSprite : _slimeSprite,
      );
      _enemies.add(enemy);
      world.add(enemy);
    }

    // 7. Финиш / шлюз
    _finishFlag = FinishFlagComponent(
      position: Vector2(levelData.finishX, levelData.finishY),
      isLocked: levelData.requiredKeys > 0,
      sprite: _finishSprite,
    );
    world.add(_finishFlag);

    // 8. Игрок
    _player = DropPlayer(
      startPosition: Vector2(
        levelData.playerSpawn.dx,
        levelData.playerSpawn.dy,
      ),
      idleSprite: _playerIdleSprite,
      jumpSprite: _playerJumpSprite,
    );
    world.add(_player);

    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();
  }

  /// Сброс всех зажатых направлений (вызывается при открытии паузы).
  void clearInputs() {
    _leftPressed = false;
    _rightPressed = false;
    _player.moveDirection = 0;
  }

  /// Перезапуск текущего уровня.
  void restartLevel() {
    clearInputs();
    resumeEngine();
    _buildLevel();
  }

  // Управление с экранных кнопок
  void setLeftPressed(bool value) {
    _leftPressed = value;
    _syncDirection();
  }

  void setRightPressed(bool value) {
    _rightPressed = value;
    _syncDirection();
  }

  void triggerJump() {
    if (_finished || paused) return;
    _player.requestJump();
  }

  void _syncDirection() {
    if (_leftPressed && !_rightPressed) {
      _player.moveDirection = -1;
    } else if (_rightPressed && !_leftPressed) {
      _player.moveDirection = 1;
    } else {
      _player.moveDirection = 0;
    }
  }

  // Поддержка клавиатуры (стрелки / A-D / пробел) для отладки на эмуляторе
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    _leftPressed = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);
    _rightPressed = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);
    _syncDirection();

    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.space ||
            event.logicalKey == LogicalKeyboardKey.arrowUp ||
            event.logicalKey == LogicalKeyboardKey.keyW)) {
      triggerJump();
    }
    return KeyEventResult.handled;
  }

  @override
  void render(Canvas canvas) {
    // 3-слойный параллакс-фон (небо, дальний силуэт, ближние детали)
    _renderParallaxBackground(canvas);
    super.render(canvas);
  }

  void _renderParallaxBackground(Canvas canvas) {
    final screenW = size.x;
    final screenH = size.y;
    if (screenW <= 0 || screenH <= 0) return;

    // Если загружен растровый фон уровня из assets/images/backgrounds/, рисуем с параллаксом
    if (_bgSprite != null) {
      final imgAspect =
          _bgSprite!.srcSize.x / math.max(1.0, _bgSprite!.srcSize.y);
      final drawH = screenH;
      final drawW = math.max(screenW, drawH * imgAspect);
      final parallaxX = -(_cameraX * 0.25) % drawW;
      _bgSprite!.render(
        canvas,
        position: Vector2(parallaxX, 0),
        size: Vector2(drawW, drawH),
      );
      _bgSprite!.render(
        canvas,
        position: Vector2(parallaxX + drawW, 0),
        size: Vector2(drawW, drawH),
      );
      return;
    }

    // Слой 1: градиент неба (fallback)
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [levelData.skyTopColor, levelData.skyBottomColor],
      ).createShader(Rect.fromLTWH(0, 0, screenW, screenH));
    canvas.drawRect(Rect.fromLTWH(0, 0, screenW, screenH), skyPaint);

    // Слой 2: облака (медленный параллакс 0.15x)
    final cloudOffset = -(_cameraX * 0.15) % 280;
    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.75);
    for (double x = cloudOffset - 280; x < screenW + 280; x += 280) {
      canvas.drawOval(Rect.fromLTWH(x + 30, 56, 86, 30), cloudPaint);
      canvas.drawOval(Rect.fromLTWH(x + 56, 42, 60, 32), cloudPaint);
      canvas.drawOval(Rect.fromLTWH(x + 170, 92, 74, 24), cloudPaint);
    }

    // Слой 3: тематический силуэт (0.35x)
    final midOffset = -(_cameraX * 0.35) % 320;
    switch (levelData.theme) {
      case LevelThemeType.desert:
        final dunePaint = Paint()..color = const Color(0xFFEBC176).withOpacity(0.55);
        for (double x = midOffset - 320; x < screenW + 320; x += 320) {
          final path = Path()
            ..moveTo(x, screenH)
            ..quadraticBezierTo(x + 160, screenH - 190, x + 320, screenH)
            ..close();
          canvas.drawPath(path, dunePaint);
        }
        break;
      case LevelThemeType.city:
        final bldPaint = Paint()..color = const Color(0xFF90CAF9).withOpacity(0.45);
        for (double x = midOffset - 320; x < screenW + 320; x += 160) {
          canvas.drawRect(Rect.fromLTWH(x + 10, screenH - 220, 54, 220), bldPaint);
          canvas.drawRect(Rect.fromLTWH(x + 76, screenH - 170, 68, 170), bldPaint);
        }
        break;
      case LevelThemeType.sea:
        final seaPaint = Paint()..color = const Color(0xFF0288D1).withOpacity(0.38);
        canvas.drawRect(
          Rect.fromLTWH(0, screenH - 125, screenW, 125),
          seaPaint,
        );
        break;
      case LevelThemeType.station:
        final pipePaint = Paint()..color = const Color(0xFF1565C0).withOpacity(0.28);
        for (double x = midOffset - 320; x < screenW + 320; x += 220) {
          canvas.drawRect(Rect.fromLTWH(x + 30, 110, 26, screenH), pipePaint);
          canvas.drawCircle(Offset(x + 130, 180), 42, pipePaint);
        }
        break;
    }
  }

  @override
  void update(double dt) {
    final safeDt = math.min(dt, 0.05);
    super.update(safeDt);

    if (_bannerTimer > 0) {
      _bannerTimer -= safeDt;
      if (_bannerTimer <= 0) {
        bannerMessageNotifier.value = null;
      }
    }

    if (_finished) return;

    // 0. Если в прошлом кадре игрок стоял на движущейся платформе — переносим вместе с ней
    if (_player.isOnGround && _standingPlatform != null) {
      _player.position += _standingPlatform!.lastDelta;
    }

    // 1. Шаг физики игрока
    final jumped = _player.stepPhysics(safeDt);
    if (jumped) {
      _standingPlatform = null;
      audio.playJump();
    }

    // 2. Движение по X + коллизии только с боковыми стенками земли
    _player.position.x += _player.velocity.x * safeDt;
    _player.position.x =
        _player.position.x.clamp(0, levelData.worldWidth - _player.size.x);

    for (final plat in _platforms) {
      if (!plat.spec.isGround) continue;
      final pRect = _player.aabb;
      if (pRect.overlaps(plat.aabb) && pRect.bottom > plat.aabb.top + 10) {
        if (_player.velocity.x > 0) {
          _player.position.x = plat.aabb.left - (_player.size.x - 7);
        } else if (_player.velocity.x < 0) {
          _player.position.x = plat.aabb.right - 7;
        }
      }
    }

    // 3. Движение по Y + AABB-коллизии с платформами (парящие работают как one-way)
    final prevBottom = _player.position.y + _player.size.y;
    _player.position.y += _player.velocity.y * safeDt;
    bool landedThisFrame = false;
    GamePlatform? newStandingPlatform;

    for (final plat in _platforms) {
      if (_player.aabb.overlaps(plat.aabb)) {
        final tolerance = 20.0 + plat.lastDelta.y.abs();
        if (_player.velocity.y >= 0 && prevBottom <= plat.aabb.top + tolerance) {
          _player.position.y = plat.aabb.top - _player.size.y;
          _player.velocity.y = 0;
          _player.notifyLanded();
          landedThisFrame = true;
          newStandingPlatform = plat;

          // Обновляем безопасный чекпоинт на неподвижной земле вдали от обрыва
          if (plat.spec.isGround &&
              _player.position.x >= plat.aabb.left + 28 &&
              _player.position.x + _player.size.x <= plat.aabb.right - 28) {
            _lastSafeCheckpoint = Vector2(
              _player.position.x,
              plat.aabb.top - _player.size.y - 4,
            );
          }
        }
      }
    }
    _standingPlatform = newStandingPlatform;
    if (!landedThisFrame) {
      _player.isOnGround = false;
    }

    // 4. Падение в пропасть = потеря жизни / поражение
    if (_player.position.y > levelData.groundY + 190) {
      _handlePitFall();
      return;
    }

    // 5. Сбор капель и ключей-капель
    final playerRect = _player.aabb;
    for (final drop in _drops) {
      if (drop.collected) continue;
      if (playerRect.overlaps(drop.aabb)) {
        drop.collected = true;
        drop.removeFromParent();
        dropsNotifier.value += 1;
        scoreNotifier.value += drop.isKey ? 50 : 10;
        audio.playCollectDrop();
        world.add(
          CollectSparkEffect(
            origin: drop.position + drop.size / 2,
            color: drop.isKey
                ? const Color(0xFFFFC83D)
                : const Color(0xFF29B6F6),
          ),
        );
        if (drop.isKey) {
          keysNotifier.value += 1;
          if (keysNotifier.value >= levelData.requiredKeys) {
            _finishFlag.isLocked = false;
            _showBanner('Шлюз открыт! Беги к финишу!');
          } else {
            _showBanner(
              'Ключ-капля ${keysNotifier.value}/${levelData.requiredKeys}',
            );
          }
        }
      }
    }

    // 6. Сбор игровых монет (+25 очков)
    for (final coin in _coins) {
      if (coin.collected) continue;
      if (playerRect.overlaps(coin.aabb)) {
        coin.collected = true;
        coin.removeFromParent();
        scoreNotifier.value += 25;
        audio.playCollectCoin();
        world.add(
          CollectSparkEffect(
            origin: coin.position + coin.size / 2,
            color: const Color(0xFFFFC83D),
          ),
        );
      }
    }

    // 7. Столкновения с препятствиями и врагами
    if (!_player.isInvulnerable) {
      bool hitHazard = false;
      for (final c in _cacti) {
        if (playerRect.overlaps(c.aabb)) {
          hitHazard = true;
          break;
        }
      }
      if (!hitHazard) {
        for (final o in _obstacles) {
          if (playerRect.overlaps(o.aabb)) {
            hitHazard = true;
            break;
          }
        }
      }
      if (!hitHazard) {
        for (final e in _enemies) {
          if (playerRect.overlaps(e.aabb)) {
            hitHazard = true;
            break;
          }
        }
      }
      if (hitHazard) {
        _takeDamage();
      }
    }

    // 8. Проверка финиша
    if (playerRect.overlaps(_finishFlag.aabb)) {
      if (_finishFlag.isLocked) {
        _showBanner(
          'Нужно собрать все ${levelData.requiredKeys} ключа-капли!',
        );
      } else {
        _handleVictory();
      }
    }

    // 9. Авто-зум под высоту экрана и плавное горизонтальное следование камеры
    final zoom = (size.y > 0 ? size.y / worldHeight : 1.0).clamp(0.45, 2.5);
    camera.viewfinder.zoom = zoom;
    final viewW = size.x > 0 ? size.x / zoom : 800.0;
    final targetCamX = (_player.position.x - viewW * 0.35)
        .clamp(0.0, math.max(0.0, levelData.worldWidth - viewW));
    _cameraX += (targetCamX - _cameraX) * math.min(1.0, safeDt * 7.5);
    camera.viewfinder.position = Vector2(_cameraX, 0);
  }

  void _showBanner(String text) {
    bannerMessageNotifier.value = text;
    _bannerTimer = 2.0;
  }

  void _takeDamage() {
    _deaths += 1;
    livesNotifier.value = math.max(0, livesNotifier.value - 1);
    audio.playHurt();

    if (livesNotifier.value <= 0) {
      _finishRun(victory: false);
    } else {
      _player.triggerInvulnerability();
    }
  }

  void _handlePitFall() {
    _deaths += 1;
    livesNotifier.value = math.max(0, livesNotifier.value - 1);
    audio.playHurt();

    if (livesNotifier.value <= 0) {
      _finishRun(victory: false);
    } else {
      _standingPlatform = null;
      _player.resetAt(_lastSafeCheckpoint);
      _syncDirection();
      _player.triggerInvulnerability();
    }
  }

  void _handleVictory() {
    scoreNotifier.value += 100;
    audio.playVictory();
    // Конфетти из капель на финише
    world.add(
      CollectSparkEffect(
        origin: _finishFlag.position + _finishFlag.size / 2,
        color: const Color(0xFF2ECC71),
      ),
    );
    _finishRun(victory: true);
  }

  void _finishRun({required bool victory}) {
    if (_finished) return;
    _finished = true;
    pauseEngine();
    onGameFinished(
      GameRunResult(
        levelId: levelId,
        victory: victory,
        score: scoreNotifier.value,
        dropsCollected: dropsNotifier.value,
        deaths: _deaths,
      ),
    );
  }

  @override
  void onRemove() {
    scoreNotifier.dispose();
    dropsNotifier.dispose();
    livesNotifier.dispose();
    keysNotifier.dispose();
    bannerMessageNotifier.dispose();
    super.onRemove();
  }
}
