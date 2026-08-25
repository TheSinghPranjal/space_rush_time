import 'package:flutter/material.dart';

/// Central game configuration — all tunable values live here.
/// No magic numbers scattered through gameplay code.
class GameConfig {
  GameConfig._();

  static const int configVersion = 1;
  static const int saveVersion = 1;

  // ── Viewport ──
  static const double designWidth = 400.0;
  static const double designHeight = 890.0;
  static const double aspectRatio = 9.0 / 20.0;

  // ── Ship ──
  static const double shipWidth = 40.0;
  static const double shipHeight = 48.0;
  static const double shipYRatio = 0.72;
  static const double shipSmoothing = 14.0;
  static const double shipEdgeBuffer = 22.0;
  static const double shipHitboxShrink = 6.0;
  static const double shipTiltAngle = 0.18;
  static const double shipTiltSmoothing = 10.0;
  static const double shipIdleBobAmplitude = 2.0;
  static const double shipIdleBobFrequency = 1.5;
  static const double shipHighSpeedFlameScale = 1.3;
  static const double shipMaxHorizontalSpeed = 900.0;
  static const double phaseDashMoveBonus = 1.35;

  // ── Speed ──
  static const double baseSpeed = 250.0;
  static const double speedIncreasePercent = 0.10;
  static const double speedIncreaseInterval = 60.0;
  static const double speedTransitionDuration = 1.8;
  static const double maxSpeedMultiplier = 5.0;
  static const bool speedCapEnabled = true;
  static const double slowTimeMultiplier = 0.5;
  static const double empMultiplier = 0.0;
  static const double phaseDashSpeedBonus = 1.3;
  static const double powerSpeedEaseRate = 4.0;

  // ── Scoring ──
  static const int survivalScorePerSecond = 1;
  static const int coinScore = 1;
  static const int doubleScoreMultiplier = 2;
  static const int coinMultiplierValue = 3;
  static const int overflowPowerScoreBonus = 5;

  // ── Coins ──
  static const double coinRadius = 8.0;
  static const double coinSpawnChance = 0.72;
  static const int maxCoinsPerWave = 8;
  static const double coinMagnetRadius = 180.0;
  static const double coinMagnetSpeed = 420.0;
  static const double coinTurboCollectRadius = 120.0;
  static const double coinBobFrequency = 2.0;
  static const int maxActiveCoins = 40;

  // ── Obstacles ──
  static const double obstacleMinGap = 62.0;
  static const double obstacleMaxGap = 150.0;
  static const double obstacleSpawnIntervalBase = 1.85;
  static const double obstacleSpawnIntervalMin = 0.75;
  static const double spawnJitter = 0.18;
  static const double safetyMargin = 12.0;
  static const int maxDestructibleHealth = 3;
  static const double segmentSize = 30.0;
  static const double laserWidth = 5.0;
  static const double rotatingBarLength = 110.0;
  static const double pistonStroke = 46.0;
  static const double pistonCycleTime = 1.6;
  static const double asteroidMinSize = 12.0;
  static const double asteroidMaxSize = 24.0;
  static const double mineRadius = 13.0;
  static const double electricFieldWidth = 72.0;
  static const double zigzagSpacing = 88.0;
  static const double narrowWindowMinGap = 54.0;
  static const int maxActiveObstacles = 18;

  // ── Fairness ──
  static const double reactionBufferBase = 0.38;
  static const double reactionBufferMin = 0.18;
  static const double lookAheadCount = 3;
  static const double microRestMin = 0.5;
  static const double microRestMax = 2.0;
  static const double microRestChance = 0.16;

  // ── Difficulty Phases ──
  static const double phase1End = 20.0;
  static const double phase2End = 60.0;
  static const double phase3End = 120.0;
  static const double phase4End = 240.0;

