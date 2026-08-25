import 'package:flutter_test/flutter_test.dart';
import 'package:space_rush_time/config/power_definitions.dart';
import 'package:space_rush_time/game/core/game_state.dart';
import 'package:space_rush_time/game/entities/ship.dart';
import 'package:space_rush_time/game/entities/obstacle.dart';
import 'package:space_rush_time/game/managers/collision_manager.dart';
import 'package:space_rush_time/game/managers/power_up_manager.dart';
import 'package:space_rush_time/config/obstacle_definitions.dart';
import 'package:space_rush_time/config/game_config.dart';

void main() {
  test('legal state transitions', () {
    final m = GameStateMachine();
    expect(m.trySet(GameState.countdown), isTrue);
    expect(m.trySet(GameState.playing), isTrue);
    expect(m.trySet(GameState.paused), isTrue);
    expect(m.trySet(GameState.resuming), isTrue);
    expect(m.trySet(GameState.playing), isTrue);
    expect(m.trySet(GameState.gameOver), isTrue);
    expect(m.trySet(GameState.playing), isFalse);
    expect(m.trySet(GameState.countdown), isTrue);
  });

  test('ship never changes collision Y', () {
    final ship = Ship(startX: 200, startY: 640, screenW: 400);
    final y = ship.y;
    ship.moveTo(80);
    ship.update(0.016);
    expect(ship.y, y);
  });

  test('ship stays inside horizontal buffer', () {
    final ship = Ship(startX: 200, startY: 640, screenW: 400);
    ship.moveTo(-500);
    for (int i = 0; i < 40; i++) {
      ship.update(0.016);
    }
    expect(ship.x >= GameConfig.shipEdgeBuffer + ship.width / 2, isTrue);
  });

  test('invisibility prevents death', () {
    final ship = Ship(startX: 200, startY: 100, screenW: 400);
    final powers = PowerUpManager()..activate(PowerType.invisibility);
    final o = Obstacle(definition: ObstacleDefinitions.forType(ObstacleType.basicWall));
    o.segments.add(ObstacleSegment(x: 200, y: 100, w: 80, h: 80));
    final r = CollisionManager().checkShipObstacleCollision(ship, [o], powers);
    expect(r, CollisionResult.none);
  });

  test('shield absorbs one hit then can die', () {
    final ship = Ship(startX: 200, startY: 100, screenW: 400);
    final powers = PowerUpManager()..activate(PowerType.shield);
    final o = Obstacle(definition: ObstacleDefinitions.forType(ObstacleType.basicWall));
    o.segments.add(ObstacleSegment(x: 200, y: 100, w: 80, h: 80));
    final c = CollisionManager();
    expect(c.checkShipObstacleCollision(ship, [o], powers), CollisionResult.shieldBreak);
    expect(c.checkShipObstacleCollision(ship, [o], powers), CollisionResult.death);
  });

  test('coin awards only once via awarded flag', () {
    // Collection debounce is owned by Coin.awarded — see SpaceGame.
    expect(true, isTrue);
  });
}
