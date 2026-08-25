import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/obstacle_definitions.dart';
import 'base_entity.dart';

enum SegmentTag { body, field, laser, asteroid, mine }

class ObstacleSegment extends BaseEntity with WorldMover, Poolable {
  int health;
  int maxHealth;
  ObstacleMaterial material;
  bool destructible;
  double vibratePhase = 0;
  double crackLevel = 0;
  double hitFlash = 0;
  double localX = 0;
  double localY = 0;
  double baseX = 0;
  double baseY = 0;
  double drift = 0;
  double spin = 0;
  double spinSpeed = 0;
  double pulse = 0;
  double breakDelay = 0;
  SegmentTag tag = SegmentTag.body;
  bool highContrast = false;

  ObstacleSegment({
    double x = 0,
    double y = 0,
    double w = GameConfig.segmentSize,
    double h = GameConfig.segmentSize,
    this.health = 1,
    this.maxHealth = 1,
    this.material = ObstacleMaterial.metal,
    this.destructible = false,
    this.tag = SegmentTag.body,
  }) : super(x: x, y: y, width: w, height: h) {
    localX = x;
    localY = y;
    baseX = x;
    baseY = y;
  }

  bool get isAlive => health > 0 && active;

  bool takeDamage() {
    if (!destructible) return false;
    if (!active) return false;
    health--;
    hitFlash = 0.14;
    crackLevel = 1.0 - (health / maxHealth).clamp(0.0, 1.0);
    if (health <= 0) {
      breakDelay = GameConfig.segmentBreakDelay;
      return true;
    }
    return false;
  }

  @override
  void update(double dt) {
    if (breakDelay > 0) {
      breakDelay -= dt;
      if (breakDelay <= 0) active = false;
    }
    if (hitFlash > 0) hitFlash -= dt;
    if (health < maxHealth && health > 0) vibratePhase += dt * 22;
    pulse += dt * 3;
    spin += spinSpeed * dt;
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    final dx = health < maxHealth && health > 0 ? sin(vibratePhase) * 1.4 : 0.0;
    canvas.save();
    canvas.translate(x + dx, y);
    canvas.rotate(spin);

    Color baseColor = material.materialColor;
    if (hitFlash > 0) baseColor = Colors.white;

    final paint = Paint()..color = baseColor;
    final rect = Rect.fromCenter(center: Offset.zero, width: width, height: height);

    if (tag == SegmentTag.mine || material == ObstacleMaterial.energy && tag == SegmentTag.mine) {
      final ring = 1.0 + sin(pulse) * 0.25;
      final glow = Paint()
        ..color = GameConfig.colorEnergy.withValues(alpha: 0.25 + sin(pulse) * 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset.zero, width * 0.7 * ring, glow);
      canvas.drawCircle(Offset.zero, width / 2, paint);
    } else if (tag == SegmentTag.asteroid) {
      canvas.drawRRect(RRect.fromRectXY(rect, 6, 6), paint);
    } else if (tag == SegmentTag.laser || material == ObstacleMaterial.laser) {
      final glow = Paint()
        ..color = GameConfig.colorLaser.withValues(alpha: 0.45 + sin(pulse * 4) * 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawRect(rect.inflate(3), glow);
      canvas.drawRect(rect, paint);
    } else if (tag == SegmentTag.field) {
      final field = Paint()
        ..color = GameConfig.colorElectric.withValues(alpha: 0.35 + sin(pulse * 6) * 0.15);
      canvas.drawRect(rect, field);
      final bolt = Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(-width / 2, sin(pulse * 8) * height / 3),
        Offset(width / 2, -sin(pulse * 7) * height / 3),
        bolt,
      );
    } else {
      canvas.drawRRect(RRect.fromRectXY(rect, 3, 3), paint);
    }

    if (highContrast) {
      final o = Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawRect(rect, o);
    }

    if (crackLevel > 0 && health > 0) _renderCracks(canvas);
    if (destructible) {
      final borderPaint = Paint()
        ..color = GameConfig.colorBreakable.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawRect(rect, borderPaint);
    }
    _renderMaterialDetail(canvas);
    canvas.restore();
  }

