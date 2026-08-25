import 'package:flame/game.dart';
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
import '../systems/visual_effects.dart';
import '../systems/background.dart';
import 'game_state.dart';
import 'game_snapshot.dart';
import 'analytics_hook.dart';

/// The main Flame game component. Orchestrates all gameplay systems.
class SpaceGame extends FlameGame {
  GameState gameState = GameState.menu;
  double _gunFireTimer = 0;

  // Core managers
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

  // Entities
  late Ship ship;
  final List<Obstacle> obstacles = [];
  final List<Coin> coins = [];
  final List<PowerUpEntity> powerUps = [];
  final List<Bullet> bullets = [];
  final List<Particle> particles = [];

  // Object pools
  final List<Bullet> _bulletPool = [];
  final List<Coin> _coinPool = [];
  final List<PowerUpEntity> _powerUpPool = [];
  final List<Particle> _particlePool = [];

  // Callbacks for Flutter UI
  Function()? onGameOver;
  Function()? onScoreChanged;
  Function(GameSnapshot)? onGameOverWithSnapshot;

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
      _powerUpPool.add(PowerUpEntity(
        type: PowerType.magnet,
        definition: PowerDefinitions.forType(PowerType.magnet),
      ));
    }
    for (int i = 0; i < GameConfig.poolParticles; i++) {
      _particlePool.add(Particle());
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await score.loadBestScore();
    _createShip();
  }

  void _createShip() {
    final w = size.x;
    final h = size.y;
    ship = Ship(
      startX: w / 2,
      startY: h * GameConfig.shipYRatio,
    );
  }

  void handleTouch(double x, double y) {
    if (gameState != GameState.playing) return;
    ship.moveTo(x);
  }

  void handleTouchEnd() {
    // Intentionally empty - ship keeps last target
  }

  @override
  void update(double dt) {
    super.update(dt);
    dt = dt.clamp(0.0, 0.05);
    final effectiveDt = dt * vfx.slowMotionScale;

    vfx.update(dt);

    switch (gameState) {
      case GameState.menu:
        background.update(dt, 50);
        break;
      case GameState.countdown:
        _updateCountdown(dt);
        background.update(dt, 50);
        ship.update(dt);
        break;
      case GameState.playing:
        _updatePlaying(effectiveDt);
        break;
      case GameState.paused:
        break;
      case GameState.resuming:
        _updateResuming(dt);
        break;
      case GameState.gameOver:
        _updateGameOver(dt);
        break;
      case GameState.restarting:
        _updateRestart(dt);
        break;
    }
  }

  void _updatePlaying(double dt) {
    difficulty.update(dt);
    ship.update(dt);

    difficulty.slowTimeMultiplier = powers.isSlowTimeActive
        ? GameConfig.slowTimeMultiplier : 1.0;
    difficulty.empMultiplier = powers.isEmpActive
        ? GameConfig.empMultiplier : 1.0;

    powers.update(dt);
    score.updateSurvivalScore(dt, powers.scoreMultiplier);

    spawner.update(
      dt, difficulty.spawnInterval, difficulty.survivalTime,
      ship.x, obstacles, coins, powerUps,
      coinPool: _coinPool, powerUpPool: _powerUpPool,
    );

    for (final o in obstacles) {
      o.update(dt, difficulty.effectiveSpeed);
    }
    for (final c in coins) {
      if (c.active) c.update(dt);
    }
    for (final p in powerUps) {
      if (p.active) p.update(dt);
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

    final collisionResult = collisions.checkShipObstacleCollision(ship, obstacles, powers);
    if (collisionResult == CollisionResult.death) {
      _handleDeath();
      return;
    } else if (collisionResult == CollisionResult.shieldBreak) {
      _handleShieldBreak();
    }

    final collectedCoins = collisions.checkShipCoinCollision(ship, coins, powers);
    if (collectedCoins.isNotEmpty) {
      _handleCoinCollection(collectedCoins);
    }

    final collectedPowers = collisions.checkShipPowerUpCollision(ship, powerUps);
    for (final pu in collectedPowers) {
      _handlePowerUpCollection(pu);
    }

    final bulletHits = collisions.checkBulletObstacleCollision(bullets, obstacles);
    for (final hit in bulletHits) {
      _handleBulletHit(hit);
    }

    final nearMisses = collisions.checkNearMiss(ship, obstacles, powers);
    if (nearMisses.isNotEmpty) {
      vfx.showNearMiss();
      haptics.lightDoublePulse();
    }

    ship.highSpeedScale = 1.0 + (difficulty.effectiveSpeed / GameConfig.baseSpeed - 1) * 0.1;
    background.update(dt, difficulty.effectiveSpeed * 0.3);
    _cleanup();
    onScoreChanged?.call();
  }

  void _updateCountdown(double dt) {
    if (!vfx.showCountdown) {
      gameState = GameState.playing;
      analytics.gameStarted();
      audio.play(AudioEvent.gameStart);
    }
  }

  void _updateResuming(double dt) {
    if (!vfx.showCountdown) {
      gameState = GameState.playing;
      analytics.gameResumed(difficulty.survivalTime);
    }
  }

  void _updateGameOver(double dt) {
    for (final p in particles) {
      if (p.active) p.update(dt);
    }
  }

  void _updateRestart(double dt) {
    // Transition back to playing
    _startNewGame();
    gameState = GameState.countdown;
    vfx.startCountdown(3);
  }

  void _handleDeath() {
    gameState = GameState.gameOver;
    vfx.startGameOverAnimation();
    vfx.shake(12, duration: 0.3);
    audio.play(AudioEvent.gameOver);
    haptics.strongShortPulse();

    ParticleEmitter.burst(
      _particlePool, ship.x, ship.y, GameConfig.colorShipEngine,
      count: 25, speed: 200, size: 4, lifetime: 0.8,
    );

    score.checkAndSetNewBest();

    final snapshot = GameSnapshot(
      survivalTime: score.survivalTime,
      coinCount: score.coinCount,
      score: score.score,
      bestScore: score.bestScore,
      maxSpeedReached: difficulty.maxSpeedReached,
      powersUsed: powers.powersUsed,
      obstaclesDestroyed: score.obstaclesDestroyed,
      activePowerTimers: {
        for (final p in powers.activePowers.entries)
          p.key.name: p.value.remainingTime,
      },
      currentSpeed: difficulty.effectiveSpeed,
      currentDifficultyMultiplier: difficulty.difficultyMultiplier,
    );
    analytics.gameOver(score.score, score.survivalTime);
    onGameOver?.call();
    onGameOverWithSnapshot?.call(snapshot);
  }

  void _handleShieldBreak() {
    vfx.shake(6, duration: 0.15);
    vfx.empOverlayAlpha = 0.4;
    audio.play(AudioEvent.shieldHit);
    haptics.strongPulse();

    ParticleEmitter.shockwave(
      _particlePool, ship.x, ship.y, GameConfig.colorShield,
      count: 15, radius: 40,
    );
  }

  void _handleCoinCollection(List<Coin> collected) {
    int batchCount = 0;
    for (final coin in collected) {
      if (!coin.active) continue;
      final value = powers.coinValue;
      score.addCoin(value);
      coin.startCollecting(Offset(ship.x, ship.y - 40));
      audio.play(AudioEvent.coinCollect);
      batchCount++;

      if (batchCount <= 3) {
        ParticleEmitter.burst(
          _particlePool, coin.x, coin.y, GameConfig.colorCoin,
          count: 5, speed: 60, size: 2, lifetime: 0.3,
        );
      }
    }
    if (batchCount > 0) {
      haptics.lightTap();
      analytics.coinCollected(score.coinCount);
    }
  }

  void _handlePowerUpCollection(PowerUpEntity pu) {
    pu.startCollecting();
    powers.activate(pu.type);
    audio.play(AudioEvent.powerCollect);
    haptics.mediumPulse();

    ParticleEmitter.burst(
      _particlePool, pu.x, pu.y, pu.definition.color,
      count: 12, speed: 100, size: 3, lifetime: 0.5,
    );

    if (pu.type == PowerType.empFreeze) {
      vfx.empOverlayAlpha = 0.3;
    }
    if (pu.type == PowerType.slowTime) {
      vfx.slowTimeOverlayAlpha = 0.15;
    }
  }

  void _handleBulletHit(BulletHit hit) {
    final bulletRect = Rect.fromCenter(
      center: Offset(hit.bullet.x, hit.bullet.y),
      width: hit.bullet.width,
      height: hit.bullet.height,
    );
    final destroyed = hit.obstacle.hitTest(bulletRect);

    if (destroyed > 0) {
      score.addObstacleDestroy();
      audio.play(AudioEvent.obstacleBreak);
      ParticleEmitter.burst(
        _particlePool, hit.hitX, hit.hitY,
        hit.obstacle.definition.material.materialColor,
        count: 8, speed: 120, size: 3, lifetime: 0.4,
      );
    } else {
      audio.play(AudioEvent.bulletHit);
      ParticleEmitter.burst(
        _particlePool, hit.hitX, hit.hitY, GameConfig.colorGun,
        count: 4, speed: 60, size: 2, lifetime: 0.2,
      );
    }
  }

  void _fireBullet() {
    for (final b in _bulletPool) {
      if (!b.active) {
        b.resetBullet(ship.x, ship.y - ship.height / 2 - 10);
        bullets.add(b);
        audio.play(AudioEvent.gunFire);
        return;
      }
    }
  }

  void _cleanup() {
    obstacles.removeWhere((o) => !o.active);
    coins.removeWhere((c) => !c.active && c.state == CoinState.collected);
    powerUps.removeWhere((p) => !p.active);
    bullets.removeWhere((b) => !b.active);
    particles.removeWhere((p) => !p.active);
  }

  // ── Public API ──

  void startGame() {
    _createShip();
    _startNewGame();
    gameState = GameState.countdown;
    vfx.startCountdown(3);
    spawner.setScreenSize(size.x, size.y);
  }

  void _startNewGame() {
    obstacles.clear();
    coins.clear();
    powerUps.clear();
    bullets.clear();
    particles.clear();

    ship.reset(size.x / 2, size.y * GameConfig.shipYRatio);
    difficulty.reset();
    powers.reset();
    score.reset();
    spawner.reset();
    vfx.reset();
    vfx.resetSlowMotion();
    _gunFireTimer = 0;

    spawner.setScreenSize(size.x, size.y);
  }

  void pauseGame() {
    if (gameState != GameState.playing) return;
    gameState = GameState.paused;
    audio.play(AudioEvent.buttonPress);
    analytics.gamePaused(difficulty.survivalTime);
  }

  void resumeGame() {
    if (gameState != GameState.paused) return;
    gameState = GameState.resuming;
    vfx.startCountdown(3);
  }

  void restartGame() {
    gameState = GameState.restarting;
  }

  void goHome() {
    gameState = GameState.menu;
    _startNewGame();
    audio.play(AudioEvent.buttonPress);
  }

  bool get isPlaying => gameState == GameState.playing;
  bool get isPaused => gameState == GameState.paused;
  bool get isGameOver => gameState == GameState.gameOver;
  bool get isMenu => gameState == GameState.menu;

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    canvas.translate(vfx.screenShakeX, vfx.screenShakeY);
    background.render(canvas, size.x, size.y);

    if (gameState == GameState.playing ||
        gameState == GameState.paused ||
        gameState == GameState.gameOver ||
        gameState == GameState.resuming) {

      for (final o in obstacles) {
        o.render(canvas);
      }
      for (final c in coins) {
        if (c.active) c.render(canvas);
      }
      for (final p in powerUps) {
        if (p.active) p.render(canvas);
      }
      for (final b in bullets) {
        if (b.active) b.render(canvas);
      }
      if (gameState != GameState.gameOver) {
        ship.render(canvas);
      }
      for (final p in particles) {
        if (p.active) p.render(canvas);
      }

      _renderOverlays(canvas);
    }

    if (vfx.showCountdown && (gameState == GameState.countdown || gameState == GameState.resuming)) {
      _renderCountdown(canvas);
    }
  }

  void _renderOverlays(Canvas canvas) {
    if (vfx.empOverlayAlpha > 0.01) {
      final empPaint = Paint()..color = GameConfig.colorEmp.withValues(alpha: vfx.empOverlayAlpha);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), empPaint);
    }
    if (vfx.slowTimeOverlayAlpha > 0.01) {
      final stPaint = Paint()..color = GameConfig.colorSlowTime.withValues(alpha: vfx.slowTimeOverlayAlpha);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), stPaint);
    }
    if (vfx.nearMissTimer > 0) {
      final alpha = (vfx.nearMissTimer / GameConfig.nearMissDisplayDuration).clamp(0.0, 1.0);
      _renderText(canvas, vfx.nearMissText, size.x / 2, ship.y - 60,
          fontSize: 18, color: Colors.white.withValues(alpha: alpha));
    }
  }

  void _renderCountdown(Canvas canvas) {
    final text = vfx.countdownValue > 0 ? '${vfx.countdownValue}' : 'GO';
    final scale = 1.0 + (1.0 - vfx.countdownTimer) * 0.5;
    final alpha = vfx.countdownTimer.clamp(0.0, 1.0);

    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.scale(scale);

    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: text == 'GO' ? 60 : 80,
          fontWeight: FontWeight.bold,
          color: Colors.white.withValues(alpha: alpha),
          shadows: [
            Shadow(blurRadius: 20, color: GameConfig.colorShipEngine.withValues(alpha: alpha * 0.5)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  void _renderText(Canvas canvas, String text, double x, double y,
      {double fontSize = 16, Color color = Colors.white}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
  }
}
