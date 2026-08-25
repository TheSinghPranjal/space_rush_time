import 'dart:math';
import 'dart:ui';

import '../../config/game_config.dart';
import '../entities/ship.dart';
import '../entities/obstacle.dart';
import '../entities/coin.dart';
import '../entities/power_up.dart';
import '../entities/bullet.dart';
import 'power_up_manager.dart';

enum CollisionResult { none, shieldBreak, death }

class CollisionManager {
  final Set<int> _nearMissIds = {};
  double _nearMissCool = 0;

  void update(double dt) {
    _nearMissCool = max(0, _nearMissCool - dt);
  }

  CollisionResult checkShipObstacleCollision(
    Ship ship,
    List<Obstacle> obstacles,
    PowerUpManager powers,
  ) {
    if (ship.isInvulnerable || powers.isCollisionIgnored) {
      return CollisionResult.none;
    }
    final shipRect = ship.safeHitbox;
    for (final obstacle in obstacles) {
      if (!obstacle.active) continue;
      if ((obstacle.centerY - ship.y).abs() > 120 &&
          obstacle.segments.every((s) => (s.y - ship.y).abs() > 90)) {
        continue;
      }
      for (final seg in obstacle.segments) {
        if (!seg.active) continue;
        if (shipRect.overlaps(seg.hitbox)) {
          if (powers.isShieldActive) {
            powers.breakShield();
            return CollisionResult.shieldBreak;
          }
          return CollisionResult.death;
        }
      }
    }
    return CollisionResult.none;
  }

  List<Coin> checkShipCoinCollision(
    Ship ship,
    List<Coin> coins,
    PowerUpManager powers,
  ) {
    final collected = <Coin>[];
    final extra = powers.turboCollectExtraRadius;
    final expanded = ship.safeHitbox.inflate(extra);
    for (final coin in coins) {
      if (!coin.active || coin.state != CoinState.idle || coin.awarded) continue;
      if ((coin.y - ship.y).abs() > 160 && extra < 10) continue;
      if (expanded.overlaps(coin.hitbox)) collected.add(coin);
    }
    return collected;
  }

  List<PowerUpEntity> checkShipPowerUpCollision(
    Ship ship,
    List<PowerUpEntity> powerUps,
  ) {
    final collected = <PowerUpEntity>[];
    final shipRect = ship.safeHitbox;
    for (final pu in powerUps) {
      if (!pu.active || pu.state != PowerUpState.idle || pu.awarded) continue;
      if (shipRect.overlaps(pu.hitbox)) collected.add(pu);
    }
    return collected;
  }

  List<BulletHit> checkBulletObstacleCollision(
    List<Bullet> bullets,
    List<Obstacle> obstacles,
  ) {
    final hits = <BulletHit>[];
    for (final bullet in bullets) {
      if (!bullet.active) continue;
      final bulletRect = Rect.fromCenter(
        center: Offset(bullet.x, bullet.y),
        width: bullet.width,
        height: bullet.height,
      );
      outer:
      for (final obstacle in obstacles) {
        if (!obstacle.active) continue;
        for (int i = 0; i < obstacle.segments.length; i++) {
          final seg = obstacle.segments[i];
          if (!seg.active) continue;
          if (bulletRect.overlaps(seg.hitbox)) {
            hits.add(BulletHit(
              bullet: bullet,
              obstacle: obstacle,
              segmentIndex: i,
              hitX: bullet.x,
              hitY: bullet.y,
            ));
            bullet.active = false;
            break outer;
          }
        }
      }
    }
    return hits;
  }

  List<NearMiss> checkNearMiss(
    Ship ship,
    List<Obstacle> obstacles,
    PowerUpManager powers,
  ) {
    final misses = <NearMiss>[];
    if (ship.isInvulnerable || powers.isCollisionIgnored) return misses;
    if (_nearMissCool > 0) return misses;
    final shipRect = ship.safeHitbox;
    final expanded = shipRect.inflate(GameConfig.nearMissThreshold);
    for (final obstacle in obstacles) {
      if (!obstacle.active) continue;
      for (final seg in obstacle.segments) {
        if (!seg.active) continue;
        final id = identityHashCode(seg);
        if (expanded.overlaps(seg.hitbox) && !shipRect.overlaps(seg.hitbox)) {
          if (_nearMissIds.contains(id)) continue;
          _nearMissIds.add(id);
          misses.add(NearMiss(x: seg.x, y: seg.y));
        }
      }
    }
    if (misses.isNotEmpty) _nearMissCool = GameConfig.nearMissCooldown;
    if (_nearMissIds.length > 80) _nearMissIds.clear();
    return misses;
  }

  void applyMagnet(Ship ship, List<Coin> coins, double magnetRadius, double dt) {
    if (magnetRadius <= 0) return;
    final scored = <({Coin c, double d})>[];
    for (final coin in coins) {
      if (!coin.active || coin.state != CoinState.idle) continue;
      final dx = ship.x - coin.x;
      final dy = ship.y - coin.y;
      final dist = sqrt(dx * dx + dy * dy);
      if (dist < magnetRadius && dist > 4) {
        scored.add((c: coin, d: dist));
      }
    }
    scored.sort((a, b) => a.d.compareTo(b.d));
    for (final item in scored) {
      final coin = item.c;
      final dx = ship.x - coin.x;
      final dy = ship.y - coin.y;
      final dist = item.d;
      final force = GameConfig.coinMagnetSpeed * (1 - dist / magnetRadius);
      final ux = dx / dist;
      final uy = dy / dist;
      final curve = sin((dist / magnetRadius) * pi) * 55;
      coin.x += (ux * force - uy * curve) * dt;
      coin.y += (uy * force + ux * curve * 0.35) * dt;
    }
  }

  void reset() {
    _nearMissIds.clear();
    _nearMissCool = 0;
  }
}

class BulletHit {
  final Bullet bullet;
  final Obstacle obstacle;
  final int segmentIndex;
  final double hitX;
  final double hitY;

  BulletHit({
    required this.bullet,
    required this.obstacle,
    required this.segmentIndex,
    required this.hitX,
    required this.hitY,
  });
}

class NearMiss {
  final double x;
  final double y;
  NearMiss({required this.x, required this.y});
}
