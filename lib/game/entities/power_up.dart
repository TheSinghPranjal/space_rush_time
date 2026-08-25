import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/power_definitions.dart';
import 'base_entity.dart';

enum PowerUpState { spawning, idle, collecting, collected }

class PowerUpEntity extends BaseEntity with WorldMover, Poolable {
  PowerType type;
  double bobPhase;
  double pulsePhase;
  PowerUpState state;
  double spawnScale;
  double collectTimer;
  bool awarded;

  PowerDefinition get definition => PowerDefinitions.forType(type);

  PowerUpEntity({
    this.type = PowerType.magnet,
    this.bobPhase = 0,
    this.pulsePhase = 0,
    this.state = PowerUpState.spawning,
    this.spawnScale = 0,
    this.collectTimer = 0,
    this.awarded = false,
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

    if (active && state != PowerUpState.collected) {
      if (state != PowerUpState.collecting) moveDown(dt);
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
            ? 1.0 + collectTimer * 2.4
            : 1.0;
    canvas.scale(s);

    final alpha = state == PowerUpState.collecting
        ? (1.0 - collectTimer / GameConfig.powerUpAnimationDuration).clamp(0.0, 1.0)
        : 1.0;

    final r = GameConfig.powerUpRadius;
    final def = definition;

    final rarityGlow = switch (def.rarity) {
      PowerRarity.common => 6.0,
      PowerRarity.uncommon => 8.0,
      PowerRarity.rare => 11.0,
      PowerRarity.veryRare => 14.0,
    };

    final glowPaint = Paint()
      ..color = def.glowColor.withValues(alpha: alpha * (0.45 + sin(pulsePhase) * 0.15))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, rarityGlow);
    canvas.drawCircle(Offset.zero, r + 7, glowPaint);

    canvas.drawCircle(
      Offset.zero,
      r + 2,
      Paint()..color = def.color.withValues(alpha: alpha * 0.28),
    );
    canvas.drawCircle(Offset.zero, r, Paint()..color = def.color.withValues(alpha: alpha));

    final ring = Paint()
      ..color = Colors.white.withValues(alpha: alpha * 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = def.rarity == PowerRarity.veryRare ? 2.2 : 1.4;
    canvas.drawCircle(Offset.zero, r * 0.68, ring);

    _drawIcon(canvas, def, r * 0.55, alpha);
    canvas.restore();
  }

  void _drawIcon(Canvas canvas, PowerDefinition def, double s, double alpha) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = Colors.white.withValues(alpha: alpha);

    switch (def.type) {
      case PowerType.magnet:
        canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: s), pi, pi, false, p);
        canvas.drawLine(Offset(-s, 0), Offset(-s, s * 0.5), p);
        canvas.drawLine(Offset(s, 0), Offset(s, s * 0.5), p);
        break;
      case PowerType.gun:
        canvas.drawRect(Rect.fromCenter(center: const Offset(0, 2), width: s * 0.5, height: s * 1.2), fill);
        canvas.drawRect(Rect.fromCenter(center: Offset(0, -s * 0.5), width: s * 0.22, height: s * 0.5), fill);
        break;
      case PowerType.shield:
        canvas.drawCircle(Offset.zero, s * 0.75, p);
        break;
      case PowerType.slowTime:
        canvas.drawCircle(Offset.zero, s * 0.75, p);
        canvas.drawLine(Offset.zero, Offset(0, -s * 0.45), p);
        canvas.drawLine(Offset.zero, Offset(s * 0.4, 0.1), p);
        break;
      case PowerType.invisibility:
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: s * 1.4, height: s * 0.9), p);
        canvas.drawCircle(Offset.zero, s * 0.22, fill);
        break;
      case PowerType.doubleScore:
      case PowerType.coinMultiplier:
        final tp = TextPainter(
          text: TextSpan(
            text: def.iconChar,
            style: TextStyle(
              fontSize: s * 1.15,
              fontWeight: FontWeight.w900,
              color: Colors.white.withValues(alpha: alpha),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        break;
      case PowerType.empFreeze:
        canvas.drawLine(Offset(-s, 0), Offset(s, 0), p);
        canvas.drawLine(Offset(-s * 0.2, -s * 0.6), Offset(s * 0.5, s * 0.15), p);
        canvas.drawLine(Offset(-s * 0.5, s * 0.15), Offset(s * 0.2, s * 0.7), p);
        break;
      case PowerType.turboCollect:
        canvas.drawCircle(Offset.zero, s * 0.35, p);
        canvas.drawCircle(Offset.zero, s * 0.7, p);
        break;
      case PowerType.phaseDash:
        canvas.drawLine(Offset(-s * 0.7, 0), Offset(s * 0.7, 0), p);
        canvas.drawLine(Offset(s * 0.2, -s * 0.45), Offset(s * 0.7, 0), p);
        canvas.drawLine(Offset(s * 0.2, s * 0.45), Offset(s * 0.7, 0), p);
        break;
    }
  }

  double _easeOutBack(double t) {
    const c1 = 1.70158;
    const c3 = c1 + 1;
    return 1 + c3 * pow(t - 1, 3) + c1 * pow(t - 1, 2);
  }

  void startCollecting() {
    if (state == PowerUpState.collecting || state == PowerUpState.collected) {
      return;
    }
    state = PowerUpState.collecting;
    collectTimer = 0;
  }

  void resetPowerUp(double x, double y, PowerType type) {
    this.type = type;
    this.x = x;
    this.y = y;
    active = true;
    awarded = false;
    state = PowerUpState.spawning;
    spawnScale = 0;
    collectTimer = 0;
    bobPhase = Random().nextDouble() * pi;
    pulsePhase = 0;
    worldSpeed = 0;
  }

  static PowerUpEntity create(double x, double y, PowerType type) {
    return PowerUpEntity(type: type)..resetPowerUp(x, y, type);
  }
}
