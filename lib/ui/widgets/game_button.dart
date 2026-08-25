import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/game_config.dart';

class GameButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final bool primary;
  final double width;

  const GameButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = GameConfig.colorShipEngine,
    this.primary = false,
    this.width = 220,
  });

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _down = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? 0.94 : 1,
        duration: const Duration(milliseconds: 90),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: widget.width,
          height: GameConfig.buttonHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: widget.primary
                ? LinearGradient(colors: [
                    widget.color,
                    GameConfig.colorShipEngineInner,
                  ])
                : null,
            color: widget.primary ? null : widget.color.withValues(alpha: enabled ? 0.16 : 0.06),
            borderRadius: BorderRadius.circular(GameConfig.buttonRadius),
            border: Border.all(
              color: widget.color.withValues(alpha: enabled ? 0.55 : 0.2),
            ),
            boxShadow: widget.primary
                ? [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.45),
                      blurRadius: _down ? 8 : 16,
                    ),
                  ]
                : null,
          ),
          child: Text(
            widget.label,
            style: AppTheme.button.copyWith(
              color: widget.primary ? Colors.white : widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmQuitRun(BuildContext context) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'quit',
    barrierColor: Colors.black54,
    pageBuilder: (context, a, b) {
      return Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(GameConfig.space24),
            decoration: AppTheme.panelDecoration(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('QUIT RUN?', style: AppTheme.heading),
                const SizedBox(height: GameConfig.space12),
                const Text(
                  'Your current run will be lost.',
                  style: AppTheme.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: GameConfig.space24),
                GameButton(
                  label: 'QUIT',
                  color: GameConfig.colorLaser,
                  onTap: () => Navigator.pop(context, true),
                ),
                const SizedBox(height: GameConfig.space12),
                GameButton(
                  label: 'CANCEL',
                  color: AppTheme.dim,
                  onTap: () => Navigator.pop(context, false),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result == true;
}
