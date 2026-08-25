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
    if (y < -60) active = false;
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    canvas.save();
    canvas.translate(x, y);

    canvas.drawRect(
      Rect.fromCenter(center: const Offset(0, 8), width: width * 0.55, height: 16),
      Paint()..color = GameConfig.colorGun.withValues(alpha: 0.35),
    );
    canvas.drawRRect(
      RRect.fromRectXY(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        1.5,
        1.5,
      ),
      Paint()..color = Colors.white,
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
