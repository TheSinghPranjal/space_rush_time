import 'package:flutter_test/flutter_test.dart';
import 'package:space_rush_time/config/game_config.dart';
import 'package:space_rush_time/game/systems/playability_validator.dart';
import 'package:space_rush_time/game/managers/spawn_manager.dart';
import 'package:space_rush_time/game/entities/obstacle.dart';

void main() {
  test('gaps smaller than ship + margin are rejected', () {
    const v = ObstaclePatternValidator();
    final r = v.validateGap(
      gapX: 200,
      gapWidth: 20,
      shipX: 200,
      previousGapX: 200,
      obstacleSpeed: 250,
      distanceToShip: 500,
      survivalTime: 10,
      screenWidth: 400,
    );
    expect(r.playable, isFalse);
  });

  test('reachable nearby gap is accepted', () {
    const v = ObstaclePatternValidator();
    final min = v.minGapWidth();
    final r = v.validateGap(
      gapX: 210,
      gapWidth: min + 10,
      shipX: 200,
      previousGapX: 200,
      obstacleSpeed: 250,
      distanceToShip: 600,
      survivalTime: 5,
      screenWidth: 400,
    );
    expect(r.playable, isTrue);
  });

  test('generated walls always contain a viable route', () {
    final spawn = SpawnManager();
    spawn.setScreenSize(400, 890);
    spawn.reset();
    const v = ObstaclePatternValidator();
    var failures = 0;
    for (int i = 0; i < 250; i++) {
      final obstacles = <Obstacle>[];
      spawn.update(
        2.0,
        1.5,
        i * 0.8,
        200,
        250 + i.toDouble(),
        obstacles,
        [],
        [],
      );
      for (final o in obstacles) {
        final result = v.findBestGap(
          occupied: o.occupiedBands(),
          shipX: 200,
          previousGapX: spawn.lastGapX,
          obstacleSpeed: 250,
          distanceToShip: 600,
          survivalTime: 30,
          screenWidth: 400,
        );
        if (!result.playable) failures++;
      }
    }
    expect(failures, 0);
  });

  test('narrow window never goes below mathematical minimum', () {
    const v = ObstaclePatternValidator();
    final min = v.minGapWidth(narrow: true);
    expect(min >= GameConfig.shipWidth - GameConfig.shipHitboxShrink * 2, isTrue);
  });
}
