import 'package:flutter/material.dart';
import 'game_config.dart';

enum ObstacleMaterial { metal, energy, crystal, asteroid, laser, electric }

extension ObstacleMaterialColor on ObstacleMaterial {
  Color get materialColor {
    switch (this) {
      case ObstacleMaterial.metal:
        return GameConfig.colorMetal;
      case ObstacleMaterial.energy:
        return GameConfig.colorEnergy;
      case ObstacleMaterial.crystal:
        return GameConfig.colorCrystal;
      case ObstacleMaterial.asteroid:
        return GameConfig.colorAsteroid;
      case ObstacleMaterial.laser:
        return GameConfig.colorLaser;
      case ObstacleMaterial.electric:
        return GameConfig.colorElectric;
    }
  }

  int get defaultHealth {
    switch (this) {
      case ObstacleMaterial.crystal:
        return 2;
      case ObstacleMaterial.metal:
        return 2;
      case ObstacleMaterial.asteroid:
        return 1;
      case ObstacleMaterial.energy:
        return 1;
      case ObstacleMaterial.laser:
        return 1;
      case ObstacleMaterial.electric:
        return 1;
    }
  }
}

enum ObstacleType {
  basicWall,
  gapWall,
  doubleGap,
  alternatingGap,
  laserGate,
  rotatingBar,
  movingPiston,
  asteroidCluster,
  energyMine,
  electricField,
  splitWall,
  zigzagBarrier,
  narrowWindow,
  breakableWall,
  comboBasicLaser,
  comboAsteroidPiston,
  comboRotatingCoins,
  comboBreakableMine,
  comboElectricBarrier,
}

enum MovementPattern {
  stationary,
  verticalOscillate,
  horizontalOscillate,
  rotate,
  drift,
}

enum PatternFamily {
  straight,
  shift,
  zigzag,
  split,
  pressure,
  breakable,
  moving,
  laser,
  asteroid,
  mixed,
}

class ObstacleDefinition {
  final ObstacleType type;
  final String name;
  final bool destructible;
  final int defaultHealth;
  final double speedMultiplier;
  final MovementPattern movement;
  final ObstacleMaterial material;
  final int spawnWeight;
  final double minPhase;
  final PatternFamily family;
  final int difficultyRating;

  const ObstacleDefinition({
    required this.type,
    required this.name,
    this.destructible = false,
    this.defaultHealth = 1,
    this.speedMultiplier = 1.0,
    this.movement = MovementPattern.stationary,
    this.material = ObstacleMaterial.metal,
    this.spawnWeight = 10,
    this.minPhase = 0.0,
    this.family = PatternFamily.straight,
    this.difficultyRating = 2,
  });
}

class ObstacleDefinitions {
  ObstacleDefinitions._();

