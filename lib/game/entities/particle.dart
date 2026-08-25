import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'base_entity.dart';

enum ParticleShape { circle, square, spark, ring }

class Particle extends BaseEntity with Poolable {
  Color color;
  double lifetime;
  double maxLifetime;
  double vx;
  double vy;
  double size;
  double sizeDecay;
  double rotation;
  double rotationSpeed;
  ParticleShape shape;
  double alpha;

  Particle({
    double x = 0,
    double y = 0,
    this.color = Colors.white,
    this.lifetime = 0.8,
    this.maxLifetime = 0.8,
    this.vx = 0,
    this.vy = 0,
    this.size = 4,
    this.sizeDecay = 1.0,
    this.rotation = 0,
    this.rotationSpeed = 0,
    this.shape = ParticleShape.circle,
    this.alpha = 1.0,
  }) : super(x: x, y: y, width: size, height: size);

  @override
  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    vx *= 0.98;
    vy *= 0.98;
    lifetime -= dt;
    rotation += rotationSpeed * dt;
    size *= sizeDecay;
    alpha = (lifetime / maxLifetime).clamp(0.0, 1.0);
    if (lifetime <= 0) active = false;
  }

  @override
  void render(Canvas canvas) {
    if (!active || alpha <= 0) return;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);

    final paint = Paint()..color = color.withValues(alpha: alpha);

    switch (shape) {
      case ParticleShape.circle:
        canvas.drawCircle(Offset.zero, size, paint);
        break;
      case ParticleShape.square:
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: size * 2, height: size * 2),
          paint,
        );
        break;
      case ParticleShape.spark:
        final path = Path()
          ..moveTo(0, -size * 2)
          ..lineTo(size * 0.3, 0)
          ..lineTo(0, size * 2)
          ..lineTo(-size * 0.3, 0)
          ..close();
        canvas.drawPath(path, paint);
        break;
      case ParticleShape.ring:
        final ringPaint = Paint()
          ..color = color.withValues(alpha: alpha * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(Offset.zero, size, ringPaint);
        break;
    }

    canvas.restore();
  }

  void resetParticle(double x, double y, {
    Color? color,
    double? lifetime,
    double? vx,
    double? vy,
    double? size,
    ParticleShape? shape,
  }) {
    this.x = x;
    this.y = y;
    this.color = color ?? Colors.white;
    this.maxLifetime = lifetime ?? 0.8;
    this.lifetime = this.maxLifetime;
    this.vx = vx ?? 0;
    this.vy = vy ?? 0;
    this.size = size ?? 4;
    this.sizeDecay = 0.99;
    this.rotation = 0;
    this.rotationSpeed = 0;
    this.shape = shape ?? ParticleShape.circle;
    this.alpha = 1.0;
    active = true;
  }
}

/// Utility to spawn a burst of particles at a position.
class ParticleEmitter {
  static void burst(List<Particle> pool, double x, double y, Color color,
      {int count = 10, double speed = 100, double size = 4, double lifetime = 0.6}) {
    final rng = Random();
    int spawned = 0;
    for (final p in pool) {
      if (!p.active && spawned < count) {
        final angle = rng.nextDouble() * 2 * pi;
        final spd = speed * (0.5 + rng.nextDouble() * 0.5);
        final shapes = ParticleShape.values;
        p.resetParticle(
          x,
          y,
          color: color,
          lifetime: lifetime * (0.5 + rng.nextDouble() * 0.5),
          vx: cos(angle) * spd,
          vy: sin(angle) * spd,
          size: size * (0.5 + rng.nextDouble()),
          shape: shapes[rng.nextInt(shapes.length)],
        );
        spawned++;
      }
    }
  }

  static void shockwave(List<Particle> pool, double x, double y, Color color,
      {int count = 20, double radius = 60}) {
    final rng = Random();
    int spawned = 0;
    for (final p in pool) {
      if (!p.active && spawned < count) {
        final angle = rng.nextDouble() * 2 * pi;
        final dist = radius * (0.8 + rng.nextDouble() * 0.4);
        p.resetParticle(
          x + cos(angle) * dist * 0.3,
          y + sin(angle) * dist * 0.3,
          color: color,
          lifetime: 0.5,
          vx: cos(angle) * dist * 2,
          vy: sin(angle) * dist * 2,
          size: 3,
          shape: ParticleShape.ring,
        );
        spawned++;
      }
    }
  }
}
