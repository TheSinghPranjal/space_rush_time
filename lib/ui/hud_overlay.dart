import 'dart:math';
import 'package:flutter/material.dart';
import '../game/core/space_game.dart';
import '../config/game_config.dart';
import '../config/power_definitions.dart';

class HudOverlay extends StatefulWidget {
  final SpaceGame game;
  final VoidCallback onPause;

  const HudOverlay({super.key, required this.game, required this.onPause});

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> {
  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${game.score.score}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: GameConfig.colorHudText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            '⏱ ${game.score.formattedSurvivalTime}',
                            style: TextStyle(fontSize: 12, color: GameConfig.colorHudDim),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '🪙 ${game.score.coinCount}',
                            style: TextStyle(fontSize: 12, color: GameConfig.colorHudDim),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: widget.onPause,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Icon(
                      Icons.pause,
                      color: Colors.white.withValues(alpha: 0.8),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildActivePowers(game),
          ],
        ),
      ),
    );
  }

  Widget _buildActivePowers(SpaceGame game) {
    final activePowers = game.powers.hudEntries;
    if (activePowers.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: activePowers.length,
        itemBuilder: (context, index) {
          final power = activePowers[index];
          final def = PowerDefinitions.forType(power.type);
          final isWarning = power.isWarning;

          return AnimatedScale(
            scale: isWarning ? 1.0 + sin(DateTime.now().millisecondsSinceEpoch * 0.01) * 0.08 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: def.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: def.color.withValues(alpha: isWarning ? 0.8 : 0.4),
                  width: isWarning ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(def.iconChar, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 40,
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
                  const SizedBox(width: 4),
                  Text(
                    '${power.remainingTime.toStringAsFixed(1)}s',
                    style: TextStyle(
                      fontSize: 10,
                      color: isWarning ? def.color : GameConfig.colorHudDim,
                      fontWeight: isWarning ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
