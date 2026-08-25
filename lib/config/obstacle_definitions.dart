import 'package:flutter/material.dart';
import 'game_config.dart';

/// Obstacle material types.
enum ObstacleMaterial { metal, energy, crystal, asteroid, laser, electric }

/// Extension to get color for each material.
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
}

/// Obstacle type identifiers.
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

/// Movement pattern for an obstacle.
enum MovementPattern { stationary, verticalOscillate, horizontalOscillate, rotate, drift }

/// Full definition for an obstacle type.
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
  });
}

/// Central registry for all obstacle types.
class ObstacleDefinitions {
  ObstacleDefinitions._();

  static final List<ObstacleDefinition> all = [
    const ObstacleDefinition(
      type: ObstacleType.basicWall,
      name: 'Basic Wall',
      material: ObstacleMaterial.metal,
      spawnWeight: 15,
      minPhase: 0.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.gapWall,
      name: 'Gap Wall',
      material: ObstacleMaterial.metal,
      spawnWeight: 15,
      minPhase: 0.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.doubleGap,
      name: 'Double Gap',
      material: ObstacleMaterial.metal,
      spawnWeight: 12,
      minPhase: 20.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.alternatingGap,
      name: 'Alternating Gap',
      material: ObstacleMaterial.metal,
      spawnWeight: 10,
      minPhase: 60.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.laserGate,
      name: 'Laser Gate',
      material: ObstacleMaterial.laser,
      spawnWeight: 10,
      minPhase: 20.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.rotatingBar,
      name: 'Rotating Bar',
      material: ObstacleMaterial.metal,
      speedMultiplier: 0.8,
      movement: MovementPattern.rotate,
      spawnWeight: 8,
      minPhase: 60.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.movingPiston,
      name: 'Moving Piston',
      material: ObstacleMaterial.metal,
      movement: MovementPattern.verticalOscillate,
      spawnWeight: 8,
      minPhase: 60.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.asteroidCluster,
      name: 'Asteroid Cluster',
      material: ObstacleMaterial.asteroid,
      speedMultiplier: 0.7,
      movement: MovementPattern.drift,
      spawnWeight: 10,
      minPhase: 20.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.energyMine,
      name: 'Energy Mine',
      material: ObstacleMaterial.energy,
      speedMultiplier: 0.5,
      spawnWeight: 8,
      minPhase: 60.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.electricField,
      name: 'Electric Field',
      material: ObstacleMaterial.electric,
      spawnWeight: 7,
      minPhase: 120.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.splitWall,
      name: 'Split Wall',
      material: ObstacleMaterial.metal,
      movement: MovementPattern.horizontalOscillate,
      spawnWeight: 7,
      minPhase: 120.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.zigzagBarrier,
      name: 'Zigzag Barrier',
      material: ObstacleMaterial.metal,
      spawnWeight: 6,
      minPhase: 120.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.narrowWindow,
      name: 'Narrow Window',
      material: ObstacleMaterial.metal,
      spawnWeight: 5,
      minPhase: 120.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.breakableWall,
      name: 'Breakable Wall',
      destructible: true,
      defaultHealth: 2,
      material: ObstacleMaterial.crystal,
      spawnWeight: 10,
      minPhase: 60.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboBasicLaser,
      name: 'Combo: Basic + Laser',
      material: ObstacleMaterial.metal,
      spawnWeight: 5,
      minPhase: 120.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboAsteroidPiston,
      name: 'Combo: Asteroid + Piston',
      material: ObstacleMaterial.asteroid,
      spawnWeight: 4,
      minPhase: 120.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboRotatingCoins,
      name: 'Combo: Rotating + Coins',
      material: ObstacleMaterial.metal,
      movement: MovementPattern.rotate,
      spawnWeight: 4,
      minPhase: 60.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboBreakableMine,
      name: 'Combo: Breakable + Mine',
      destructible: true,
      defaultHealth: 1,
      material: ObstacleMaterial.crystal,
      spawnWeight: 3,
      minPhase: 120.0,
    ),
    const ObstacleDefinition(
      type: ObstacleType.comboElectricBarrier,
      name: 'Combo: Electric + Barrier',
      material: ObstacleMaterial.electric,
      spawnWeight: 3,
      minPhase: 240.0,
    ),
  ];

  static final Map<ObstacleType, ObstacleDefinition> _byType = {
    for (final o in all) o.type: o,
  };

  static ObstacleDefinition forType(ObstacleType type) => _byType[type]!;

  /// Get weighted-random type for current survival time (phase).
  static ObstacleDefinition randomForPhase(double survivalTime) {
    final eligible = all.where((o) => survivalTime >= o.minPhase).toList();
    final totalWeight = eligible.fold<int>(0, (sum, o) => sum + o.spawnWeight);
    var roll = (DateTime.now().microsecondsSinceEpoch % totalWeight).toInt();
    for (final o in eligible) {
      roll -= o.spawnWeight;
      if (roll <= 0) return o;
    }
    return eligible.last;
  }
}
