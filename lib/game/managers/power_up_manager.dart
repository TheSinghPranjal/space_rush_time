import '../../config/game_config.dart';
import '../../config/power_definitions.dart';

enum PowerOverflowPolicy { reject, replaceOldest, convertToScore }

class ActivePower {
  final PowerType type;
  double remainingTime;
  final double totalTime;

  ActivePower({
    required this.type,
    required this.remainingTime,
    required this.totalTime,
  });

  double get fraction =>
      totalTime <= 0 ? 0 : (remainingTime / totalTime).clamp(0.0, 1.0);
  bool get isExpired => remainingTime <= 0;
  bool get isWarning => remainingTime <= GameConfig.powerUpWarningTime;
}

class PowerActivationResult {
  final bool activated;
  final bool convertedToScore;
  final PowerType? expired;
  const PowerActivationResult({
    required this.activated,
    this.convertedToScore = false,
    this.expired,
  });
}

class PowerUpManager {
  final Map<PowerType, ActivePower> activePowers = {};
  int powersUsed = 0;
  PowerOverflowPolicy overflowPolicy = PowerOverflowPolicy.replaceOldest;
  final List<PowerType> justExpired = [];
  final List<PowerType> justActivated = [];

  double get scoreMultiplier {
    var mult = 1.0;
    if (activePowers.containsKey(PowerType.doubleScore)) {
      mult *= GameConfig.doubleScoreMultiplier;
    }
    return mult;
  }

  /// Coin score = base × coinMultiplier × scoreMultiplier
  double get coinMultiplier {
    var mult = 1.0;
    if (activePowers.containsKey(PowerType.coinMultiplier)) {
      mult *= GameConfig.coinMultiplierValue;
    }
    if (activePowers.containsKey(PowerType.doubleScore)) {
      mult *= GameConfig.doubleScoreMultiplier;
    }
    return mult;
  }

  int get coinValue => (GameConfig.coinScore * coinMultiplier).round();

  int get displayedMultiplier {
    final v = (scoreMultiplier * (activePowers.containsKey(PowerType.coinMultiplier)
            ? GameConfig.coinMultiplierValue
            : 1))
        .round();
    return v < 1 ? 1 : v;
  }

  bool get isMagnetActive => activePowers.containsKey(PowerType.magnet);
  bool get isGunActive => activePowers.containsKey(PowerType.gun);
  bool get isInvisibleActive =>
      activePowers.containsKey(PowerType.invisibility);
  bool get isSlowTimeActive => activePowers.containsKey(PowerType.slowTime);
  bool get isShieldActive => activePowers.containsKey(PowerType.shield);
  bool get isEmpActive => activePowers.containsKey(PowerType.empFreeze);
  bool get isTurboCollectActive =>
      activePowers.containsKey(PowerType.turboCollect);
  bool get isPhaseDashActive => activePowers.containsKey(PowerType.phaseDash);
  bool get isDoubleScoreActive =>
      activePowers.containsKey(PowerType.doubleScore);
  bool get isCoinMultiplierActive =>
      activePowers.containsKey(PowerType.coinMultiplier);

  bool get isCollisionIgnored => isInvisibleActive || isPhaseDashActive;

  double get magnetRadius =>
      isMagnetActive ? GameConfig.coinMagnetRadius : 0;

  double get turboCollectExtraRadius =>
      isTurboCollectActive ? GameConfig.coinTurboCollectRadius : 0;

  double get moveSmoothingScale =>
      isPhaseDashActive ? GameConfig.phaseDashMoveBonus : 1.0;

  PowerActivationResult activate(PowerType type) {
    justActivated.clear();
    final def = PowerDefinitions.forType(type);

    for (final conflict in PowerDefinitions.conflicts) {
      if (conflict.resolution != PowerConflictResolution.preventSecond) {
        continue;
      }
      if (conflict.a == type && activePowers.containsKey(conflict.b)) {
        return const PowerActivationResult(
          activated: false,
          convertedToScore: true,
        );
      }
      if (conflict.b == type && activePowers.containsKey(conflict.a)) {
        return const PowerActivationResult(
          activated: false,
          convertedToScore: true,
        );
      }
    }

    PowerType? replaced;
    if (!activePowers.containsKey(type) &&
        activePowers.length >= GameConfig.maxActivePowers) {
      switch (overflowPolicy) {
        case PowerOverflowPolicy.reject:
          return const PowerActivationResult(
            activated: false,
            convertedToScore: true,
          );
        case PowerOverflowPolicy.convertToScore:
          return const PowerActivationResult(
            activated: false,
            convertedToScore: true,
          );
        case PowerOverflowPolicy.replaceOldest:
          PowerType? oldest;
          var oldestTime = double.infinity;
          for (final e in activePowers.entries) {
            if (e.value.remainingTime < oldestTime) {
              oldestTime = e.value.remainingTime;
              oldest = e.key;
            }
          }
          if (oldest != null) {
            activePowers.remove(oldest);
            replaced = oldest;
          }
      }
    }

    activePowers[type] = ActivePower(
      type: type,
      remainingTime: def.duration,
      totalTime: def.duration,
    );
    powersUsed++;
    justActivated.add(type);
    return PowerActivationResult(activated: true, expired: replaced);
  }

  void update(double dt) {
    justExpired.clear();
    justActivated.clear();
    final expired = <PowerType>[];
    for (final entry in activePowers.entries) {
      entry.value.remainingTime -= dt;
      if (entry.value.isExpired) expired.add(entry.key);
    }
    for (final type in expired) {
      activePowers.remove(type);
      justExpired.add(type);
    }
  }

  double getObstacleSpeedMultiplier() {
    if (isEmpActive) return GameConfig.empMultiplier;
    if (isSlowTimeActive) return GameConfig.slowTimeMultiplier;
    return 1.0;
  }

  void breakShield() {
    activePowers.remove(PowerType.shield);
    justExpired.add(PowerType.shield);
  }

  double? remainingTime(PowerType type) => activePowers[type]?.remainingTime;

  List<ActivePower> get hudEntries => activePowers.values.toList();

  bool shouldFire(double timeSinceLastShot) {
    return isGunActive && timeSinceLastShot >= GameConfig.gunFireInterval;
  }

  void reset() {
    activePowers.clear();
    powersUsed = 0;
    justExpired.clear();
    justActivated.clear();
  }
}
