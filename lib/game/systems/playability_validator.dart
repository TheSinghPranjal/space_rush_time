import '../../config/game_config.dart';
import '../../config/obstacle_definitions.dart';

/// Result of validating a candidate obstacle pattern.
class ValidationResult {
  final bool playable;
  final double gapX;
  final double gapWidth;
  final double requiredMove;
  final double availableTime;
  final double maxReachable;
  final String reason;

  const ValidationResult({
    required this.playable,
    this.gapX = 0,
    this.gapWidth = 0,
    this.requiredMove = 0,
    this.availableTime = 0,
    this.maxReachable = 0,
    this.reason = '',
  });

  static const invalid = ValidationResult(playable: false, reason: 'no-gap');
}

/// Dedicated fairness layer. Only validated patterns may spawn.
class ObstaclePatternValidator {
  const ObstaclePatternValidator();

  double reactionBuffer(double survivalTime) {
    final t = (survivalTime / 240.0).clamp(0.0, 1.0);
    return GameConfig.reactionBufferBase -
        (GameConfig.reactionBufferBase - GameConfig.reactionBufferMin) * t;
  }

  double minGapWidth({bool beginner = false, bool narrow = false}) {
    final hit = GameConfig.shipWidth - GameConfig.shipHitboxShrink * 2;
    final base = hit + GameConfig.safetyMargin;
    if (narrow) return GameConfig.narrowWindowMinGap.clamp(base, 400);
    if (beginner) return base + 18;
    return base;
  }

  /// Maximum horizontal distance the ship can cover before the obstacle
  /// reaches the collision band.
  double maxReachableDistance({
    required double obstacleSpeed,
    required double distanceToShip,
    required double survivalTime,
  }) {
    if (obstacleSpeed <= 1) return 10000;
    final available = (distanceToShip / obstacleSpeed) - reactionBuffer(survivalTime);
    if (available <= 0) return 0;
    return GameConfig.shipMaxHorizontalSpeed * available;
  }

  ValidationResult validateGap({
    required double gapX,
    required double gapWidth,
    required double shipX,
    required double previousGapX,
    required double obstacleSpeed,
    required double distanceToShip,
    required double survivalTime,
    required double screenWidth,
    bool beginner = false,
    bool narrow = false,
  }) {
    final minGap = minGapWidth(beginner: beginner, narrow: narrow);
    if (gapWidth + 0.5 < minGap) {
      return ValidationResult(
        playable: false,
        gapX: gapX,
        gapWidth: gapWidth,
        reason: 'gap-too-small',
      );
    }
    if (gapX < GameConfig.shipEdgeBuffer + minGap / 2 ||
        gapX > screenWidth - GameConfig.shipEdgeBuffer - minGap / 2) {
      // Gap exists but is at an extreme edge — still playable if reachable.
    }

    final maxReach = maxReachableDistance(
      obstacleSpeed: obstacleSpeed,
      distanceToShip: distanceToShip,
      survivalTime: survivalTime,
    );
    final fromShip = (gapX - shipX).abs();
    final fromPrev = (gapX - previousGapX).abs();
    final required = fromShip > fromPrev ? fromPrev : fromShip;
    // Use the easier of (current ship) vs (previous gap continuity) — the
    // player will be near the previous gap when this obstacle arrives.
    final requiredMove = fromPrev < fromShip ? fromPrev : fromShip;

    if (requiredMove > maxReach + 8) {
      return ValidationResult(
        playable: false,
        gapX: gapX,
        gapWidth: gapWidth,
        requiredMove: requiredMove,
        availableTime: distanceToShip / (obstacleSpeed <= 0 ? 1 : obstacleSpeed),
        maxReachable: maxReach,
        reason: 'unreachable',
      );
    }

    return ValidationResult(
      playable: true,
      gapX: gapX,
      gapWidth: gapWidth,
      requiredMove: required,
      availableTime: distanceToShip / (obstacleSpeed <= 0 ? 1 : obstacleSpeed),
      maxReachable: maxReach,
    );
  }

  /// Scan occupied x-bands at a given row and find the largest safe gap.
  ValidationResult findBestGap({
    required List<({double left, double right})> occupied,
    required double shipX,
    required double previousGapX,
    required double obstacleSpeed,
    required double distanceToShip,
    required double survivalTime,
    required double screenWidth,
    bool beginner = false,
    bool narrow = false,
  }) {
    if (occupied.isEmpty) {
      return ValidationResult(
        playable: true,
        gapX: previousGapX,
        gapWidth: screenWidth,
      );
    }
    final bands = [...occupied]..sort((a, b) => a.left.compareTo(b.left));
    var cursor = 0.0;
    ValidationResult? best;
    void consider(double left, double right) {
      final width = right - left;
      final cx = (left + right) / 2;
      final result = validateGap(
        gapX: cx,
        gapWidth: width,
        shipX: shipX,
        previousGapX: previousGapX,
        obstacleSpeed: obstacleSpeed,
        distanceToShip: distanceToShip,
        survivalTime: survivalTime,
        screenWidth: screenWidth,
        beginner: beginner,
        narrow: narrow,
      );
      if (result.playable) {
        if (best == null || width > best!.gapWidth) best = result;
      }
    }

    for (final b in bands) {
      if (b.left > cursor) consider(cursor, b.left);
      if (b.right > cursor) cursor = b.right;
    }
    if (cursor < screenWidth) consider(cursor, screenWidth);

    return best ?? ValidationResult.invalid;
  }

  bool typeAllowedInPhase(ObstacleDefinition def, double survivalTime) {
    return survivalTime + 0.001 >= def.minPhase;
  }

  bool difficultyJumpOk(int previousRating, int nextRating) {
    return (nextRating - previousRating).abs() <= 4;
  }
}
