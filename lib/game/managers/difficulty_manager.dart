import '../../config/game_config.dart';

/// Manages difficulty progression and speed calculations.
class DifficultyManager {
  double survivalTime = 0;
  double baseSpeed = GameConfig.baseSpeed;
  double currentSpeed = GameConfig.baseSpeed;
  double targetSpeed = GameConfig.baseSpeed;
  double difficultyMultiplier = 1.0;
  double maxSpeedReached = GameConfig.baseSpeed;
  double slowTimeMultiplier = 1.0;
  double empMultiplier = 1.0;
  final double _speedTransitionDuration = GameConfig.speedTransitionDuration;
  double _speedTransitionTimer = 0;

  int get currentPhase {
    if (survivalTime < GameConfig.phase1End) return 1;
    if (survivalTime < GameConfig.phase2End) return 2;
    if (survivalTime < GameConfig.phase3End) return 3;
    if (survivalTime < GameConfig.phase4End) return 4;
    return 5;
  }

  double get effectiveSpeed {
    return currentSpeed * slowTimeMultiplier * empMultiplier;
  }

  double get targetDifficultyMultiplier {
    final intervals = (survivalTime / GameConfig.speedIncreaseInterval).floor();
    return _pow(1.0 + GameConfig.speedIncreasePercent, intervals);
  }

  void update(double dt) {
    survivalTime += dt;

    final newMultiplier = targetDifficultyMultiplier;
    if ((newMultiplier - difficultyMultiplier).abs() > 0.001) {
      difficultyMultiplier = newMultiplier;
      targetSpeed = baseSpeed * difficultyMultiplier;
      _speedTransitionTimer = 0;
    }

    if (_speedTransitionTimer < _speedTransitionDuration) {
      _speedTransitionTimer += dt;
      final t = (_speedTransitionTimer / _speedTransitionDuration).clamp(0.0, 1.0);
      final eased = _easeInOut(t);
      currentSpeed += (targetSpeed - currentSpeed) * eased * dt * 4;
    } else {
      currentSpeed += (targetSpeed - currentSpeed) * dt * 2;
    }

    if (effectiveSpeed > maxSpeedReached) {
      maxSpeedReached = effectiveSpeed;
    }
  }

  double _easeInOut(double t) {
    return t < 0.5 ? 2 * t * t : 1 - (-2 * t + 2) * (-2 * t + 2) / 2;
  }

  double _pow(double base, int exponent) {
    double result = 1.0;
    for (int i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }

  double get spawnInterval {
    final base = GameConfig.obstacleSpawnIntervalBase;
    final reduction = survivalTime * 0.005;
    return (base - reduction).clamp(GameConfig.obstacleSpawnIntervalMin, base);
  }

  int get availableObstacleTypes {
    switch (currentPhase) {
      case 1: return 2;
      case 2: return 6;
      case 3: return 10;
      case 4: return 14;
      default: return 19;
    }
  }

  bool get combosEnabled => currentPhase >= 4;

  void reset() {
    survivalTime = 0;
    currentSpeed = GameConfig.baseSpeed;
    targetSpeed = GameConfig.baseSpeed;
    difficultyMultiplier = 1.0;
    slowTimeMultiplier = 1.0;
    empMultiplier = 1.0;
    maxSpeedReached = GameConfig.baseSpeed;
    _speedTransitionTimer = 0;
  }
}
