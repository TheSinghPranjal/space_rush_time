import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/power_definitions.dart';
import 'base_entity.dart';

enum PowerUpState { spawning, idle, collecting, collected }

class PowerUpEntity extends BaseEntity with WorldMover, Poolable {
  final PowerType type;
  final PowerDefinition definition;
  double bobPhase;
  double pulsePhase;
  PowerUpState state;
  double spawnScale;
  double collectTimer;
  double warningPulse;

  PowerUpEntity({
    required this.type,
    required this.definition,
    this.bobPhase = 0,
    this.pulsePhase = 0,
    this.state = PowerUpState.spawning,
    this.spawnScale = 0,
    this.collectTimer = 0,
    this.warningPulse = 0,
  }) : super(
          x: 0,
          y: 0,
          width: GameConfig.powerUpRadius * 2,
          height: GameConfig.powerUpRadius * 2,
        );

  @override
  void update(double dt) {
    if (state == PowerUpState.spawning) {
      spawnScale += dt / GameConfig.powerUpSpawnAnimationDuration;
      if (spawnScale >= 1.0) {
        spawnScale = 1.0;
        state = PowerUpState.idle;
      }
    } else if (state == PowerUpState.collecting) {
      collectTimer += dt;
      if (collectTimer > GameConfig.powerUpAnimationDuration) {
        state = PowerUpState.collected;
        active = false;
      }
    }

    if (active) {
      moveDown(dt);
      bobPhase += GameConfig.powerUpBobFrequency * dt * 2 * pi;
      pulsePhase += dt * 5;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    canvas.save();
    canvas.translate(x, y + sin(bobPhase) * GameConfig.powerUpBobAmplitude);

    final s = state == PowerUpState.spawning
        ? _easeOutBack(spawnScale)
        : state == PowerUpState.collecting
            ? 1.0 + collectTimer * 3
            : 1.0;
    canvas.scale(s);

    final alpha = state == PowerUpState.collecting
        ? (1.0 - collectTimer / GameConfig.powerUpAnimationDuration).clamp(0.0, 1.0)
        : 1.0;

    final r = GameConfig.powerUpRadius;

    // Outer glow ring
    final glowPaint = Paint()
      ..color = definition.glowColor.withValues(alpha: alpha * (0.4 + sin(pulsePhase) * 0.15))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset.zero, r + 6, glowPaint);

    // Background circle
    final bgPaint = Paint()..color = definition.color.withValues(alpha: alpha * 0.25);
    canvas.drawCircle(Offset.zero, r + 2, bgPaint);

    // Main body
    final bodyPaint = Paint()..color = definition.color.withValues(alpha: alpha);
    canvas.drawCircle(Offset.zero, r, bodyPaint);

    // Inner ring
    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: alpha * 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset.zero, r * 0.65, innerPaint);

    // Icon text
    final textPainter = TextPainter(
      text: TextSpan(
        text: definition.iconChar,
        style: TextStyle(
          fontSize: r * 0.9,
          color: Colors.white.withValues(alpha: alpha),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );

    canvas.restore();
  }

  double _easeOutBack(double t) {
    const c1 = 1.70158;
    const c3 = c1 + 1;
    return 1 + c3 * pow(t - 1, 3) + c1 * pow(t - 1, 2);
  }

  void startCollecting() {
    state = PowerUpState.collecting;
    collectTimer = 0;
  }

  static PowerUpEntity create(double x, double y, PowerType type) {
    final def = PowerDefinitions.forType(type);
    return PowerUpEntity(type: type, definition: def)
      ..activate(x, y);
  }
}
