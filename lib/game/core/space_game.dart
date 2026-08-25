import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/power_definitions.dart';
import '../../config/obstacle_definitions.dart';
import '../entities/ship.dart';
import '../entities/obstacle.dart';
import '../entities/coin.dart';
import '../entities/power_up.dart';
import '../entities/bullet.dart';
import '../entities/particle.dart';
import '../managers/difficulty_manager.dart';
import '../managers/power_up_manager.dart';
import '../managers/score_manager.dart';
import '../managers/spawn_manager.dart';
import '../managers/collision_manager.dart';
import '../managers/audio_manager.dart';
import '../managers/haptic_manager.dart';
import '../managers/storage_manager.dart';
import '../systems/visual_effects.dart';
import '../systems/background.dart';
import '../systems/intensity_manager.dart';
import '../systems/floating_text.dart';
import 'game_state.dart';
import 'game_snapshot.dart';
import 'game_mode.dart';
import 'analytics_hook.dart';

class SpaceGame extends FlameGame {
  final GameStateMachine machine = GameStateMachine();
  GameState get gameState => machine.current;

  final GameMode mode = GameMode.endlessMode;
  final DifficultyManager difficulty = DifficultyManager();
  final PowerUpManager powers = PowerUpManager();
  final ScoreManager score = ScoreManager();
  final SpawnManager spawner = SpawnManager();
  final CollisionManager collisions = CollisionManager();
  final AudioManager audio = AudioManager();
  final HapticManager haptics = HapticManager();
  final AnalyticsHook analytics = AnalyticsHook();
  final VisualEffects vfx = VisualEffects();
  final Background background = Background();
  final IntensityManager intensity = IntensityManager();
  final StorageManager storage = StorageManager.instance;

  late Ship ship;
  final List<Obstacle> obstacles = [];
  final List<Coin> coins = [];
  final List<PowerUpEntity> powerUps = [];
  final List<Bullet> bullets = [];
  final List<Particle> particles = [];
  final List<FloatingText> floating = [];

  final List<Bullet> _bulletPool = [];
  final List<Coin> _coinPool = [];
  final List<PowerUpEntity> _powerUpPool = [];
  final List<Particle> _particlePool = [];

  double _gunFireTimer = 0;
  double _hudAcc = 0;
  double _exhaustAcc = 0;
  int _activePointer = -1;
  bool deathLocked = false;
  bool pauseQueued = false;
  bool debugOverlay = false;
  bool debugInvulnerable = false;
  GameSnapshot? lastSnapshot;

  VoidCallback? onHudChanged;
  VoidCallback? onPaused;
  VoidCallback? onGameOverReady;
  VoidCallback? onStateChanged;

  SpaceGame() {
    _initPools();
  }

  void _initPools() {
    for (int i = 0; i < GameConfig.poolBullets; i++) {
      _bulletPool.add(Bullet());
    }
    for (int i = 0; i < GameConfig.poolCoins; i++) {
      _coinPool.add(Coin());
    }
    for (int i = 0; i < GameConfig.poolPowerUps; i++) {
      _powerUpPool.add(PowerUpEntity());
    }
    for (int i = 0; i < GameConfig.poolParticles; i++) {
      _particlePool.add(Particle());
    }
  }

