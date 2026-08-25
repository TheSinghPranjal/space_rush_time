import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/obstacle_definitions.dart';
import 'base_entity.dart';

/// Represents one segment of an obstacle (for destructible and multi-part obstacles).
class ObstacleSegment extends BaseEntity with WorldMover, Poolable {
  int health;
  int maxHealth;
  ObstacleMaterial material;
  bool destructible;
  double vibratePhase = 0;
  double crackLevel = 0;
  double hitFlash = 0;

  ObstacleSegment({
    double x = 0,
    double y = 0,
    double w = GameConfig.segmentSize,
    double h = GameConfig.segmentSize,
    this.health = 1,
    this.maxHealth = 1,
    this.material = ObstacleMaterial.metal,
    this.destructible = false,
  }) : super(x: x, y: y, width: w, height: h);

  bool get isAlive => health > 0;

  bool takeDamage() {
    if (!destructible) return false;
    health--;
    hitFlash = 0.15;
    crackLevel = 1.0 - (health / maxHealth).clamp(0.0, 1.0);
    if (health <= 0) {
      active = false;
      return true;
    }
    return false;
  }

  @override
  void update(double dt) {
    moveDown(dt);
    if (hitFlash > 0) hitFlash -= dt;
    if (health < maxHealth && health > 0) {
      vibratePhase += dt * 20;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;

    final dx = health < maxHealth && health > 0 ? sin(vibratePhase) * 1.5 : 0.0;
    canvas.save();
    canvas.translate(x + dx, y);

    Color baseColor = material.materialColor;
    if (hitFlash > 0) {
      baseColor = Colors.white;
    }

    final paint = Paint()..color = baseColor;
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      paint,
    );

    if (crackLevel > 0 && health > 0) {
      _renderCracks(canvas);
    }

    if (destructible) {
      final borderPaint = Paint()
        ..color = GameConfig.colorBreakable.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        borderPaint,
      );
    }

    _renderMaterialDetail(canvas);

    canvas.restore();
  }

  void _renderCracks(Canvas canvas) {
    final crackPaint = Paint()
      ..color = Colors.black.withValues(alpha: crackLevel * 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final rng = Random(material.index + 42);
    final numCracks = (crackLevel * 4).ceil();
    for (int i = 0; i < numCracks; i++) {
      final path = Path()
        ..moveTo(
          (rng.nextDouble() - 0.5) * width * 0.8,
          (rng.nextDouble() - 0.5) * height * 0.8,
        )
        ..lineTo(
          (rng.nextDouble() - 0.5) * width * 0.8,
          (rng.nextDouble() - 0.5) * height * 0.8,
        );
      canvas.drawPath(path, crackPaint);
    }
  }

  void _renderMaterialDetail(Canvas canvas) {
    switch (material) {
      case ObstacleMaterial.energy:
        final glowPaint = Paint()
          ..color = GameConfig.colorEnergy.withValues(alpha: 0.3 + sin(vibratePhase * 3) * 0.1)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: width + 4, height: height + 4),
          glowPaint,
        );
        break;
      case ObstacleMaterial.crystal:
        final shinePaint = Paint()..color = Colors.white.withValues(alpha: 0.2);
        canvas.drawRect(
          Rect.fromLTWH(-width * 0.3, -height * 0.3, width * 0.15, height * 0.15),
          shinePaint,
        );
        break;
      case ObstacleMaterial.laser:
        final laserGlow = Paint()
          ..color = GameConfig.colorLaser.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: width + 6, height: height + 6),
          laserGlow,
        );
        break;
      default:
        break;
    }
  }

  void resetSegment(double x, double y, {double? w, double? h, int? health, ObstacleMaterial? material, bool? destructible}) {
    this.x = x;
    this.y = y;
    if (w != null) width = w;
    if (h != null) height = h;
    this.health = health ?? 1;
    this.maxHealth = this.health;
    this.material = material ?? ObstacleMaterial.metal;
    this.destructible = destructible ?? false;
    vibratePhase = 0;
    crackLevel = 0;
    hitFlash = 0;
    worldSpeed = 0;
    active = true;
  }
}

/// A complete obstacle made of one or more segments.
class Obstacle {
  final List<ObstacleSegment> segments = [];
  ObstacleDefinition definition;
  double spawnY = 0;
  double timer = 0;
  bool active = true;
  double rotationAngle = 0;
  double rotationSpeed = 0;
  double oscillationPhase = 0;
  double oscillationAmplitude = 0;

  Obstacle({required this.definition});

  bool get anyAlive => segments.any((s) => s.active);
  bool get allDead => !anyAlive;

  int destroySegment(int index) {
    if (index < 0 || index >= segments.length) return 0;
    final seg = segments[index];
    if (seg.takeDamage()) {
      return definition.defaultHealth;
    }
    return 0;
  }

  int hitTest(Rect bulletRect) {
    for (int i = 0; i < segments.length; i++) {
      if (!segments[i].active) continue;
      if (segments[i].hitbox.overlaps(bulletRect)) {
        final hp = segments[i].health;
        if (segments[i].takeDamage()) {
          return hp;
        }
        return 1;
      }
    }
    return 0;
  }

  void update(double dt, double speed) {
    timer += dt;
    for (final s in segments) {
      if (!s.active) continue;
      s.worldSpeed = speed;
      s.update(dt);
    }

    if (definition.movement == MovementPattern.rotate) {
      rotationAngle += rotationSpeed * dt;
    }

    if (definition.movement == MovementPattern.verticalOscillate) {
      oscillationPhase += dt * (2 * pi / GameConfig.pistonCycleTime);
      final offset = sin(oscillationPhase) * GameConfig.pistonStroke;
      for (final s in segments) {
        if (s.active) s.y += offset * dt;
      }
    }

    if (definition.movement == MovementPattern.horizontalOscillate) {
      oscillationPhase += dt * 2;
      final offset = sin(oscillationPhase) * 40;
      for (final s in segments) {
        if (s.active) s.x += offset * dt;
      }
    }

    if (allDead || (segments.isNotEmpty && segments.every((s) => s.y > 1100))) {
      active = false;
    }
  }

  void render(Canvas canvas) {
    for (final s in segments) {
      if (s.active) s.render(canvas);
    }
  }
}
