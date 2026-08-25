import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import 'base_entity.dart';

enum CoinState { idle, collecting, collected, spawning }

class Coin extends BaseEntity with WorldMover, Poolable {
  double bobPhase;
  double sparklePhase;
  CoinState state;
  double collectTimer;
  Offset collectStart;
  Offset collectTarget;
  Offset collectControl;
  double scale;
  int displayValue;
  bool awarded;
  bool highContrast;

  Coin({
    double x = 0,
    double y = 0,
    this.bobPhase = 0,
    this.sparklePhase = 0,
    this.state = CoinState.idle,
    this.collectTimer = 0,
    this.collectStart = Offset.zero,
    this.collectTarget = Offset.zero,
    this.collectControl = Offset.zero,
    this.scale = 1.0,
    this.displayValue = 1,
    this.awarded = false,
    this.highContrast = false,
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
      final t = (collectTimer / 0.28).clamp(0.0, 1.0);
      final u = 1 - t;
      x = u * u * collectStart.dx +
          2 * u * t * collectControl.dx +
          t * t * collectTarget.dx;
      y = u * u * collectStart.dy +
          2 * u * t * collectControl.dy +
          t * t * collectTarget.dy;
      scale = (1.12 - t).clamp(0.18, 1.2);
      if (t >= 1) {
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
    canvas.drawCircle(
      Offset.zero,
      r + 4,
      Paint()
        ..color = GameConfig.colorCoinGlow
            .withValues(alpha: 0.32 + sin(sparklePhase) * 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(Offset.zero, r, Paint()..color = GameConfig.colorCoin);
    canvas.drawCircle(Offset.zero, r * 0.62, Paint()..color = const Color(0xFFFFAB00));
    canvas.drawCircle(Offset.zero, r * 0.28, Paint()..color = GameConfig.colorCoin);
    if (highContrast) {
      canvas.drawCircle(
        Offset.zero,
        r,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    canvas.restore();
  }

  void startCollecting(Offset target) {
    if (state == CoinState.collecting || state == CoinState.collected) return;
    state = CoinState.collecting;
    collectStart = Offset(x, y);
    collectTarget = target;
    collectControl = Offset((x + target.dx) / 2 + (x < target.dx ? -30 : 30), y - 40);
    collectTimer = 0;
    scale = 1.12;
  }

  void resetCoin(double x, double y) {
    this.x = x;
    this.y = y;
    active = true;
    state = CoinState.spawning;
    scale = 0;
    bobPhase = Random().nextDouble() * 2 * pi;
    sparklePhase = 0;
    collectTimer = 0;
    collectStart = Offset.zero;
    collectTarget = Offset.zero;
    collectControl = Offset.zero;
    displayValue = 1;
    awarded = false;
    worldSpeed = 0;
  }
}
