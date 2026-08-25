import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import 'base_entity.dart';

class Ship extends BaseEntity {
  double targetX = 0;
  double velocityX = 0;
  double tiltAngle = 0;
  double targetTilt = 0;
  double idlePhase = 0;
  double engineFlamePhase = 0;
  double highSpeedScale = 1.0;
  double moveSmoothingScale = 1.0;
  double screenWidth = GameConfig.designWidth;
  bool isInvulnerable = false;
  bool isShielded = false;
  bool isInvisible = false;
  bool isPhasing = false;
  bool isMagnet = false;
  bool highContrast = false;
  double invulnerableTimer = 0;
  double ghostTrailTimer = 0;
  double recoil = 0;
  int primaryPointer = -1;

  /// Collision Y is constant; visual bob is render-only.
  double get visualBob =>
      sin(idlePhase) * GameConfig.shipIdleBobAmplitude;

  Ship({required double startX, required double startY, double? screenW})
      : super(
          x: startX,
          y: startY,
          width: GameConfig.shipWidth,
          height: GameConfig.shipHeight,
        ) {
    targetX = startX;
    screenWidth = screenW ?? GameConfig.designWidth;
  }

  Rect get safeHitbox {
    final s = GameConfig.shipHitboxShrink;
    return Rect.fromLTWH(
      x - width / 2 + s,
      y - height / 2 + s,
      width - s * 2,
      height - s * 2,
    );
  }

  void moveTo(double targetX) {
    this.targetX = targetX.clamp(_minX, _maxX);
  }

  double get _minX => GameConfig.shipEdgeBuffer + width / 2;
  double get _maxX => screenWidth - GameConfig.shipEdgeBuffer - width / 2;

  @override
  void update(double dt) {
    final smoothing = GameConfig.shipSmoothing * moveSmoothingScale;
    final diff = targetX - x;
    var step = diff * smoothing * dt;
    final maxStep = GameConfig.shipMaxHorizontalSpeed * dt;
    if (step.abs() > maxStep) step = maxStep * step.sign;
    x += step;
    velocityX = step / (dt <= 0 ? 1 : dt);
    x = x.clamp(_minX, _maxX);

    targetTilt = (velocityX * 0.0025).clamp(
      -GameConfig.shipTiltAngle,
      GameConfig.shipTiltAngle,
    );
    tiltAngle += (targetTilt - tiltAngle) * GameConfig.shipTiltSmoothing * dt;

    idlePhase += GameConfig.shipIdleBobFrequency * dt * 2 * pi;
    engineFlamePhase += dt * 12;
    if (recoil > 0) recoil = (recoil - dt * 8).clamp(0.0, 1.0);

    if (invulnerableTimer > 0) {
      invulnerableTimer -= dt;
      if (invulnerableTimer <= 0) isInvulnerable = false;
    }
    ghostTrailTimer += dt;
  }

  void kickRecoil() {
    recoil = 1.0;
  }

  @override
  void render(Canvas canvas) {
    // Intentionally empty — SpaceGame calls renderAt.
  }

  void renderAt(Canvas canvas, {double alpha = 1}) {
    canvas.save();
    canvas.translate(x, y + visualBob + recoil * 3);
    canvas.rotate(tiltAngle);

    if (isInvisible || isPhasing) _renderGhostTrail(canvas);

    if (isMagnet) {
      final mag = Paint()
        ..color = GameConfig.colorMagnet.withValues(alpha: 0.12 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(Offset.zero, 28 + sin(idlePhase * 2) * 3, mag);
    }

    final bodyAlpha = (isInvisible || isPhasing ? 0.42 : 1.0) * alpha;
    final bodyPaint = Paint()..color = GameConfig.colorShip.withValues(alpha: bodyAlpha);
    final bodyRect = RRect.fromRectXY(
      Rect.fromLTWH(-width / 2, -height / 2, width, height),
      7,
      7,
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    if (highContrast) {
      final outline = Paint()
        ..color = Colors.white.withValues(alpha: 0.85 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.drawRRect(bodyRect, outline);
    }

    final cockpitPaint = Paint()
      ..color = const Color(0xFF29B6F6).withValues(alpha: 0.85 * bodyAlpha);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -height * 0.15),
        width: width * 0.42,
        height: height * 0.3,
      ),
      cockpitPaint,
    );

    final wingPaint = Paint()
      ..color = GameConfig.colorShipEngine.withValues(alpha: 0.7 * bodyAlpha);
    canvas.drawPath(
      Path()
        ..moveTo(-width / 2, height * 0.1)
        ..lineTo(-width / 2 - 7, height * 0.38)
        ..lineTo(-width * 0.1, height * 0.2)
        ..close(),
      wingPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(width / 2, height * 0.1)
        ..lineTo(width / 2 + 7, height * 0.38)
        ..lineTo(width * 0.1, height * 0.2)
        ..close(),
      wingPaint,
    );

    _renderEngine(canvas, bodyAlpha);

    if (isShielded) _renderShield(canvas, alpha);
    if (isPhasing) _renderPhaseEffect(canvas, alpha);
    if (isInvisible) _renderInvisWaves(canvas, alpha);

    canvas.restore();
  }

