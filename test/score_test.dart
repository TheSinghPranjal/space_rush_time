import 'package:flutter_test/flutter_test.dart';
import 'package:space_rush_time/config/game_config.dart';
import 'package:space_rush_time/config/power_definitions.dart';
import 'package:space_rush_time/game/managers/power_up_manager.dart';
import 'package:space_rush_time/game/managers/score_manager.dart';

void main() {
  test('survival + coins with multipliers', () {
    final score = ScoreManager();
    score.updateSurvivalScore(1.0, 1.0);
    expect(score.score, 1);
    final coins = ScoreManager();
    coins.addCoin(1);
    coins.addCoin(3);
    expect(coins.coinCount, 2);
    expect(coins.score, 4);
  });

  test('double score and coin multiplier compose', () {
    final powers = PowerUpManager();
    powers.activate(PowerType.coinMultiplier);
    powers.activate(PowerType.doubleScore);
    expect(powers.coinValue, GameConfig.coinScore * 3 * 2);
    expect(powers.scoreMultiplier, 2);
  });

  test('score does not use wall-clock while paused conceptually', () {
    final score = ScoreManager();
    score.updateSurvivalScore(0, 1);
    expect(score.score, 0);
    expect(score.survivalTime, 0);
  });
}
