import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import 'base_entity.dart';

enum CoinState { idle, collecting, collected, spawning }

class Coin extends BaseEntity with WorldMover, Poolable {
  double bobPhase;
  double sparklePhase;
  double glowIntensity;
  CoinState state;
  double collectTimer;
  double collectSpeed;
  Offset collectTarget;
  double scale;
  int points;

  Coin({
    double x = 0,
    double y = 0,
    this.bobPhase = 0,
    this.sparklePhase = 0,
    this.glowIntensity = 0.5,
    this.state = CoinState.idle,
    this.collectTimer = 0,
    this.collectSpeed = 0,
    this.collectTarget = Offset.zero,
    this.scale = 1.0,
    this.points = 1,
  }) : super(
          x: x,
          y: y,
          width: GameConfig.coinRadius * 2,
          height: GameConfig.coinRadius * 2,
        );

  @override
  void update(double dt) {
    if (state == CoinState.spawning) {
      scale += dt * 6;
      if (scale >= 1.0) {
        scale = 1.0;
        state = CoinState.idle;
      }
    } else if (state == CoinState.collecting) {
      collectTimer += dt;
      final dx = collectTarget.dx - x;
      final dy = collectTarget.dy - y;
      final dist = sqrt(dx * dx + dy * dy);
      if (dist > 2) {
        x += (dx / dist) * collectSpeed * dt;
        y += (dy / dist) * collectSpeed * dt;
        scale = (1.0 - collectTimer * 3).clamp(0.2, 1.0);
      } else {
        state = CoinState.collected;
        active = false;
      }
    }

    if (active && state == CoinState.idle) {
      moveDown(dt);
      bobPhase += GameConfig.coinBobFrequency * dt * 2 * pi;
      sparklePhase += dt * 4;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    canvas.save();
    canvas.translate(x, y + sin(bobPhase) * 2);
    canvas.scale(scale);

    final r = GameConfig.coinRadius;

    // Glow
    final glowPaint = Paint()
      ..color = GameConfig.colorCoinGlow.withValues(alpha: 0.3 + sin(sparklePhase) * 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset.zero, r + 4, glowPaint);

    // Coin body
    final bodyPaint = Paint()..color = GameConfig.colorCoin;
    canvas.drawCircle(Offset.zero, r, bodyPaint);

    // Inner circle
    final innerPaint = Paint()..color = const Color(0xFFFFAB00);
    canvas.drawCircle(Offset.zero, r * 0.65, innerPaint);

    // Center dot
    final dotPaint = Paint()..color = GameConfig.colorCoin;
    canvas.drawCircle(Offset.zero, r * 0.3, dotPaint);

    // Sparkle
    if (sin(sparklePhase * 2) > 0.7) {
      final sparklePaint = Paint()..color = Colors.white.withValues(alpha: 0.6);
      canvas.drawCircle(Offset(r * 0.3, -r * 0.3), 1.5, sparklePaint);
    }

    canvas.restore();
  }

  void startCollecting(Offset target) {
    state = CoinState.collecting;
    collectTarget = target;
    collectSpeed = 500;
    collectTimer = 0;
  }

  void resetCoin(double x, double y) {
    this.x = x;
    this.y = y;
    active = true;
    state = CoinState.spawning;
    scale = 0;
    bobPhase = Random().nextDouble() * 2 * pi;
    sparklePhase = 0;
    glowIntensity = 0.5;
    collectTimer = 0;
    collectSpeed = 0;
    collectTarget = Offset.zero;
    points = 1;
    worldSpeed = 0;
  }
}