  @override
  Color backgroundColor() => GameConfig.colorBgDeep;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await storage.load();
    score.bindBest(storage.bestScore);
    audio.applySettings(
      sfx: storage.sfx,
      music: storage.music,
      volume: storage.masterVolume,
    );
    haptics.enabled = storage.haptics;
    vfx.reducedMotion = storage.reducedMotion;
    _createShip();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    spawner.setScreenSize(size.x, size.y);
    background.ensureSize(size.x, size.y);
    if (isLoaded) {
      ship.screenWidth = size.x;
      ship.y = size.y * GameConfig.shipYRatio;
    }
  }

  void _createShip() {
    final w = size.x <= 0 ? GameConfig.designWidth : size.x;
    final h = size.y <= 0 ? GameConfig.designHeight : size.y;
    ship = Ship(
      startX: w / 2,
      startY: h * GameConfig.shipYRatio,
      screenW: w,
    );
  }

  bool get acceptsMove =>
      gameState == GameState.playing && !deathLocked && !pauseQueued;

  void handlePointerDown(int pointer, double x, double y) {
    if (!acceptsMove) return;
    if (_activePointer != -1 && _activePointer != pointer) return;
    _activePointer = pointer;
    ship.moveTo(x);
  }

  void handlePointerMove(int pointer, double x, double y) {
    if (!acceptsMove) return;
    if (_activePointer != -1 && pointer != _activePointer) return;
    _activePointer = pointer;
    ship.moveTo(x);
  }

  void handlePointerUp(int pointer) {
    if (pointer == _activePointer) _activePointer = -1;
  }

  void handleTouch(double x, double y) {
    handlePointerMove(0, x, y);
  }

  void handleTouchEnd() => handlePointerUp(0);

  @override
  void update(double dt) {
    super.update(dt);
    dt = dt.clamp(0.0, 0.033);
    audio.update(dt);
    vfx.update(dt);
    collisions.update(dt);

    if (vfx.countdownFinished &&
        (gameState == GameState.countdown || gameState == GameState.resuming)) {
      final fromResume = gameState == GameState.resuming;
      vfx.countdownFinished = false;
      machine.trySet(GameState.playing);
      if (gameState == GameState.playing) {
        if (fromResume) {
          analytics.gameResumed(difficulty.survivalTime);
        } else {
          analytics.gameStarted();
          audio.play(AudioEvent.gameStart);
        }
        _notifyState();
      }
    }

    switch (gameState) {
      case GameState.menu:
        background.update(dt, 42);
        ship.update(dt);
        break;
      case GameState.countdown:
        background.update(dt, 48);
        ship.update(dt);
        break;
      case GameState.playing:
        final scale = pauseQueued ? vfx.pauseSlowdown.clamp(0.0, 1.0) : 1.0;
        _updatePlaying(dt * scale);
        if (pauseQueued && !vfx.pausing) {
          pauseQueued = false;
          machine.trySet(GameState.paused);
          analytics.gamePaused(difficulty.survivalTime);
          onPaused?.call();
          _notifyState();
        }
        break;
      case GameState.paused:
        break;
      case GameState.resuming:
        background.update(dt, 40);
        ship.update(dt);
        break;
      case GameState.gameOver:
        _updateGameOver(dt);
        break;
      case GameState.restarting:
        _finishRestart();
        break;
      case GameState.transitioning:
        break;
    }

    for (final t in floating) {
      t.update(dt);
    }
    floating.removeWhere((t) => !t.active);
  }

  void _updatePlaying(double dt) {
    difficulty.setPowerModifiers(
      slowTime: powers.isSlowTimeActive,
      emp: powers.isEmpActive,
    );
    difficulty.update(dt);
    intensity.update(dt, difficulty.survivalTime);
    if (difficulty.justHitSpeedMilestone) {
      vfx.showBanner(
        'SPEED UP  ×${difficulty.displayedMultiplier.toStringAsFixed(2)}',
      );
    }

    ship.highContrast = storage.highContrast;
    ship.isShielded = powers.isShieldActive;
    ship.isInvisible = powers.isInvisibleActive;
    ship.isPhasing = powers.isPhaseDashActive;
    ship.isMagnet = powers.isMagnetActive;
    ship.moveSmoothingScale = powers.moveSmoothingScale;
    ship.highSpeedScale =
        1.0 + ((difficulty.currentSpeed / GameConfig.baseSpeed) - 1) * 0.18;
    ship.update(dt);

    score.updateSurvivalScore(dt, powers.scoreMultiplier);

    spawner.beginner = storage.beginnerProtection;
    spawner.runsPlayed = storage.runsPlayed;
    spawner.update(
      dt,
      difficulty.spawnInterval(intensityScale: intensity.spawnIntervalScale),
      difficulty.survivalTime,
      ship.x,
      difficulty.effectiveSpeed,
      obstacles,
      coins,
      powerUps,
      coinPool: _coinPool,
      powerUpPool: _powerUpPool,
    );

    final obsSpeed = difficulty.effectiveSpeed;
    final collectSpeed = difficulty.collectibleSpeed;
    for (final o in obstacles) {
      o.screenHeight = size.y;
      for (final s in o.segments) {
        s.highContrast = storage.highContrast;
      }
      o.update(dt, obsSpeed * o.definition.speedMultiplier);
    }
    for (final c in coins) {
      if (!c.active) continue;
      c.highContrast = storage.highContrast;
      c.worldSpeed = collectSpeed;
      c.update(dt);
    }
    for (final p in powerUps) {
      if (!p.active) continue;
      p.worldSpeed = collectSpeed;
      p.update(dt);
    }

    if (powers.isGunActive) {
      _gunFireTimer += dt;
      if (powers.shouldFire(_gunFireTimer)) {
        _fireBullet();
        _gunFireTimer = 0;
      }
    }
    for (final b in bullets) {
      if (b.active) b.update(dt);
    }
    for (final p in particles) {
      if (p.active) p.update(dt);
    }

    if (powers.isMagnetActive) {
      collisions.applyMagnet(ship, coins, powers.magnetRadius, dt);
    }

    if (!debugInvulnerable) {
      final hit = collisions.checkShipObstacleCollision(ship, obstacles, powers);
      if (hit == CollisionResult.death) {
        _handleDeath();
        return;
      } else if (hit == CollisionResult.shieldBreak) {
        _handleShieldBreak();
      }
    }

    powers.update(dt);
    for (final t in powers.justExpired) {
      audio.play(AudioEvent.powerExpire);
      analytics.powerExpired(t.name);
    }

    final collectedCoins =
        collisions.checkShipCoinCollision(ship, coins, powers);
    if (collectedCoins.isNotEmpty) _handleCoinCollection(collectedCoins);

    for (final pu in collisions.checkShipPowerUpCollision(ship, powerUps)) {
      _handlePowerUpCollection(pu);
    }

    for (final hit in collisions.checkBulletObstacleCollision(bullets, obstacles)) {
      _handleBulletHit(hit);
    }

    final misses = collisions.checkNearMiss(ship, obstacles, powers);
    if (misses.isNotEmpty) {
      vfx.showNearMiss();
      vfx.shake(3, duration: 0.12);
      haptics.lightDoublePulse();
      audio.play(AudioEvent.nearMiss);
      _burst(misses.first.x, misses.first.y, Colors.white, count: 4, speed: 50, size: 2);
    }

    vfx.setSlowTimeVisual(powers.isSlowTimeActive);
    background.update(dt, collectSpeed * 0.32);

    _exhaustAcc += dt;
    if (_exhaustAcc > 0.08 / ship.highSpeedScale) {
      _exhaustAcc = 0;
      _burst(
        ship.x,
        ship.y + ship.height / 2,
        GameConfig.colorShipEngine,
        count: storage.reducedMotion ? 1 : 2,
        speed: 40,
        size: 2,
        lifetime: 0.25,
      );
    }

    _cleanup();
    _hudAcc += dt;
    if (_hudAcc > 0.08) {
      _hudAcc = 0;
      onHudChanged?.call();
    }
  }

  void _updateGameOver(double dt) {
    for (final p in particles) {
      if (p.active) p.update(dt);
    }
    if (vfx.gameOverReadyForOverlay) {
      vfx.gameOverReadyForOverlay = false;
      onGameOverReady?.call();
    }
  }

  void _finishRestart() {
    _startNewGame();
    machine.force(GameState.countdown);
    vfx.startCountdown(3);
    _notifyState();
  }

  void _handleDeath() {
    if (deathLocked) return;
    deathLocked = true;
    machine.trySet(GameState.gameOver);
    vfx.startGameOverAnimation();
    vfx.shake(storage.reducedMotion ? 4 : 14, duration: 0.32);
    audio.play(AudioEvent.gameOver);
    haptics.strongShortPulse();
    _burst(ship.x, ship.y, GameConfig.colorShipEngine,
        count: 28, speed: 220, size: 4, lifetime: 0.85);

    score.checkAndSetNewBest();
    lastSnapshot = GameSnapshot(
      survivalTime: score.survivalTime,
      coinCount: score.coinCount,
      score: score.score,
      bestScore: score.bestScore,
      maxSpeedReached: difficulty.maxSpeedReached,
      powersUsed: powers.powersUsed,
      obstaclesDestroyed: score.obstaclesDestroyed,
      activePowerTimers: {
        for (final p in powers.activePowers.entries) p.key.name: p.value.remainingTime,
      },
      currentSpeed: difficulty.effectiveSpeed,
      currentDifficultyMultiplier: difficulty.difficultyMultiplier,
      wasNewBest: score.wasNewBest,
    );
    if (score.wasNewBest) audio.play(AudioEvent.newHighScore);
    score.persist(storage);
    analytics.gameOver(score.score, score.survivalTime);
    _notifyState();
  }

  void _handleShieldBreak() {
    // Brief i-frames so the same overlapping obstacle cannot kill the ship
    // on the next frame after the shield is consumed.
    ship.isInvulnerable = true;
    ship.invulnerableTimer = 0.4;
    ship.isShielded = false;
    vfx.shake(7, duration: 0.18);
    vfx.startEmpShockwave(ship.x, ship.y);
    audio.play(AudioEvent.shieldHit);
    haptics.strongPulse();
    _shock(ship.x, ship.y, GameConfig.colorShield);
    _float('SHIELD BROKEN', ship.x, ship.y - 50, GameConfig.colorShield);
  }

  void _handleCoinCollection(List<Coin> collected) {
    var batch = 0;
    var points = 0;
    Offset? last;
    for (final coin in collected) {
      if (coin.awarded) continue;
      coin.awarded = true;
      final value = powers.coinValue;
      score.addCoin(value);
      coin.displayValue = value;
      coin.startCollecting(Offset(36, 48));
      batch++;
      points += value;
      last = Offset(coin.x, coin.y);
      if (batch <= 3) {
        _burst(coin.x, coin.y, GameConfig.colorCoin, count: 4, speed: 55, size: 2, lifetime: 0.28);
      }
    }
    if (batch > 0) {
      audio.play(AudioEvent.coinCollect);
      haptics.lightTap();
      analytics.coinCollected(score.coinCount);
      if (last != null) {
        _float(batch > 3 ? '+$points' : '+$points', last.dx, last.dy - 18, GameConfig.colorCoin);
      }
    }
  }

  void _handlePowerUpCollection(PowerUpEntity pu) {
    if (pu.awarded) return;
    pu.awarded = true;
    pu.startCollecting();
    final result = powers.activate(pu.type);
    if (result.convertedToScore) {
      score.score += GameConfig.overflowPowerScoreBonus;
      _float('+${GameConfig.overflowPowerScoreBonus}', pu.x, pu.y, pu.definition.color);
    } else {
      audio.play(AudioEvent.powerCollect);
      haptics.mediumPulse();
      analytics.powerCollected(pu.type.name);
      _float(pu.definition.name, pu.x, pu.y - 24, pu.definition.color);
      if (pu.type == PowerType.empFreeze) {
        vfx.startEmpShockwave(ship.x, ship.y);
      }
    }
    _burst(pu.x, pu.y, pu.definition.color, count: 12, speed: 110, size: 3, lifetime: 0.45);
  }

  void _handleBulletHit(BulletHit hit) {
    final destroyed = hit.obstacle.destroySegment(hit.segmentIndex);
    if (destroyed > 0) {
      score.addObstacleDestroy();
      audio.play(AudioEvent.obstacleBreak);
      analytics.obstacleDestroyed(hit.obstacle.definition.name);
      _burst(hit.hitX, hit.hitY, hit.obstacle.definition.material.materialColor,
          count: 10, speed: 140, size: 3, lifetime: 0.4);
    } else {
      audio.play(AudioEvent.bulletHit);
      _burst(hit.hitX, hit.hitY, GameConfig.colorGun, count: 4, speed: 70, size: 2, lifetime: 0.2);
    }
  }

  void _fireBullet() {
    var activeCount = bullets.where((b) => b.active).length;
    if (activeCount >= GameConfig.maxBullets) {
      Bullet? oldest;
      for (final b in bullets) {
        if (b.active) {
          oldest = b;
          break;
        }
      }
      oldest?.active = false;
    }
    for (final b in _bulletPool) {
      if (!b.active) {
        b.resetBullet(ship.x, ship.y - ship.height / 2 - 8);
        if (!bullets.contains(b)) bullets.add(b);
        audio.play(AudioEvent.gunFire);
        ship.kickRecoil();
        return;
      }
    }
  }

  void _burst(double x, double y, Color color,
      {int count = 8, double speed = 100, double size = 3, double lifetime = 0.5}) {
    if (storage.reducedMotion) count = (count / 2).ceil();
    ParticleEmitter.burst(
      _particlePool,
      x,
      y,
      color,
      count: count,
      speed: speed,
      size: size,
      lifetime: lifetime,
    );
    for (final p in _particlePool) {
      if (p.active && !particles.contains(p)) particles.add(p);
    }
  }

  void _shock(double x, double y, Color color) {
    ParticleEmitter.shockwave(_particlePool, x, y, color, count: 14, radius: 46);
    for (final p in _particlePool) {
      if (p.active && !particles.contains(p)) particles.add(p);
    }
  }

  void _float(String text, double x, double y, Color color) {
    if (floating.length > 12) floating.removeAt(0);
    floating.add(FloatingText(text: text, x: x, y: y, color: color));
  }

  void _cleanup() {
    obstacles.removeWhere((o) => !o.active);
    coins.removeWhere((c) => !c.active && c.state == CoinState.collected);
    powerUps.removeWhere((p) => !p.active);
    bullets.removeWhere((b) => !b.active);
    particles.removeWhere((p) => !p.active);
    while (particles.length > GameConfig.maxParticles) {
      particles.removeAt(0);
    }
  }

  void startGame() {
    audio.applySettings(
      sfx: storage.sfx,
      music: storage.music,
      volume: storage.masterVolume,
    );
    haptics.enabled = storage.haptics;
    vfx.reducedMotion = storage.reducedMotion;
    _createShip();
    _startNewGame();
    machine.force(GameState.countdown);
    vfx.startCountdown(3);
    spawner.setScreenSize(size.x, size.y);
    _notifyState();
  }

  void _startNewGame() {
    obstacles.clear();
    coins.clear();
    powerUps.clear();
    bullets.clear();
    particles.clear();
    floating.clear();
    for (final b in _bulletPool) {
      b.active = false;
    }
    for (final c in _coinPool) {
      c.active = false;
    }
    for (final p in _powerUpPool) {
      p.active = false;
    }
    for (final p in _particlePool) {
      p.active = false;
    }
    deathLocked = false;
    pauseQueued = false;
    lastSnapshot = null;
    _activePointer = -1;
    ship.reset(size.x / 2, size.y * GameConfig.shipYRatio, screenW: size.x);
    difficulty.reset();
    powers.reset();
    score.reset();
    score.bindBest(storage.bestScore);
    spawner.reset();
    collisions.reset();
    intensity.reset();
    vfx.reset();
    vfx.reducedMotion = storage.reducedMotion;
    _gunFireTimer = 0;
    spawner.setScreenSize(size.x, size.y);
  }

  void pauseGame({bool immediate = false}) {
    if (gameState != GameState.playing || pauseQueued) return;
    _activePointer = -1;
    audio.play(AudioEvent.buttonPress);
    if (immediate) {
      pauseQueued = false;
      vfx.pausing = false;
      vfx.pauseSlowdown = 0;
      machine.trySet(GameState.paused);
      analytics.gamePaused(difficulty.survivalTime);
      onPaused?.call();
      _notifyState();
      return;
    }
    pauseQueued = true;
    vfx.startPauseSlowdown();
  }

  void resumeGame() {
    if (gameState != GameState.paused) return;
    machine.trySet(GameState.resuming);
    vfx.startCountdown(
      GameConfig.resumeUsesFullCountdown ? 3 : 1,
      interval: GameConfig.resumeCountdownInterval,
    );
    _notifyState();
  }

  void restartGame() {
    machine.force(GameState.restarting);
    _notifyState();
  }

  void goHome() {
    machine.force(GameState.menu);
    _startNewGame();
    audio.play(AudioEvent.buttonPress);
    _notifyState();
  }

  void debugActivate(PowerType type) => powers.activate(type);
  void debugSpawnPower(PowerType type) =>
      spawner.debugSpawnPower(powerUps, type, pool: _powerUpPool);
  void debugSetTime(double t) => difficulty.survivalTime = t;
  void debugToggleInvuln() => debugInvulnerable = !debugInvulnerable;

  bool get isPlaying => gameState == GameState.playing;
  bool get isPaused => gameState == GameState.paused;
  bool get isGameOver => gameState == GameState.gameOver;
  bool get isMenu => gameState == GameState.menu;
  bool get isCountdown =>
      gameState == GameState.countdown || gameState == GameState.resuming;

  void _notifyState() => onStateChanged?.call();

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.save();
    canvas.translate(vfx.screenShakeX, vfx.screenShakeY);

    ColorFilter? filter;
    if (storage.monochrome || storage.visualTheme == VisualTheme.monochrome) {
      filter = const ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0, 0, 0, 1, 0,
      ]);
    }
    if (filter != null) {
      canvas.saveLayer(null, Paint()..colorFilter = filter);
    }

    background.render(canvas, size.x, size.y);

    final showWorld = gameState == GameState.playing ||
        gameState == GameState.paused ||
        gameState == GameState.gameOver ||
        gameState == GameState.resuming ||
        gameState == GameState.countdown;

    if (showWorld) {
      for (final c in coins) {
        if (c.active) c.render(canvas);
      }
      for (final p in powerUps) {
        if (p.active) p.render(canvas);
      }
      for (final o in obstacles) {
        o.render(canvas);
      }
      for (final b in bullets) {
        if (b.active) b.render(canvas);
      }
      if (gameState != GameState.gameOver) {
        ship.renderAt(canvas);
      }
      for (final p in particles) {
        if (p.active) p.render(canvas);
      }
      _renderFloating(canvas);
      _renderOverlays(canvas);
    }

    if (vfx.showCountdown &&
        (gameState == GameState.countdown || gameState == GameState.resuming)) {
      _renderCountdown(canvas);
    }

    if (debugOverlay && kDebugMode) _renderDebug(canvas);

    if (filter != null) canvas.restore();
    canvas.restore();

    if (vfx.restartingVisual) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = Colors.black.withValues(alpha: vfx.restartFade * 0.6),
      );
    }
  }

  void _renderFloating(Canvas canvas) {
    for (final t in floating) {
      final a = (t.life / t.maxLife).clamp(0.0, 1.0);
      _text(canvas, t.text, t.x, t.y, fontSize: 14 * t.scale, color: t.color.withValues(alpha: a));
    }
  }

  void _renderOverlays(Canvas canvas) {
    if (vfx.empShockwave > 0) {
      final r = vfx.empShockwave * size.x;
      canvas.drawCircle(
        Offset(vfx.empShockwaveX, vfx.empShockwaveY),
        r,
        Paint()
          ..color = GameConfig.colorEmp.withValues(alpha: (1 - vfx.empShockwave).clamp(0.0, 0.4))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
    if (vfx.empOverlayAlpha > 0.01) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = GameConfig.colorEmp.withValues(alpha: vfx.empOverlayAlpha),
      );
    }
    if (powers.isSlowTimeActive || vfx.slowTimeOverlayAlpha > 0.02) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()
          ..color = GameConfig.colorSlowTime.withValues(
            alpha: powers.isSlowTimeActive ? 0.12 : vfx.slowTimeOverlayAlpha,
          ),
      );
    }
    if (vfx.nearMissTimer > 0) {
      final a = (vfx.nearMissTimer / GameConfig.nearMissDisplayDuration).clamp(0.0, 1.0);
      _text(canvas, vfx.nearMissText, size.x / 2, ship.y - 64,
          fontSize: 16, color: Colors.white.withValues(alpha: a));
    }
    if (vfx.bannerTimer > 0) {
      final a = (vfx.bannerTimer / 0.85).clamp(0.0, 1.0);
      _text(canvas, vfx.bannerText, size.x / 2, size.y * 0.22,
          fontSize: 18, color: GameConfig.colorShipEngine.withValues(alpha: a));
    }
  }

  void _renderCountdown(Canvas canvas) {
    final text = vfx.showingGo || vfx.countdownValue <= 0 ? 'GO' : '${vfx.countdownValue}';
    final alpha = vfx.countdownTimer.clamp(0.15, 1.0);
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.scale(1.0 + (1.0 - vfx.countdownTimer.clamp(0.0, 1.0)) * 0.35);
    _text(canvas, text, 0, 0,
        fontSize: text == 'GO' ? 64 : 84,
        color: Colors.white.withValues(alpha: alpha));
    canvas.restore();
  }

  void _renderDebug(Canvas canvas) {
    final p = Paint()
      ..color = const Color(0x8000FF88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(ship.safeHitbox, p);
    for (final o in obstacles) {
      for (final s in o.segments.where((s) => s.active)) {
        canvas.drawRect(s.hitbox, Paint()
          ..color = const Color(0x80FF1744)
          ..style = PaintingStyle.stroke);
      }
    }
    _text(
      canvas,
      'spd ${difficulty.effectiveSpeed.toStringAsFixed(0)}  tgt ${difficulty.targetSpeed.toStringAsFixed(0)}\n'
      't ${difficulty.survivalTime.toStringAsFixed(1)}  gap ${spawner.lastGapX.toStringAsFixed(0)}\n'
      'rej ${spawner.debugRejected}  fps~${(1 / 0.016).toStringAsFixed(0)}',
      8,
      size.y - 70,
      fontSize: 11,
      color: const Color(0xCC00FF88),
      center: false,
    );
  }

  void _text(Canvas canvas, String text, double x, double y,
      {double fontSize = 16, Color color = Colors.white, bool center = true}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: color),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(canvas, Offset(center ? x - tp.width / 2 : x, center ? y - tp.height / 2 : y));
  }
}
