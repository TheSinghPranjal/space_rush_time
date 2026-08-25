import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import 'base_entity.dart';

class Bullet extends BaseEntity with Poolable {
  double trailPhase;

  Bullet({
    double x = 0,
    double y = 0,
    this.trailPhase = 0,
  }) : super(
          x: x,
          y: y,
          width: GameConfig.bulletWidth,
          height: GameConfig.bulletHeight,
        );

  @override
  void update(double dt) {
    y -= GameConfig.bulletSpeed * dt;
    trailPhase += dt * 10;
    if (y < -50) active = false;
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    canvas.save();
    canvas.translate(x, y);

    // Trail
    final trailPaint = Paint()
      ..color = GameConfig.colorGun.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawRect(
      Rect.fromCenter(center: const Offset(0, 8), width: width * 0.6, height: 20),
      trailPaint,
    );

    // Core
    final corePaint = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      corePaint,
    );

    // Glow
    final glowPaint = Paint()
      ..color = GameConfig.colorGun.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: width + 4, height: height + 4),
      glowPaint,
    );

    canvas.restore();
  }

  void resetBullet(double x, double y) {
    this.x = x;
    this.y = y;
    active = true;
    trailPhase = 0;
  }
}