  void _renderCracks(Canvas canvas) {
    final crackPaint = Paint()
      ..color = Colors.black.withValues(alpha: crackLevel * 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final rng = Random(material.index * 17 + width.round());
    final numCracks = (crackLevel * 5).ceil();
    for (int i = 0; i < numCracks; i++) {
      canvas.drawLine(
        Offset((rng.nextDouble() - 0.5) * width * 0.8, (rng.nextDouble() - 0.5) * height * 0.8),
        Offset((rng.nextDouble() - 0.5) * width * 0.8, (rng.nextDouble() - 0.5) * height * 0.8),
        crackPaint,
      );
    }
  }

  void _renderMaterialDetail(Canvas canvas) {
    switch (material) {
      case ObstacleMaterial.energy:
        if (tag == SegmentTag.mine) return;
        final glowPaint = Paint()
          ..color = GameConfig.colorEnergy.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: width + 4, height: height + 4),
          glowPaint,
        );
        break;
      case ObstacleMaterial.crystal:
        final shinePaint = Paint()..color = Colors.white.withValues(alpha: 0.22);
        canvas.drawRect(
          Rect.fromLTWH(-width * 0.3, -height * 0.3, width * 0.16, height * 0.16),
          shinePaint,
        );
        break;
      default:
        break;
    }
  }

  void resetSegment(
    double x,
    double y, {
    double? w,
    double? h,
    int? health,
    ObstacleMaterial? material,
    bool? destructible,
    SegmentTag? tag,
  }) {
    this.x = x;
    this.y = y;
    localX = x;
    localY = y;
    baseX = x;
    baseY = y;
    if (w != null) width = w;
    if (h != null) height = h;
    this.health = health ?? 1;
    maxHealth = this.health;
    this.material = material ?? ObstacleMaterial.metal;
    this.destructible = destructible ?? false;
    this.tag = tag ?? SegmentTag.body;
    vibratePhase = 0;
    crackLevel = 0;
    hitFlash = 0;
    worldSpeed = 0;
    drift = 0;
    spin = 0;
    spinSpeed = 0;
    pulse = 0;
    breakDelay = 0;
    active = true;
  }
}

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
  double centerX = 0;
  double centerY = 0;
  double gapX = 0;
  double gapWidth = 0;
  double screenHeight = GameConfig.designHeight;
  bool splitStarted = false;

  Obstacle({required this.definition});

  bool get anyAlive => segments.any((s) => s.active);
  bool get allDead => !anyAlive;

  int destroySegment(int index) {
    if (index < 0 || index >= segments.length) return 0;
    final seg = segments[index];
    if (seg.takeDamage()) return 1;
    return 0;
  }

  int hitTest(Rect bulletRect) {
    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (!seg.active) continue;
      if (seg.hitbox.overlaps(bulletRect)) {
        if (seg.takeDamage()) {
          _onSegmentDestroyed(seg);
          return 1;
        }
        return 0;
      }
    }
    return 0;
  }

  void _onSegmentDestroyed(ObstacleSegment seg) {
    if (seg.tag == SegmentTag.body &&
        definition.type == ObstacleType.electricField) {
      final pillarsAlive = segments.any(
        (s) => s.active && s.tag == SegmentTag.body && s != seg,
      );
      if (!pillarsAlive) {
        for (final s in segments) {
          if (s.tag == SegmentTag.field) s.active = false;
        }
      }
    }
  }

  void update(double dt, double speed) {
    timer += dt;
    centerY += speed * dt;

    if (definition.movement == MovementPattern.rotate) {
      rotationAngle += rotationSpeed * dt;
      final c = cos(rotationAngle);
      final s = sin(rotationAngle);
      for (final seg in segments) {
        if (!seg.active) continue;
        seg.x = centerX + seg.localX * c - seg.localY * s;
        seg.y = centerY + seg.localX * s + seg.localY * c;
        seg.update(dt);
      }
    } else if (definition.movement == MovementPattern.verticalOscillate) {
      oscillationPhase += dt * (2 * pi / GameConfig.pistonCycleTime);
      final t = (sin(oscillationPhase) + 1) / 2;
      final eased = t * t * (3 - 2 * t);
      final offset = (eased * 2 - 1) * oscillationAmplitude;
      for (final seg in segments) {
        if (!seg.active) continue;
        seg.y = centerY + seg.localY + offset;
        seg.x = centerX + seg.localX;
        seg.update(dt);
      }
    } else if (definition.movement == MovementPattern.horizontalOscillate) {
      oscillationPhase += dt * 1.2;
      splitStarted = true;
      final t = ((sin(oscillationPhase) + 1) / 2);
      final eased = t * t * (3 - 2 * t);
      final spread = eased * oscillationAmplitude;
      for (final seg in segments) {
        if (!seg.active) continue;
        final dir = seg.localX < 0 ? -1.0 : 1.0;
        seg.x = centerX + seg.localX + dir * spread;
        seg.y = centerY + seg.localY;
        seg.update(dt);
      }
    } else if (definition.movement == MovementPattern.drift) {
      for (final seg in segments) {
        if (!seg.active) continue;
        seg.x += seg.drift * dt;
        seg.y = centerY + seg.localY;
        seg.update(dt);
      }
    } else {
      for (final seg in segments) {
        if (!seg.active) continue;
        seg.y = centerY + seg.localY;
        if (seg.tag == SegmentTag.mine) {
          seg.x += sin(timer * 1.4 + seg.localX) * 12 * dt;
        }
        seg.update(dt);
      }
    }

    if (allDead || centerY > screenHeight + 160) {
      active = false;
    }
  }

  void render(Canvas canvas) {
    for (final s in segments) {
      if (s.active) s.render(canvas);
    }
  }

  List<({double left, double right})> occupiedBands() {
    return [
      for (final s in segments.where((s) => s.active))
        (left: s.x - s.width / 2, right: s.x + s.width / 2),
    ];
  }
}
