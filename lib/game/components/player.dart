import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Игровой персонаж — улыбающаяся голубая капелька (рисуется через Canvas/Path).
/// Реализует физику бега, прыжка (coyote time 0.1 с + буфер прыжка),
/// сжатие/растяжение, покачивание при беге и мигание при неуязвимости.
class DropPlayer extends PositionComponent {
  DropPlayer({
    required Vector2 startPosition,
    this.idleSprite,
    this.jumpSprite,
  }) : super(
          position: startPosition.clone(),
          size: Vector2(44, 52),
        );

  final Sprite? idleSprite;
  final Sprite? jumpSprite;

  static const double moveSpeed = 195.0; // px/с (~180-200 px/с)
  static const double gravity = 1080.0;
  static const double jumpVelocity = -485.0; // перепрыгивает пропасть >= 2.5 ширины героя
  static const double coyoteDuration = 0.10;
  static const double jumpBufferDuration = 0.12;

  Vector2 velocity = Vector2.zero();
  bool isOnGround = false;
  int moveDirection = 0; // -1 влево, 0 стоим, +1 вправо
  bool facingRight = true;

  double _coyoteTimer = 0;
  double _jumpBufferTimer = 0;
  double _invulnerableTimer = 0;
  double _animTime = 0;
  double _scaleX = 1.0;
  double _scaleY = 1.0;

  bool get isInvulnerable => _invulnerableTimer > 0;

  Rect get aabb => Rect.fromLTWH(
        position.x + 4,
        position.y + 4,
        size.x - 8,
        size.y - 4,
      );

  /// Запрос прыжка (с буфером для отзывчивого управления).
  void requestJump() {
    _jumpBufferTimer = jumpBufferDuration;
  }

  /// Запуск краткой неуязвимости после получения урона.
  void triggerInvulnerability() {
    _invulnerableTimer = 1.4;
    velocity.y = -260;
  }

  /// Сброс параметров для рестарта уровня.
  void resetAt(Vector2 spawn) {
    position.setFrom(spawn);
    velocity.setZero();
    isOnGround = false;
    moveDirection = 0;
    _coyoteTimer = 0;
    _jumpBufferTimer = 0;
    _invulnerableTimer = 0;
    _scaleX = 1.0;
    _scaleY = 1.0;
  }

  /// Обновление физики и возврат флага, был ли выполнен прыжок в этом кадре.
  bool stepPhysics(double dt) {
    _animTime += dt;
    if (_invulnerableTimer > 0) {
      _invulnerableTimer = math.max(0, _invulnerableTimer - dt);
    }

    // Coyote time и буфер прыжка
    if (isOnGround) {
      _coyoteTimer = coyoteDuration;
    } else {
      _coyoteTimer = math.max(0, _coyoteTimer - dt);
    }
    if (_jumpBufferTimer > 0) {
      _jumpBufferTimer = math.max(0, _jumpBufferTimer - dt);
    }

    // Горизонтальное движение
    velocity.x = moveDirection * moveSpeed;
    if (moveDirection != 0) {
      facingRight = moveDirection > 0;
    }

    // Проверка выполнения прыжка
    bool jumped = false;
    if (_jumpBufferTimer > 0 && _coyoteTimer > 0) {
      velocity.y = jumpVelocity;
      isOnGround = false;
      _coyoteTimer = 0;
      _jumpBufferTimer = 0;
      _scaleX = 0.82;
      _scaleY = 1.22;
      jumped = true;
    }

    // Гравитация
    velocity.y = math.min(velocity.y + gravity * dt, 760);

    // Плавный возврат масштаба (сжатие/растяжение)
    _scaleX += (1.0 - _scaleX) * math.min(1.0, dt * 10);
    _scaleY += (1.0 - _scaleY) * math.min(1.0, dt * 10);

    return jumped;
  }

  void notifyLanded() {
    if (!isOnGround) {
      _scaleX = 1.18;
      _scaleY = 0.84;
    }
    isOnGround = true;
  }

  @override
  void render(Canvas canvas) {
    // Мигание при неуязвимости
    if (isInvulnerable && ((_invulnerableTimer * 14).floor().isEven)) {
      return;
    }

    canvas.save();

    final bob = (isOnGround && moveDirection != 0)
        ? math.sin(_animTime * 14) * 2.2
        : 0.0;
    final tilt = (isOnGround && moveDirection != 0)
        ? math.sin(_animTime * 14) * 0.07
        : 0.0;

    canvas.translate(size.x / 2, size.y + bob);
    canvas.rotate(tilt);
    canvas.scale(facingRight ? _scaleX : -_scaleX, _scaleY);
    canvas.translate(-size.x / 2, -size.y);

    // Если загружен PNG-спрайт из assets/images/player/, рисуем его
    final activeSprite = (!isOnGround && jumpSprite != null)
        ? jumpSprite
        : idleSprite;
    if (activeSprite != null) {
      activeSprite.render(canvas, size: size);
      canvas.restore();
      return;
    }

    final cx = size.x / 2;

    // Ножки
    final legPaint = Paint()
      ..color = const Color(0xFF0B5ED7)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final legSwing =
        (isOnGround && moveDirection != 0) ? math.sin(_animTime * 14) * 5 : 0.0;
    canvas.drawLine(
      Offset(cx - 7, size.y - 8),
      Offset(cx - 7 - legSwing, size.y - 1),
      legPaint,
    );
    canvas.drawLine(
      Offset(cx + 7, size.y - 8),
      Offset(cx + 7 + legSwing, size.y - 1),
      legPaint,
    );

    // Тело-капля
    final dropPath = Path()
      ..moveTo(cx, 2)
      ..cubicTo(size.x - 1, 20, size.x - 2, size.y - 8, cx, size.y - 7)
      ..cubicTo(2, size.y - 8, 1, 20, cx, 2)
      ..close();

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9BE7FF), Color(0xFF29B6F6), Color(0xFF0288D1)],
      ).createShader(size.toRect());
    canvas.drawPath(dropPath, bodyPaint);

    // Блик
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - 7, 19), width: 5, height: 10),
      Paint()..color = Colors.white.withOpacity(0.55),
    );

    // Глаза и улыбка (смотрят по направлению движения)
    final eyeShift = facingRight ? 3.0 : -3.0;
    final eyePaint = Paint()..color = const Color(0xFF0D2B5C);
    canvas.drawCircle(Offset(cx - 5 + eyeShift, 25), 2.7, eyePaint);
    canvas.drawCircle(Offset(cx + 5 + eyeShift, 25), 2.7, eyePaint);

    final smilePaint = Paint()
      ..color = const Color(0xFF0D2B5C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    final smile = Path()
      ..moveTo(cx - 5 + eyeShift, 32)
      ..quadraticBezierTo(cx + eyeShift, 37, cx + 5 + eyeShift, 32);
    canvas.drawPath(smile, smilePaint);

    canvas.restore();
  }
}
