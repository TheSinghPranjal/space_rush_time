import 'package:flutter/material.dart';
import 'game_config.dart';

enum PowerRarity { common, uncommon, rare, veryRare }

enum PowerType {
  magnet,
  gun,
  invisibility,
  slowTime,
  shield,
  doubleScore,
  coinMultiplier,
  empFreeze,
  turboCollect,
  phaseDash,
}

enum PowerConflictResolution { bothActive, priorityWins, preventSecond }

class PowerConflict {
  final PowerType a;
  final PowerType b;
  final PowerConflictResolution resolution;
  const PowerConflict(this.a, this.b, this.resolution);
}

class PowerDefinition {
  final PowerType type;
  final String name;
  final String subtitle;
  final String iconChar;
  final Color color;
  final Color glowColor;
  final PowerRarity rarity;
  final double duration;
  final bool stacksWithOthers;
  final double scoreModifier;
  final double coinModifier;
  final double movementModifier;
  final bool ignoresCollision;
  final bool absorbsHit;

  const PowerDefinition({
    required this.type,
    required this.name,
    required this.subtitle,
    required this.iconChar,
    required this.color,
    required this.glowColor,
    required this.rarity,
    required this.duration,
    this.stacksWithOthers = true,
    this.scoreModifier = 1,
    this.coinModifier = 1,
    this.movementModifier = 1,
    this.ignoresCollision = false,
    this.absorbsHit = false,
  });
}

class PowerDefinitions {
  PowerDefinitions._();

  static final List<PowerDefinition> all = [
    const PowerDefinition(
      type: PowerType.magnet,
      name: 'MAGNET',
      subtitle: 'Attracts coins',
      iconChar: 'M',
      color: GameConfig.colorMagnet,
      glowColor: Color(0x4000E5FF),
      rarity: PowerRarity.common,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.shield,
      name: 'SHIELD',
      subtitle: 'Blocks one hit',
      iconChar: 'S',
      color: GameConfig.colorShield,
      glowColor: Color(0x4000BFA5),
      rarity: PowerRarity.common,
      duration: GameConfig.powerUpDuration,
      absorbsHit: true,
    ),
    const PowerDefinition(
      type: PowerType.gun,
      name: 'GUN',
      subtitle: 'Auto-fire bullets',
      iconChar: 'G',
      color: GameConfig.colorGun,
      glowColor: Color(0x40FF6D00),
      rarity: PowerRarity.uncommon,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.slowTime,
      name: 'SLOW TIME',
      subtitle: 'Obstacles slowed 50%',
      iconChar: 'T',
      color: GameConfig.colorSlowTime,
      glowColor: Color(0x407C4DFF),
      rarity: PowerRarity.uncommon,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.invisibility,
      name: 'INVISIBILITY',
      subtitle: 'Phase through obstacles',
      iconChar: 'I',
      color: GameConfig.colorInvisibility,
      glowColor: Color(0x4000E676),
      rarity: PowerRarity.uncommon,
      duration: GameConfig.powerUpDuration,
      ignoresCollision: true,
    ),
    const PowerDefinition(
      type: PowerType.doubleScore,
      name: 'DOUBLE SCORE',
      subtitle: '2× score & coins',
      iconChar: '×2',
      color: GameConfig.colorDoubleScore,
      glowColor: Color(0x40FFD600),
      rarity: PowerRarity.rare,
      duration: GameConfig.powerUpDuration,
      scoreModifier: 2,
    ),
    const PowerDefinition(
      type: PowerType.coinMultiplier,
      name: 'COIN ×3',
      subtitle: '3× coin value',
      iconChar: '×3',
      color: GameConfig.colorCoinMultiplier,
      glowColor: Color(0x40FFAB00),
      rarity: PowerRarity.rare,
      duration: GameConfig.powerUpDuration,
      coinModifier: 3,
    ),
    const PowerDefinition(
      type: PowerType.empFreeze,
      name: 'EMP FREEZE',
      subtitle: 'Freezes all obstacles',
      iconChar: 'E',
      color: GameConfig.colorEmp,
      glowColor: Color(0x40D500F9),
      rarity: PowerRarity.rare,
      duration: GameConfig.empDuration,
    ),
    const PowerDefinition(
      type: PowerType.turboCollect,
      name: 'TURBO COLLECT',
      subtitle: 'Expanded pickup radius',
      iconChar: 'C',
      color: GameConfig.colorTurboCollect,
      glowColor: Color(0x40FF6E40),
      rarity: PowerRarity.veryRare,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.phaseDash,
      name: 'PHASE DASH',
      subtitle: 'Short invulnerable dash',
      iconChar: 'P',
      color: GameConfig.colorPhaseDash,
      glowColor: Color(0x40B3E5FC),
      rarity: PowerRarity.veryRare,
      duration: GameConfig.phaseDashDuration,
      movementModifier: GameConfig.phaseDashMoveBonus,
      ignoresCollision: true,
    ),
  ];

  static final Map<PowerType, PowerDefinition> _byType = {
    for (final p in all) p.type: p,
  };

  static PowerDefinition forType(PowerType type) => _byType[type]!;

  static final List<PowerConflict> conflicts = [
    const PowerConflict(
      PowerType.slowTime,
      PowerType.empFreeze,
      PowerConflictResolution.priorityWins,
    ),
    const PowerConflict(
      PowerType.shield,
      PowerType.invisibility,
      PowerConflictResolution.bothActive,
    ),
    const PowerConflict(
      PowerType.phaseDash,
      PowerType.invisibility,
      PowerConflictResolution.preventSecond,
    ),
  ];

  static double rarityWeight(PowerRarity rarity, {double survivalTime = 0}) {
    final rareBoost = (survivalTime / 180.0).clamp(0.0, 1.0) * 6.0;
    switch (rarity) {
      case PowerRarity.common:
        return GameConfig.rarityWeights['common']!;
      case PowerRarity.uncommon:
        return GameConfig.rarityWeights['uncommon']!;
      case PowerRarity.rare:
        return GameConfig.rarityWeights['rare']! + rareBoost;
      case PowerRarity.veryRare:
        return GameConfig.rarityWeights['very_rare']! + rareBoost * 0.25;
    }
  }

  static List<PowerType> introOrder(int runsPlayed) {
    if (runsPlayed <= 0) return [PowerType.magnet];
    if (runsPlayed == 1) return [PowerType.magnet, PowerType.gun, PowerType.shield];
    if (runsPlayed == 2) {
      return [
        PowerType.magnet,
        PowerType.gun,
        PowerType.shield,
        PowerType.slowTime,
      ];
    }
    return PowerType.values;
  }
}
