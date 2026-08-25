import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/game_config.dart';
import '../../game/managers/storage_manager.dart';
import 'widgets/game_button.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onBack;
  const SettingsScreen({super.key, required this.onBack});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final s = StorageManager.instance;

  Future<void> _save() async {
    await s.saveSettings();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(GameConfig.space24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                const Text('SETTINGS', style: AppTheme.heading),
              ],
            ),
            const SizedBox(height: 16),
            _toggle('Haptics', s.haptics, (v) {
              s.haptics = v;
              _save();
            }),
            _toggle('Music', s.music, (v) {
              s.music = v;
              _save();
            }),
            _toggle('Sound effects', s.sfx, (v) {
              s.sfx = v;
              _save();
            }),
            const SizedBox(height: 8),
            const Text('MASTER VOLUME', style: AppTheme.caption),
            Slider(
              value: s.masterVolume,
              onChanged: (v) {
                setState(() => s.masterVolume = v);
              },
              onChangeEnd: (_) => _save(),
            ),
            _toggle('High contrast', s.highContrast, (v) {
              s.highContrast = v;
              _save();
            }),
            _toggle('Reduced motion', s.reducedMotion, (v) {
              s.reducedMotion = v;
              _save();
            }),
            _toggle('Monochrome', s.monochrome, (v) {
              s.monochrome = v;
              _save();
            }),
            _toggle('Colorblind-friendly icons', s.colorblindSupport, (v) {
              s.colorblindSupport = v;
              _save();
            }),
            _toggle('Confirm before quitting a run', s.confirmQuit, (v) {
              s.confirmQuit = v;
              _save();
            }),
            const SizedBox(height: 12),
            const Text('EFFECT QUALITY', style: AppTheme.caption),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final q in EffectQuality.values)
                  ChoiceChip(
                    label: Text(q.name.toUpperCase()),
                    selected: s.effectQuality == q,
                    onSelected: (_) {
                      s.effectQuality = q;
                      _save();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('THEME', style: AppTheme.caption),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final t in VisualTheme.values)
                  ChoiceChip(
                    label: Text(t.name.toUpperCase()),
                    selected: s.visualTheme == t,
                    onSelected: (_) {
                      s.visualTheme = t;
                      s.monochrome = t == VisualTheme.monochrome;
                      _save();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 32),
            GameButton(label: 'BACK', primary: true, onTap: widget.onBack),
          ],
        ),
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      value: value,
      activeThumbColor: GameConfig.colorShipEngine,
      onChanged: onChanged,
    );
  }
}
