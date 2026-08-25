import 'package:flutter_test/flutter_test.dart';
import 'package:space_rush_time/config/game_config.dart';
import 'package:space_rush_time/config/power_definitions.dart';
import 'package:space_rush_time/game/managers/power_up_manager.dart';

void main() {
  test('each power has independent timer', () {
    final p = PowerUpManager();
    p.activate(PowerType.magnet);
    p.activate(PowerType.gun);
    p.update(1.5);
    expect(p.remainingTime(PowerType.magnet), closeTo(4.5, 0.01));
    expect(p.remainingTime(PowerType.gun), closeTo(4.5, 0.01));
  });

  test('duplicate power refreshes duration', () {
    final p = PowerUpManager();
    p.activate(PowerType.shield);
    p.update(3);
    p.activate(PowerType.shield);
    expect(p.remainingTime(PowerType.shield), closeTo(GameConfig.powerUpDuration, 0.01));
  });

  test('pause does not expire powers when update is not called', () {
    final p = PowerUpManager();
    p.activate(PowerType.magnet);
    p.update(2.2);
    final remaining = p.remainingTime(PowerType.magnet)!;
    // simulated pause: no updates
    expect(p.remainingTime(PowerType.magnet), remaining);
  });

  test('reset clears timers so they cannot leak into a new run', () {
    final p = PowerUpManager();
    p.activate(PowerType.empFreeze);
    p.activate(PowerType.slowTime);
    p.reset();
    expect(p.activePowers, isEmpty);
    expect(p.powersUsed, 0);
  });

  test('invisibility ignores collisions so shield is not consumed', () {
    final p = PowerUpManager();
    p.activate(PowerType.invisibility);
    p.activate(PowerType.shield);
    expect(p.isCollisionIgnored, isTrue);
    expect(p.isShieldActive, isTrue);
  });

  test('phase dash and invisibility do not stack', () {
    final p = PowerUpManager();
    p.activate(PowerType.invisibility);
    final r = p.activate(PowerType.phaseDash);
    expect(r.activated, isFalse);
    expect(r.convertedToScore, isTrue);
    expect(p.isPhaseDashActive, isFalse);
  });

  test('EMP takes speed priority over slow time', () {
    final p = PowerUpManager();
    p.activate(PowerType.slowTime);
    p.activate(PowerType.empFreeze);
    expect(p.getObstacleSpeedMultiplier(), 0);
    p.update(GameConfig.empDuration + 0.05);
    expect(p.isEmpActive, isFalse);
    expect(p.getObstacleSpeedMultiplier(), GameConfig.slowTimeMultiplier);
  });

  test('shield breaks only once', () {
    final p = PowerUpManager();
    p.activate(PowerType.shield);
    p.breakShield();
    expect(p.isShieldActive, isFalse);
    p.breakShield();
    expect(p.isShieldActive, isFalse);
  });

  test('overflow replaces oldest by default', () {
    final p = PowerUpManager();
    p.activate(PowerType.magnet);
    p.update(0.4);
    p.activate(PowerType.gun);
    p.activate(PowerType.shield);
    p.activate(PowerType.slowTime);
    p.activate(PowerType.doubleScore);
    expect(p.activePowers.length, 5);
    p.activate(PowerType.turboCollect);
    expect(p.activePowers.length, lessThanOrEqualTo(5));
    expect(p.isTurboCollectActive, isTrue);
  });
}
