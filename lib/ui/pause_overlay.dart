import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/game_config.dart';
import '../../config/power_definitions.dart';
import '../../game/core/space_game.dart';
import 'widgets/game_button.dart';

class PauseOverlay extends StatefulWidget {
  final SpaceGame game;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;
  final VoidCallback onSettings;

  const PauseOverlay({
    super.key,
    required this.game,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
    required this.onSettings,
  });

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 280))
        ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
      child: Container(
        color: Colors.black.withValues(alpha: 0.58),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('PAUSED', style: AppTheme.heading),
              const SizedBox(height: 8),
              const Text('TAP RESUME WHEN READY', style: AppTheme.caption),
              const SizedBox(height: 40),
              GameButton(label: 'RESUME', primary: true, onTap: widget.onResume),
              const SizedBox(height: 14),
              GameButton(
                label: 'RESTART',
                color: GameConfig.colorCoinMultiplier,
                onTap: widget.onRestart,
              ),
              const SizedBox(height: 14),
              GameButton(label: 'HOME', color: AppTheme.dim, onTap: widget.onHome),
              const SizedBox(height: 14),
              GameButton(
                label: 'SETTINGS',
                color: GameConfig.colorMagnet,
                onTap: widget.onSettings,
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final t in [
                      PowerType.magnet,
                      PowerType.gun,
                      PowerType.shield,
                      PowerType.slowTime,
                      PowerType.empFreeze,
                    ])
                      TextButton(
                        onPressed: () {
                          widget.game.debugActivate(t);
                          setState(() {});
                        },
                        child: Text(t.name, style: const TextStyle(fontSize: 11)),
                      ),
                    TextButton(
                      onPressed: widget.game.debugToggleInvuln,
                      child: const Text('INVULN', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
