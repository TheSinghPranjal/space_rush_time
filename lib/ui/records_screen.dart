import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/game_config.dart';
import '../../game/managers/storage_manager.dart';
import 'widgets/game_button.dart';

class RecordsScreen extends StatelessWidget {
  final VoidCallback onBack;
  const RecordsScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final s = StorageManager.instance;
    final mins = (s.bestTime / 60).floor();
    final secs = (s.bestTime % 60).floor();
    final time =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GameConfig.space24),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Text('RECORDS', style: AppTheme.heading),
                ],
              ),
              const SizedBox(height: 32),
              _row('BEST SCORE', '${s.bestScore}'),
              _row('BEST TIME', time),
              _row('MOST COINS', '${s.mostCoins}'),
              _row('MOST DESTROYED', '${s.mostDestroyed}'),
              _row('LIFETIME COINS', '${s.lifetimeCoins}'),
              _row('RUNS', '${s.runsPlayed}'),
              const Spacer(),
              GameButton(label: 'BACK', primary: true, onTap: onBack),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(k, style: AppTheme.caption),
          const Spacer(),
          Text(v, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}
