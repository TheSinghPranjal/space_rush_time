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
  bool isInvulnerable = false;
  bool isShielded = false;
  bool isInvisible = false;
  bool isPhasing = false;
  double invulnerableTimer = 0;
  double ghostTrailTimer = 0;

  Ship({required double startX, required double startY})
      : super(
          x: startX,
          y: startY,
          width: GameConfig.shipWidth,
          height: GameConfig.shipHeight,
        );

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
    this.targetX = targetX;
  }

  @override
  void update(double dt) {
    // Smooth horizontal movement
    final diff = targetX - x;
    velocityX = diff * GameConfig.shipSmoothing * dt;
    x += velocityX;

    // Edge buffer
    final halfW = width / 2;
    final minX = GameConfig.shipEdgeBuffer + halfW;
    final maxX = (GameConfig.designWidth - GameConfig.shipEdgeBuffer) - halfW;
    x = x.clamp(minX, maxX);

    // Tilt
    targetTilt = velocityX * 0.003;
    targetTilt = targetTilt.clamp(-GameConfig.shipTiltAngle, GameConfig.shipTiltAngle);
    tiltAngle += (targetTilt - tiltAngle) * GameConfig.shipTiltSmoothing * dt;

    // Idle bob
    idlePhase += GameConfig.shipIdleBobFrequency * dt * 2 * pi;

    // Engine flame
    engineFlamePhase += dt * 12;

    // Invulnerability timer
    if (invulnerableTimer > 0) {
      invulnerableTimer -= dt;
      if (invulnerableTimer <= 0) {
        isInvulnerable = false;
      }
    }

    // Ghost trail for invisibility/phase
    ghostTrailTimer += dt;
  }

  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(tiltAngle);

    // Ghost trail for invisibility
    if (isInvisible || isPhasing) {
      _renderGhostTrail(canvas);
    }

    // Ship body
    final bodyPaint = Paint()..color = isInvisible
        ? GameConfig.colorShip.withValues(alpha: 0.4)
        : GameConfig.colorShip;
    final bodyRect = RRect.fromRectXY(
      Rect.fromLTWH(-width / 2, -height / 2, width, height),
      6, 6,
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    // Ship details - cockpit
    final cockpitPaint = Paint()..color = const Color(0xFF29B6F6).withValues(alpha: 0.8);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, -height * 0.15), width: width * 0.4, height: height * 0.3),
      cockpitPaint,
    );

    // Wing details
    final wingPaint = Paint()..color = GameConfig.colorShipEngine.withValues(alpha: 0.6);
    // Left wing
    canvas.drawPath(
      Path()
        ..moveTo(-width / 2, height * 0.1)
        ..lineTo(-width / 2 - 6, height * 0.35)
        ..lineTo(-width * 0.1, height * 0.2)
        ..close(),
      wingPaint,
    );
    // Right wing
    canvas.drawPath(
      Path()
        ..moveTo(width / 2, height * 0.1)
        ..lineTo(width / 2 + 6, height * 0.35)
        ..lineTo(width * 0.1, height * 0.2)
        ..close(),
      wingPaint,
    );

    // Engine flame
    _renderEngine(canvas);

    // Shield ring
    if (isShielded) {
      _renderShield(canvas);
    }

    // Phase dash transparency effect
    if (isPhasing) {
      _renderPhaseEffect(canvas);
    }

    canvas.restore();
  }

  void _renderEngine(Canvas canvas) {
    final flameH = (10 + sin(engineFlamePhase) * 4) * highSpeedScale;
    final flameW = 8 + sin(engineFlamePhase * 1.3) * 2;

    final outerPaint = Paint()..color = GameConfig.colorShipEngine;
    final innerPaint = Paint()..color = GameConfig.colorShipEngineInner;

    // Outer flame
    final outerPath = Path()
      ..moveTo(-flameW, height / 2 - 4)
      ..quadraticBezierTo(0, height / 2 - 4 + flameH * 1.2, flameW, height / 2 - 4)
      ..close();
    canvas.drawPath(outerPath, outerPaint);

    // Inner flame
    final innerW = flameW * 0.5;
    final innerH = flameH * 0.7;
    final innerPath = Path()
      ..moveTo(-innerW, height / 2 - 4)
      ..quadraticBezierTo(0, height / 2 - 4 + innerH, innerW, height / 2 - 4)
      ..close();
    canvas.drawPath(innerPath, innerPaint);
  }

  void _renderShield(Canvas canvas) {
    final shieldPaint = Paint()
      ..color = GameConfig.colorShield.withValues(alpha: 0.3 + sin(idlePhase * 2) * 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: width + 20, height: height + 20),
      shieldPaint,
    );
  }

  void _renderPhaseEffect(Canvas canvas) {
    final phasePaint = Paint()
      ..color = GameConfig.colorPhaseDash.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: width + 10, height: height + 10),
      phasePaint,
    );
  }

  void _renderGhostTrail(Canvas canvas) {
    for (int i = 3; i >= 1; i--) {
      final alpha = (0.1 * (4 - i)).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = (isPhasing ? GameConfig.colorPhaseDash : GameConfig.colorInvisibility)
            .withValues(alpha: alpha);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(-velocityX * 0.05 * i, i * 3.0),
          width: width,
          height: height,
        ),
        paint,
      );
    }
  }

  /// Returns center position for spawning bullets.
  Offset get bulletSpawnPoint => Offset(x, y - height / 2);

  /// Reset for new game.
  void reset(double startX, double startY) {
    x = startX;
    y = startY;
    targetX = startX;
    velocityX = 0;
    tiltAngle = 0;
    targetTilt = 0;
    idlePhase = 0;
    engineFlamePhase = 0;
    highSpeedScale = 1.0;
    isInvulnerable = false;
    isShielded = false;
    isInvisible = false;
    isPhasing = false;
    invulnerableTimer = 0;
    ghostTrailTimer = 0;
  }
}
