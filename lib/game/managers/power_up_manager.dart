import '../../config/game_config.dart';
import '../../config/power_definitions.dart';

/// Represents one currently-active power instance.
class ActivePower {
  final PowerType type;
  double remainingTime;
  final double totalTime;

  ActivePower({
    required this.type,
    required this.remainingTime,
    required this.totalTime,
  });

  double get fraction => remainingTime / totalTime;
  bool get isExpired => remainingTime <= 0;
  bool get isWarning => remainingTime <= GameConfig.powerUpWarningTime;
}

/// Manages all active power-ups, timers, combinations, and conflicts.
class PowerUpManager {
  final Map<PowerType, ActivePower> activePowers = {};
  int powersUsed = 0;

  // Computed modifiers
  double get scoreMultiplier {
    double mult = 1.0;
    if (activePowers.containsKey(PowerType.doubleScore)) {
      mult *= GameConfig.doubleScoreMultiplier;
    }
    return mult;
  }

  double get coinMultiplier {
    double mult = 1.0;
    if (activePowers.containsKey(PowerType.coinMultiplier)) {
      mult *= GameConfig.coinMultiplierValue;
    }
    if (activePowers.containsKey(PowerType.doubleScore)) {
      mult *= GameConfig.doubleScoreMultiplier;
    }
    return mult;
  }

  int get coinValue {
    return (GameConfig.coinScore * coinMultiplier).round();
  }

  bool get isMagnetActive => activePowers.containsKey(PowerType.magnet);
  bool get isGunActive => activePowers.containsKey(PowerType.gun);
  bool get isInvisibleActive => activePowers.containsKey(PowerType.invisibility);
  bool get isSlowTimeActive => activePowers.containsKey(PowerType.slowTime);
  bool get isShieldActive => activePowers.containsKey(PowerType.shield);
  bool get isEmpActive => activePowers.containsKey(PowerType.empFreeze);
  bool get isTurboCollectActive => activePowers.containsKey(PowerType.turboCollect);
  bool get isPhaseDashActive => activePowers.containsKey(PowerType.phaseDash);
  bool get isDoubleScoreActive => activePowers.containsKey(PowerType.doubleScore);
  bool get isCoinMultiplierActive => activePowers.containsKey(PowerType.coinMultiplier);

  /// Whether the ship should ignore collision (invisibility or phase).
  bool get isCollisionIgnored =>
      isInvisibleActive || isPhaseDashActive;

  /// Magnet pickup radius.
  double get magnetRadius =>
      isMagnetActive ? GameConfig.coinMagnetRadius : 0;

  /// Turbo collect extra radius.
  double get turboCollectExtraRadius =>
      isTurboCollectActive ? GameConfig.coinTurboCollectRadius : 0;

  /// Activate a new power.
  void activate(PowerType type) {
    final def = PowerDefinitions.forType(type);
    final duration = def.duration;

    // Check conflicts
    for (final conflict in PowerDefinitions.conflicts) {
      if (conflict.a == type && activePowers.containsKey(conflict.b)) {
        if (conflict.resolution == PowerConflictResolution.priorityWins) {
          // New power takes priority
          activePowers.remove(conflict.b);
        } else if (conflict.resolution == PowerConflictResolution.preventSecond) {
          // Can't activate while other is active
          return;
        }
      }
      if (conflict.b == type && activePowers.containsKey(conflict.a)) {
        if (conflict.resolution == PowerConflictResolution.priorityWins) {
          // EMP beats Slow Time: keep existing, modify behavior
        } else if (conflict.resolution == PowerConflictResolution.preventSecond) {
          return;
        }
      }
    }

    // Refresh or add
    activePowers[type] = ActivePower(
      type: type,
      remainingTime: duration,
      totalTime: duration,
    );
    powersUsed++;
  }

  void update(double dt) {
    final expired = <PowerType>[];
    for (final entry in activePowers.entries) {
      entry.value.remainingTime -= dt;
      if (entry.value.isExpired) {
        expired.add(entry.key);
      }
    }
    for (final type in expired) {
      activePowers.remove(type);
    }
  }

  /// Whether the given obstacle speed multiplier should be applied
  /// based on the current power combination.
  double getObstacleSpeedMultiplier() {
    // EMP has highest priority
    if (isEmpActive) return GameConfig.empMultiplier;
    // Slow Time
    if (isSlowTimeActive) return GameConfig.slowTimeMultiplier;
    return 1.0;
  }

  /// Remove shield (after absorbing a hit).
  void breakShield() {
    activePowers.remove(PowerType.shield);
  }

  /// Get remaining time for a specific power (or null).
  double? remainingTime(PowerType type) => activePowers[type]?.remainingTime;

  /// Get all active powers for HUD display.
  List<ActivePower> get hudEntries => activePowers.values.toList();

  /// Whether gun should fire this frame (returns true on interval).
  bool shouldFire(double timeSinceLastShot) {
    return isGunActive && timeSinceLastShot >= GameConfig.gunFireInterval;
  }

  void reset() {
    activePowers.clear();
    powersUsed = 0;
  }
}