  static final List<ObstacleDefinition> all = [
    const ObstacleDefinition(
      type: ObstacleType.basicWall,
      name: 'Basic Wall',
      material: ObstacleMaterial.metal,
      spawnWeight: 16,
      minPhase: 0.0,
      family: PatternFamily.straight,
      difficultyRating: 1,
    ),
    const ObstacleDefinition(
      type: ObstacleType.gapWall,
      name: 'Gap Wall',
      material: ObstacleMaterial.metal,
      spawnWeight: 16,
      minPhase: 0.0,
      family: PatternFamily.shift,
      difficultyRating: 2,
    ),
    const ObstacleDefinition(
      type: ObstacleType.doubleGap,
      name: 'Double Gap',
      material: ObstacleMaterial.metal,
      spawnWeight: 12,
      minPhase: 20.0,
      family: PatternFamily.straight,
      difficultyRating: 2,
    ),
    const ObstacleDefinition(
      type: ObstacleType.alternatingGap,
      name: 'Alternating Gap',
      material: ObstacleMaterial.metal,
      spawnWeight: 9,
      minPhase: 60.0,
      family: PatternFamily.shift,
      difficultyRating: 4,
    ),
    const ObstacleDefinition(
      type: ObstacleType.laserGate,
      name: 'Laser Gate',
      material: ObstacleMaterial.laser,
      spawnWeight: 10,
      minPhase: 20.0,
      family: PatternFamily.laser,
      difficultyRating: 3,
    ),
    const ObstacleDefinition(
      type: ObstacleType.rotatingBar,
      name: 'Rotating Bar',
      material: ObstacleMaterial.metal,
      speedMultiplier: 0.85,
      movement: MovementPattern.rotate,
      spawnWeight: 8,
      minPhase: 60.0,
      family: PatternFamily.moving,
      difficultyRating: 5,
    ),
    const ObstacleDefinition(
      type: ObstacleType.movingPiston,
      name: 'Moving Piston',
      material: ObstacleMaterial.metal,
      speedMultiplier: 0.95,
      movement: MovementPattern.verticalOscillate,
      spawnWeight: 8,
      minPhase: 60.0,
      family: PatternFamily.moving,
      difficultyRating: 5,
    ),
    const ObstacleDefinition(
      type: ObstacleType.asteroidCluster,
      name: 'Asteroid Cluster',
      material: ObstacleMaterial.asteroid,
      speedMultiplier: 1.05,
      movement: MovementPattern.drift,
      spawnWeight: 10,
      minPhase: 20.0,
      family: PatternFamily.asteroid,
      difficultyRating: 3,
    ),
    const ObstacleDefinition(
      type: ObstacleType.energyMine,
      name: 'Energy Mine',
      material: ObstacleMaterial.energy,
      speedMultiplier: 0.95,
      spawnWeight: 8,
      minPhase: 60.0,
      family: PatternFamily.pressure,
      difficultyRating: 4,
    ),
    const ObstacleDefinition(
      type: ObstacleType.electricField,
      name: 'Electric Field',
      material: ObstacleMaterial.electric,
      spawnWeight: 7,
      minPhase: 120.0,
      family: PatternFamily.pressure,
      difficultyRating: 6,
    ),
    const ObstacleDefinition(
      type: ObstacleType.splitWall,
      name: 'Split Wall',
      material: ObstacleMaterial.metal,
      movement: MovementPattern.horizontalOscillate,
      spawnWeight: 7,
      minPhase: 120.0,
      family: PatternFamily.split,
      difficultyRating: 6,
    ),
    const ObstacleDefinition(
      type: ObstacleType.zigzagBarrier,
      name: 'Zigzag Barrier',
      material: ObstacleMaterial.metal,
      spawnWeight: 6,
      minPhase: 120.0,
      family: PatternFamily.zigzag,
      difficultyRating: 7,
    ),
    const ObstacleDefinition(
      type: ObstacleType.narrowWindow,
      name: 'Narrow Window',
      material: ObstacleMaterial.metal,
      spawnWeight: 5,
      minPhase: 120.0,
      family: PatternFamily.pressure,
      difficultyRating: 7,
    ),
    const ObstacleDefinition(
      type: ObstacleType.breakableWall,
      name: 'Breakable Wall',
      destructible: true,
      defaultHealth: 2,
      material: ObstacleMaterial.crystal,
      spawnWeight: 10,
      minPhase: 60.0,
      family: PatternFamily.breakable,
      difficultyRating: 4,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboBasicLaser,
      name: 'Combo: Basic + Laser',
      material: ObstacleMaterial.metal,
      spawnWeight: 5,
      minPhase: 120.0,
      family: PatternFamily.mixed,
      difficultyRating: 7,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboAsteroidPiston,
      name: 'Combo: Asteroid + Piston',
      material: ObstacleMaterial.asteroid,
      spawnWeight: 4,
      minPhase: 120.0,
      family: PatternFamily.mixed,
      difficultyRating: 8,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboRotatingCoins,
      name: 'Combo: Rotating + Coins',
      material: ObstacleMaterial.metal,
      movement: MovementPattern.rotate,
      speedMultiplier: 0.85,
      spawnWeight: 4,
      minPhase: 60.0,
      family: PatternFamily.mixed,
      difficultyRating: 5,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboBreakableMine,
      name: 'Combo: Breakable + Mine',
      destructible: true,
      defaultHealth: 1,
      material: ObstacleMaterial.crystal,
      spawnWeight: 3,
      minPhase: 120.0,
      family: PatternFamily.mixed,
      difficultyRating: 8,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboElectricBarrier,
      name: 'Combo: Electric + Barrier',
      material: ObstacleMaterial.electric,
      spawnWeight: 3,
      minPhase: 240.0,
      family: PatternFamily.mixed,
      difficultyRating: 9,
    ),
  ];

  static final Map<ObstacleType, ObstacleDefinition> _byType = {
    for (final o in all) o.type: o,
  };

  static ObstacleDefinition forType(ObstacleType type) => _byType[type]!;

  static List<ObstacleDefinition> eligibleFor({
    required double survivalTime,
    required int maxRating,
    PatternFamily? avoidFamily,
    ObstacleType? avoidType,
    bool combos = true,
    bool beginner = false,
  }) {
    return all.where((o) {
      if (survivalTime < o.minPhase) return false;
      if (o.difficultyRating > maxRating) return false;
      if (!combos && o.family == PatternFamily.mixed) return false;
      if (beginner && o.difficultyRating > 3) return false;
      if (avoidType != null && o.type == avoidType) return false;
      if (avoidFamily != null && o.family == avoidFamily) return false;
      return true;
    }).toList();
  }

  static int maxRatingForTime(double survivalTime) {
    if (survivalTime < 20) return 2;
    if (survivalTime < 60) return 4;
    if (survivalTime < 120) return 6;
    if (survivalTime < 240) return 8;
    return 10;
  }
}
