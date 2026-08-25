import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../config/game_config.dart';
import '../../config/power_definitions.dart';
import '../../game/core/space_game.dart';

class HudOverlay extends StatelessWidget {
  final SpaceGame game;
  final VoidCallback onPause;

  const HudOverlay({super.key, required this.game, required this.onPause});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: GameConfig.space16,
          vertical: GameConfig.space8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('${game.score.score}', style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: GameConfig.colorHudText,
                          )),
                          if (game.powers.scoreMultiplier > 1) ...[
                            const SizedBox(width: 8),
                            _MultiplierChip('×${game.powers.scoreMultiplier.round()}'),
                          ],
                          if (game.powers.isCoinMultiplierActive) ...[
                            const SizedBox(width: 6),
                            _MultiplierChip('×${GameConfig.coinMultiplierValue}', color: GameConfig.colorCoinMultiplier),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            game.score.formattedSurvivalTime,
                            style: const TextStyle(fontSize: 12, color: GameConfig.colorHudDim, letterSpacing: 1),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'COINS ${game.score.coinCount}',
                            style: const TextStyle(fontSize: 12, color: GameConfig.colorHudDim, letterSpacing: 1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onPause,
                  onLongPress: kDebugMode
                      ? () {
                          game.debugOverlay = !game.debugOverlay;
                        }
                      : null,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Icon(Icons.pause, color: Colors.white.withValues(alpha: 0.85), size: 22),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ActivePowers(game: game),
          ],
        ),
      ),
    );
  }
}

class _MultiplierChip extends StatelessWidget {
  final String label;
  final Color color;
  const _MultiplierChip(this.label, {this.color = GameConfig.colorDoubleScore});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }
}

class _ActivePowers extends StatelessWidget {
  final SpaceGame game;
  const _ActivePowers({required this.game});

  @override
  Widget build(BuildContext context) {
    final items = game.powers.hudEntries;
    if (items.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final power = items[index];
          final def = PowerDefinitions.forType(power.type);
          final warn = power.isWarning;
          return AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: warn ? 0.75 + 0.25 * (((DateTime.now().millisecondsSinceEpoch ~/ 180) % 2)) : 1,
            child: Transform.scale(
              scale: warn ? 1.06 : 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: def.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: def.color.withValues(alpha: warn ? 0.9 : 0.4), width: warn ? 2 : 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(def.iconChar, style: TextStyle(color: def.color, fontWeight: FontWeight.w800, fontSize: 12)),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 36,
                      height: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: power.fraction,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation(def.color),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${power.remainingTime.toStringAsFixed(1)}s',
                      style: TextStyle(
                        fontSize: 10,
                        color: warn ? def.color : GameConfig.colorHudDim,
                        fontWeight: warn ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