  // ── Power-ups ──
  static const double powerUpRadius = 16.0;
  static const double powerUpBobAmplitude = 4.0;
  static const double powerUpBobFrequency = 2.0;
  static const double powerUpSpawnChance = 0.085;
  static const double powerUpDuration = 6.0;
  static const double empDuration = 3.0;
  static const double phaseDashDuration = 2.5;
  static const double powerUpWarningTime = 2.0;
  static const double powerUpAnimationDuration = 0.28;
  static const double powerUpSpawnAnimationDuration = 0.25;
  static const int maxActivePowers = 5;
  static const int maxActivePowerUpsWorld = 6;
  static const double powerDecisionMargin = 48.0;

  // ── Rarity Weights ──
  static const Map<String, double> rarityWeights = {
    'common': 50.0,
    'uncommon': 30.0,
    'rare': 15.0,
    'very_rare': 5.0,
  };

  // ── Gun / Bullets ──
  static const double bulletSpeed = 620.0;
  static const double bulletWidth = 4.0;
  static const double bulletHeight = 12.0;
  static const double gunFireInterval = 0.32;
  static const int maxBullets = 16;
  static const double segmentBreakDelay = 0.04;

  // ── Particles ──
  static const int maxParticles = 120;
  static const double particleLifetime = 0.7;

  // ── Pause / Lifecycle ──
  static const double pauseSlowdownDuration = 0.2;
  static const double countdownInterval = 1.0;
  static const double resumeCountdownInterval = 0.7;
  static const double gameOverSlowdownDuration = 0.45;
  static const double restartTransitionDuration = 0.45;
  static const bool resumeUsesFullCountdown = true;

  // ── Near Miss ──
  static const double nearMissThreshold = 16.0;
  static const double nearMissDisplayDuration = 0.5;
  static const double nearMissCooldown = 0.35;

  // ── Visual ──
  static const double parallaxLayer1Speed = 0.1;
  static const double parallaxLayer2Speed = 0.25;
  static const double parallaxLayer3Speed = 0.5;
  static const double hudTopPadding = 60.0;

  // ── UI grid ──
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double buttonRadius = 14;
  static const double buttonHeight = 52;

  // ── Colors (semantic palette) ──
  static const Color colorMagnet = Color(0xFF00E5FF);
  static const Color colorGun = Color(0xFFFF6D00);
  static const Color colorInvisibility = Color(0xFF00E676);
  static const Color colorSlowTime = Color(0xFF7C4DFF);
  static const Color colorShield = Color(0xFF00BFA5);
  static const Color colorDoubleScore = Color(0xFFFFD600);
  static const Color colorCoinMultiplier = Color(0xFFFFAB00);
  static const Color colorEmp = Color(0xFFD500F9);
  static const Color colorPhaseDash = Color(0xFFB3E5FC);
  static const Color colorTurboCollect = Color(0xFFFF6E40);

  static const Color colorCoin = Color(0xFFFFD740);
  static const Color colorCoinGlow = Color(0x80FFD740);
  static const Color colorShip = Color(0xFFE8EEF5);
  static const Color colorShipEngine = Color(0xFFFF6D00);
  static const Color colorShipEngineInner = Color(0xFFFFAB00);
  static const Color colorBgDeep = Color(0xFF070B18);
  static const Color colorBgMid = Color(0xFF14182E);
  static const Color colorHudText = Color(0xFFFFFFFF);
  static const Color colorHudDim = Color(0x99FFFFFF);

  // ── Obstacle Material Colors ──
  static const Color colorMetal = Color(0xFFB0BEC5);
  static const Color colorEnergy = Color(0xFF448AFF);
  static const Color colorCrystal = Color(0xFF80DEEA);
  static const Color colorAsteroid = Color(0xFF8D6E63);
  static const Color colorLaser = Color(0xFFFF1744);
  static const Color colorElectric = Color(0xFF76FF03);
  static const Color colorBreakable = Color(0xFFECEFF1);

  // ── Object Pool Sizes ──
  static const int poolBullets = 30;
  static const int poolObstacleSegments = 80;
  static const int poolCoins = 40;
  static const int poolPowerUps = 10;
  static const int poolParticles = 200;
  static const int poolVisualEffects = 30;
}
