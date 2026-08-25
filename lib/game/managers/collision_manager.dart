import 'dart:math';
import 'dart:ui';

import '../../config/game_config.dart';
import '../entities/ship.dart';
import '../entities/obstacle.dart';
import '../entities/coin.dart';
import '../entities/power_up.dart';
import '../entities/bullet.dart';
import 'power_up_manager.dart';

/// Result of a collision check.
enum CollisionResult { none, shieldBreak, death }

class CollisionManager {
  /// Check ship vs obstacles.
  CollisionResult checkShipObstacleCollision(
      Ship ship, List<Obstacle> obstacles, PowerUpManager powers) {
    if (ship.isInvulnerable || powers.isCollisionIgnored) {
      return CollisionResult.none;
    }

    final shipRect = ship.safeHitbox;

    for (final obstacle in obstacles) {
      if (!obstacle.active) continue;
      for (final seg in obstacle.segments) {
        if (!seg.active) continue;
        if (shipRect.overlaps(seg.hitbox)) {
          // Shield absorbs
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

  /// Check ship vs coins.
  List<Coin> checkShipCoinCollision(
      Ship ship, List<Coin> coins, PowerUpManager powers) {
    final collected = <Coin>[];
    final shipRect = ship.safeHitbox;
    final extraRadius = powers.turboCollectExtraRadius;
    final expandedShip = shipRect.inflate(extraRadius);

    for (final coin in coins) {
      if (!coin.active || coin.state != CoinState.idle) continue;
      if (expandedShip.overlaps(coin.hitbox)) {
        collected.add(coin);
      }
    }
    return collected;
  }

  /// Check ship vs power-ups.
  List<PowerUpEntity> checkShipPowerUpCollision(
      Ship ship, List<PowerUpEntity> powerUps) {
    final collected = <PowerUpEntity>[];
    final shipRect = ship.safeHitbox;

    for (final pu in powerUps) {
      if (!pu.active || pu.state != PowerUpState.idle) continue;
      if (shipRect.overlaps(pu.hitbox)) {
        collected.add(pu);
      }
    }
    return collected;
  }

  /// Check bullets vs obstacles.
  /// Returns list of (obstacle, segmentIndex, damageDealt).
  List<BulletHit> checkBulletObstacleCollision(
      List<Bullet> bullets, List<Obstacle> obstacles) {
    final hits = <BulletHit>[];

    for (final bullet in bullets) {
      if (!bullet.active) continue;
      final bulletRect = Rect.fromCenter(
        center: Offset(bullet.x, bullet.y),
        width: bullet.width,
        height: bullet.height,
      );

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
            break;
          }
        }
        if (!bullet.active) break;
      }
    }
    return hits;
  }

  /// Check near-miss between ship and obstacles.
  List<NearMiss> checkNearMiss(
      Ship ship, List<Obstacle> obstacles, PowerUpManager powers) {
    final misses = <NearMiss>[];
    if (ship.isInvulnerable || powers.isCollisionIgnored) return misses;

    final shipRect = ship.safeHitbox;
    final expandedShip = shipRect.inflate(GameConfig.nearMissThreshold);

    for (final obstacle in obstacles) {
      if (!obstacle.active) continue;
      for (final seg in obstacle.segments) {
        if (!seg.active) continue;
        if (expandedShip.overlaps(seg.hitbox) && !shipRect.overlaps(seg.hitbox)) {
          misses.add(NearMiss(x: seg.x, y: seg.y));
        }
      }
    }
    return misses;
  }

  /// Apply magnet attraction to coins.
  void applyMagnet(
      Ship ship, List<Coin> coins, double magnetRadius, double dt) {
    if (magnetRadius <= 0) return;
    for (final coin in coins) {
      if (!coin.active || coin.state != CoinState.idle) continue;
      final dx = ship.x - coin.x;
      final dy = ship.y - coin.y;
      final dist = sqrt(dx * dx + dy * dy);
      if (dist < magnetRadius && dist > 5) {
        final force = GameConfig.coinMagnetSpeed * (1 - dist / magnetRadius);
        coin.x += (dx / dist) * force * dt;
        coin.y += (dy / dist) * force * dt;
      }
    }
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
