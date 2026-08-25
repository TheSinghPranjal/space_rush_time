import 'package:flutter/material.dart';
import 'game_config.dart';

/// Rarity tiers for power-ups.
enum PowerRarity { common, uncommon, rare, veryRare }

/// Unique identifier for each power.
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

/// Conflicting power rules.
class PowerConflict {
  final PowerType a;
  final PowerType b;
  final PowerConflictResolution resolution;

  const PowerConflict(this.a, this.b, this.resolution);
}

enum PowerConflictResolution { bothActive, priorityWins, preventSecond }

/// Full definition for a power-up type.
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
  });
}

/// Central registry for all power-up definitions.
class PowerDefinitions {
  PowerDefinitions._();

  static final List<PowerDefinition> all = [
    const PowerDefinition(
      type: PowerType.magnet,
      name: 'MAGNET',
      subtitle: 'Attracts coins',
      iconChar: '🧲',
      color: GameConfig.colorMagnet,
      glowColor: Color(0x4000E5FF),
      rarity: PowerRarity.common,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.shield,
      name: 'SHIELD',
      subtitle: 'Blocks one hit',
      iconChar: '🛡',
      color: GameConfig.colorShield,
      glowColor: Color(0x4000BFA5),
      rarity: PowerRarity.common,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.gun,
      name: 'GUN',
      subtitle: 'Auto-fire bullets',
      iconChar: '🔫',
      color: GameConfig.colorGun,
      glowColor: Color(0x40FF6D00),
      rarity: PowerRarity.uncommon,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.slowTime,
      name: 'SLOW TIME',
      subtitle: 'Obstacles slowed 50%',
      iconChar: '⏱',
      color: GameConfig.colorSlowTime,
      glowColor: Color(0x407C4DFF),
      rarity: PowerRarity.uncommon,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.invisibility,
      name: 'INVISIBILITY',
      subtitle: 'Phase through obstacles',
      iconChar: '👻',
      color: GameConfig.colorInvisibility,
      glowColor: Color(0x4000E676),
      rarity: PowerRarity.uncommon,
      duration: GameConfig.powerUpDuration,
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
    ),
    const PowerDefinition(
      type: PowerType.empFreeze,
      name: 'EMP FREEZE',
      subtitle: 'Freezes all obstacles',
      iconChar: '⚡',
      color: GameConfig.colorEmp,
      glowColor: Color(0x40D500F9),
      rarity: PowerRarity.rare,
      duration: GameConfig.empDuration,
    ),
    const PowerDefinition(
      type: PowerType.turboCollect,
      name: 'TURBO COLLECT',
      subtitle: 'Expanded pickup radius',
      iconChar: '🌀',
      color: GameConfig.colorTurboCollect,
      glowColor: Color(0x40FF6E40),
      rarity: PowerRarity.veryRare,
      duration: GameConfig.powerUpDuration,
    ),
    const PowerDefinition(
      type: PowerType.phaseDash,
      name: 'PHASE DASH',
      subtitle: 'Short invulnerable dash',
      iconChar: '💫',
      color: GameConfig.colorPhaseDash,
      glowColor: Color(0x40B3E5FC),
      rarity: PowerRarity.veryRare,
      duration: GameConfig.phaseDashDuration,
    ),
  ];

  static final Map<PowerType, PowerDefinition> _byType = {
    for (final p in all) p.type: p,
  };

  static PowerDefinition forType(PowerType type) => _byType[type]!;

  /// Conflict matrix: what happens when two powers coexist.
  static final List<PowerConflict> conflicts = [
    PowerConflict(PowerType.slowTime, PowerType.empFreeze,
        PowerConflictResolution.priorityWins),
    PowerConflict(PowerType.shield, PowerType.invisibility,
        PowerConflictResolution.bothActive),
    PowerConflict(PowerType.phaseDash, PowerType.invisibility,
        PowerConflictResolution.preventSecond),
  ];

  /// Rarity weight lookup.
  static double rarityWeight(PowerRarity rarity) {
    switch (rarity) {
      case PowerRarity.common:
        return GameConfig.rarityWeights['common']!;
      case PowerRarity.uncommon:
        return GameConfig.rarityWeights['uncommon']!;
      case PowerRarity.rare:
        return GameConfig.rarityWeights['rare']!;
      case PowerRarity.veryRare:
        return GameConfig.rarityWeights['very_rare']!;
    }
  }
}
