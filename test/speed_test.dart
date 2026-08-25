import 'package:flutter_test/flutter_test.dart';
import 'package:space_rush_time/config/game_config.dart';
import 'package:space_rush_time/game/managers/difficulty_manager.dart';

void main() {
  test('speed milestones are cumulative 10% every 60s', () {
    expect(DifficultyManager.multiplierAt(0), closeTo(1.0, 0.0001));
    expect(DifficultyManager.multiplierAt(60), closeTo(1.1, 0.0001));
    expect(DifficultyManager.multiplierAt(120), closeTo(1.21, 0.0001));
    expect(DifficultyManager.multiplierAt(180), closeTo(1.331, 0.0001));
    expect(DifficultyManager.multiplierAt(240), closeTo(1.4641, 0.0001));
  });

  test('speed interpolates instead of snapping', () {
    final d = DifficultyManager();
    d.survivalTime = 59.9;
    d.update(0.05);
    expect(d.currentSpeed, closeTo(GameConfig.baseSpeed, 8));
    d.survivalTime = 60;
    d.update(0.016);
    expect(d.targetSpeed, closeTo(GameConfig.baseSpeed * 1.1, 0.2));
    expect(d.currentSpeed < d.targetSpeed, isTrue);
    for (int i = 0; i < 200; i++) {
      d.update(0.016);
    }
    expect(d.currentSpeed, closeTo(d.targetSpeed, 2.0));
  });

  test('EMP and Slow Time stack without resetting base difficulty', () {
    final d = DifficultyManager();
    d.survivalTime = 120;
    d.update(0.016);
    d.difficultyMultiplier = 1.21;
    d.currentSpeed = GameConfig.baseSpeed * 1.21;
    d.targetSpeed = d.currentSpeed;
    d.setPowerModifiers(slowTime: true, emp: true);
    for (int i = 0; i < 40; i++) {
      d.update(0.016);
    }
    expect(d.empMultiplier, closeTo(0, 0.05));
    expect(d.effectiveSpeed, closeTo(0, 5));
    d.setPowerModifiers(slowTime: true, emp: false);
    for (int i = 0; i < 50; i++) {
      d.update(0.016);
    }
    expect(d.effectiveSpeed, closeTo(d.currentSpeed * 0.5, 8));
    d.setPowerModifiers(slowTime: false, emp: false);
    for (int i = 0; i < 50; i++) {
      d.update(0.016);
    }
    expect(d.effectiveSpeed, closeTo(d.currentSpeed, 8));
    expect(d.currentSpeed, greaterThan(GameConfig.baseSpeed));
  });
}
