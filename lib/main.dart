import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/managers/storage_manager.dart';
import 'ui/home_screen.dart';
import 'ui/game_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/tutorial_screen.dart';
import 'ui/records_screen.dart';
import 'config/game_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const SpaceSurvivalApp());
}

class SpaceSurvivalApp extends StatelessWidget {
  const SpaceSurvivalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Space Survival',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: GameConfig.colorBgDeep,
        sliderTheme: SliderThemeData(
          activeTrackColor: GameConfig.colorShipEngine,
          thumbColor: GameConfig.colorShipEngine,
        ),
      ),
      home: const AppRoot(),
    );
  }
}

enum AppView { splash, home, tutorial, game, settings, records }

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  AppView _view = AppView.splash;
  AppView _returnTo = AppView.home;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await StorageManager.instance.load();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _view = AppView.home);
  }

  void _play() {
    final first = !StorageManager.instance.tutorialSeen;
    setState(() => _view = first ? AppView.tutorial : AppView.game);
  }

  Future<void> _finishTutorial() async {
    await StorageManager.instance.markTutorialSeen();
    if (!mounted) return;
    setState(() => _view = AppView.game);
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    switch (_view) {
      case AppView.splash:
        child = const _Splash();
        break;
      case AppView.home:
        child = HomeScreen(
          onPlay: _play,
          onSettings: () {
            _returnTo = AppView.home;
            setState(() => _view = AppView.settings);
          },
          onHelp: () => setState(() => _view = AppView.tutorial),
          onRecords: () => setState(() => _view = AppView.records),
        );
        break;
      case AppView.tutorial:
        child = TutorialScreen(
          onDone: _finishTutorial,
          onSkip: _finishTutorial,
        );
        break;
      case AppView.game:
        child = GameScreen(
          onHome: () => setState(() => _view = AppView.home),
        );
        break;
      case AppView.settings:
        child = SettingsScreen(
          onBack: () => setState(() => _view = _returnTo),
        );
        break;
      case AppView.records:
        child = RecordsScreen(onBack: () => setState(() => _view = AppView.home));
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: KeyedSubtree(key: ValueKey(_view), child: child),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: GameConfig.colorBgDeep,
      body: Center(
        child: Text(
          'SPACE SURVIVAL',
          style: TextStyle(
            fontSize: 22,
            letterSpacing: 6,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
