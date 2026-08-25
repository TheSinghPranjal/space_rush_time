import '../../config/game_config.dart';

/// Manages difficulty progression and centralized speed stacking.
///
/// baseSpeed → difficultyMultiplier → slowTime → EMP → effectiveSpeed
class DifficultyManager {
  double survivalTime = 0;
  double baseSpeed = GameConfig.baseSpeed;
  double currentSpeed = GameConfig.baseSpeed;
  double targetSpeed = GameConfig.baseSpeed;
  double difficultyMultiplier = 1.0;
  double maxSpeedReached = GameConfig.baseSpeed;
  double displayedMultiplier = 1.0;

  double _slowTarget = 1.0;
  double _empTarget = 1.0;
  double slowTimeMultiplier = 1.0;
  double empMultiplier = 1.0;

  static const double _speedTransitionDuration = GameConfig.speedTransitionDuration;
  double _speedTransitionTimer = GameConfig.speedTransitionDuration;
  bool justHitSpeedMilestone = false;
  int lastMilestoneIndex = 0;

  int get currentPhase {
    if (survivalTime < GameConfig.phase1End) return 1;
    if (survivalTime < GameConfig.phase2End) return 2;
    if (survivalTime < GameConfig.phase3End) return 3;
    if (survivalTime < GameConfig.phase4End) return 4;
    return 5;
  }

  /// Difficulty speed before temporary power modifiers.
  double get currentDifficultySpeed => currentSpeed;

  /// Final world obstacle speed after Slow Time and EMP.
  double get effectiveSpeed => currentSpeed * slowTimeMultiplier * empMultiplier;

  /// Coin / power-up / background speed: Slow Time applies, EMP does not.
  double get collectibleSpeed => currentSpeed * slowTimeMultiplier;

  double get targetDifficultyMultiplier {
    final intervals = (survivalTime / GameConfig.speedIncreaseInterval).floor();
    var mult = 1.0;
    for (int i = 0; i < intervals; i++) {
      mult *= (1.0 + GameConfig.speedIncreasePercent);
    }
    if (GameConfig.speedCapEnabled && mult > GameConfig.maxSpeedMultiplier) {
      return GameConfig.maxSpeedMultiplier;
    }
    return mult;
  }

  /// Uncapped theoretical multiplier for debug / tests.
  static double multiplierAt(double seconds) {
    final intervals = (seconds / GameConfig.speedIncreaseInterval).floor();
    var mult = 1.0;
    for (int i = 0; i < intervals; i++) {
      mult *= (1.0 + GameConfig.speedIncreasePercent);
    }
    return mult;
  }

  void setPowerModifiers({required bool slowTime, required bool emp}) {
    _slowTarget = slowTime ? GameConfig.slowTimeMultiplier : 1.0;
    _empTarget = emp ? GameConfig.empMultiplier : 1.0;
  }

  void update(double dt) {
    survivalTime += dt;
    justHitSpeedMilestone = false;

    final newMultiplier = targetDifficultyMultiplier;
    if ((newMultiplier - difficultyMultiplier).abs() > 0.0001) {
      difficultyMultiplier = newMultiplier;
      targetSpeed = baseSpeed * difficultyMultiplier;
      _speedTransitionTimer = 0;
      final idx = (survivalTime / GameConfig.speedIncreaseInterval).floor();
      if (idx > lastMilestoneIndex) {
        lastMilestoneIndex = idx;
        justHitSpeedMilestone = true;
        displayedMultiplier = newMultiplier;
      }
    }

    if (_speedTransitionTimer < _speedTransitionDuration) {
      _speedTransitionTimer += dt;
      final t = (_speedTransitionTimer / _speedTransitionDuration).clamp(0.0, 1.0);
      currentSpeed = _lerp(currentSpeed, targetSpeed, _smoothStep(t));
    } else {
      currentSpeed += (targetSpeed - currentSpeed) * dt * 3;
    }

    // Ease power modifiers (ease-out slow, ease-in return).
    slowTimeMultiplier = _approach(slowTimeMultiplier, _slowTarget, dt);
    empMultiplier = _approach(empMultiplier, _empTarget, dt);

    if (effectiveSpeed > maxSpeedReached) {
      maxSpeedReached = effectiveSpeed;
    }
  }

  double _approach(double current, double target, double dt) {
    if (target < current) {
      // slowing: ease-out
      return current + (target - current) * (1 - _exp(-GameConfig.powerSpeedEaseRate * 1.4 * dt));
    }
    // returning: ease-in-ish
    return current + (target - current) * (1 - _exp(-GameConfig.powerSpeedEaseRate * dt));
  }

  double _exp(double x) {
    // cheap e^x via series for small x
    var r = 1.0;
    var term = 1.0;
    for (int i = 1; i <= 6; i++) {
      term *= x / i;
      r += term;
    }
    return r;
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  double _smoothStep(double t) => t * t * (3 - 2 * t);

  double spawnInterval({double intensityScale = 1.0}) {
    final base = GameConfig.obstacleSpawnIntervalBase;
    final reduction = survivalTime * 0.0045;
    final raw = (base - reduction).clamp(GameConfig.obstacleSpawnIntervalMin, base);
    return raw * intensityScale;
  }

  bool get combosEnabled => currentPhase >= 4;

  void reset() {
    survivalTime = 0;
    currentSpeed = GameConfig.baseSpeed;
    targetSpeed = GameConfig.baseSpeed;
    difficultyMultiplier = 1.0;
    slowTimeMultiplier = 1.0;
    empMultiplier = 1.0;
    _slowTarget = 1.0;
    _empTarget = 1.0;
    maxSpeedReached = GameConfig.baseSpeed;
    _speedTransitionTimer = _speedTransitionDuration;
    justHitSpeedMilestone = false;
    lastMilestoneIndex = 0;
    displayedMultiplier = 1.0;
  }
}
