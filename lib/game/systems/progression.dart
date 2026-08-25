import '../../config/power_definitions.dart';

enum AchievementTier { bronze, silver, gold, platinum }

class AchievementDef {
  final String id;
  final String title;
  final AchievementTier tier;
  final bool Function(AchievementContext ctx) check;

  const AchievementDef({
    required this.id,
    required this.title,
    required this.tier,
    required this.check,
  });
}

class AchievementContext {
  final double survivalTime;
  final int coins;
  final int destroyed;
  final int powersUsed;
  const AchievementContext({
    required this.survivalTime,
    required this.coins,
    required this.destroyed,
    required this.powersUsed,
  });
}

class AchievementSystem {
  final Set<String> unlocked = {};
  final List<String> justUnlocked = [];

  static final List<AchievementDef> all = [
    AchievementDef(
      id: 'survive_30',
      title: 'Survive 30 seconds',
      tier: AchievementTier.bronze,
      check: (c) => c.survivalTime >= 30,
    ),
    AchievementDef(
      id: 'coins_100',
      title: 'Collect 100 coins',
      tier: AchievementTier.silver,
      check: (c) => c.coins >= 100,
    ),
    AchievementDef(
      id: 'destroy_10',
      title: 'Destroy 10 segments',
      tier: AchievementTier.bronze,
      check: (c) => c.destroyed >= 10,
    ),
    AchievementDef(
      id: 'powers_5',
      title: 'Use 5 power-ups',
      tier: AchievementTier.silver,
      check: (c) => c.powersUsed >= 5,
    ),
    AchievementDef(
      id: 'survive_300',
      title: 'Survive 5 minutes',
      tier: AchievementTier.gold,
      check: (c) => c.survivalTime >= 300,
    ),
  ];

  void evaluate(AchievementContext ctx) {
    justUnlocked.clear();
    for (final a in all) {
      if (unlocked.contains(a.id)) continue;
      if (a.check(ctx)) {
        unlocked.add(a.id);
        justUnlocked.add(a.title);
      }
    }
  }
}

class Mission {
  final String id;
  final String title;
  final int target;
  int progress;
  final int Function(AchievementContext ctx) read;

  Mission({
    required this.id,
    required this.title,
    required this.target,
    required this.read,
    this.progress = 0,
  });

  bool get complete => progress >= target;
}

class MissionSystem {
  final List<Mission> active = [
    Mission(
      id: 'm_coins',
      title: 'Collect coins',
      target: 50,
      read: (c) => c.coins,
    ),
    Mission(
      id: 'm_magnet',
      title: 'Use Magnet',
      target: 3,
      read: (c) => c.powersUsed,
    ),
    Mission(
      id: 'm_survive',
      title: 'Survive',
      target: 90,
      read: (c) => c.survivalTime.floor(),
    ),
  ];

  void update(AchievementContext ctx) {
    for (final m in active) {
      final v = m.read(ctx);
      if (v > m.progress) m.progress = v.clamp(0, m.target);
    }
  }
}

/// Kept for future daily-challenge wiring without affecting endless play.
class DailyChallenge {
  final String title;
  final int target;
  const DailyChallenge({required this.title, required this.target});
}

PowerType? introPowerForRun(int runsPlayed) {
  final list = PowerDefinitions.introOrder(runsPlayed);
  return list.isEmpty ? null : list.first;
}