  void _renderEngine(Canvas canvas, double alpha) {
    final flameH = (11 + sin(engineFlamePhase) * 4) * highSpeedScale;
    final flameW = 8.5 + sin(engineFlamePhase * 1.3) * 2;
    final outerPaint = Paint()
      ..color = GameConfig.colorShipEngine.withValues(alpha: alpha);
    final innerPaint = Paint()
      ..color = GameConfig.colorShipEngineInner.withValues(alpha: alpha);

    canvas.drawPath(
      Path()
        ..moveTo(-flameW, height / 2 - 4)
        ..quadraticBezierTo(
          0,
          height / 2 - 4 + flameH * 1.25,
          flameW,
          height / 2 - 4,
        )
        ..close(),
      outerPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-flameW * 0.5, height / 2 - 4)
        ..quadraticBezierTo(
          0,
          height / 2 - 4 + flameH * 0.75,
          flameW * 0.5,
          height / 2 - 4,
        )
        ..close(),
      innerPaint,
    );
  }

  void _renderShield(Canvas canvas, double alpha) {
    final pulse = 0.28 + sin(idlePhase * 2) * 0.1;
    final shieldPaint = Paint()
      ..color = GameConfig.colorShield.withValues(alpha: pulse * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: width + 22, height: height + 22),
      shieldPaint,
    );
    final fill = Paint()
      ..color = GameConfig.colorShield.withValues(alpha: 0.08 * alpha);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: width + 18, height: height + 18),
      fill,
    );
  }

  void _renderPhaseEffect(Canvas canvas, double alpha) {
    final phasePaint = Paint()
      ..color = GameConfig.colorPhaseDash.withValues(alpha: 0.16 * alpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRRect(
      RRect.fromRectXY(
        Rect.fromCenter(center: Offset.zero, width: width + 12, height: height + 12),
        8,
        8,
      ),
      phasePaint,
    );
  }

  void _renderInvisWaves(Canvas canvas, double alpha) {
    final p = Paint()
      ..color = GameConfig.colorInvisibility.withValues(alpha: 0.18 * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final r = 18 + (ghostTrailTimer * 40) % 16;
    canvas.drawCircle(Offset.zero, r, p);
  }

  void _renderGhostTrail(Canvas canvas) {
    for (int i = 3; i >= 1; i--) {
      final a = 0.08 * (4 - i);
      final paint = Paint()
        ..color = (isPhasing ? GameConfig.colorPhaseDash : GameConfig.colorInvisibility)
            .withValues(alpha: a);
      canvas.drawRRect(
        RRect.fromRectXY(
          Rect.fromCenter(
            center: Offset(-velocityX * 0.012 * i, i * 3.0),
            width: width,
            height: height,
          ),
          6,
          6,
        ),
        paint,
      );
    }
  }

  Offset get bulletSpawnPoint => Offset(x, y - height / 2);

  void reset(double startX, double startY, {double? screenW}) {
    if (screenW != null) screenWidth = screenW;
    x = startX;
    y = startY;
    targetX = startX;
    velocityX = 0;
    tiltAngle = 0;
    targetTilt = 0;
    idlePhase = 0;
    engineFlamePhase = 0;
    highSpeedScale = 1.0;
    moveSmoothingScale = 1.0;
    isInvulnerable = false;
    isShielded = false;
    isInvisible = false;
    isPhasing = false;
    isMagnet = false;
    invulnerableTimer = 0;
    ghostTrailTimer = 0;
    recoil = 0;
    primaryPointer = -1;
  }
}
