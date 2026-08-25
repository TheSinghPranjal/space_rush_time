import 'dart:math';

import '../../config/game_config.dart';
import '../../config/obstacle_definitions.dart';
import '../../config/power_definitions.dart';
import '../entities/obstacle.dart';
import '../entities/coin.dart';
import '../entities/power_up.dart';
import '../systems/playability_validator.dart';

class SpawnManager {
  double _obstacleTimer = 0;
  double _coinTimer = 0;
  double _powerUpTimer = 0;
  double _lastGapX = 200;
  double _restTimer = 0;
  final Random _rng;
  final ObstaclePatternValidator validator;
  final List<ObstacleType> _recentTypes = [];
  final List<PatternFamily> _recentFamilies = [];
  final List<double> _recentGaps = [];
  int _lastRating = 1;

  double _screenWidth = GameConfig.designWidth;
  double _screenHeight = GameConfig.designHeight;
  bool beginner = false;
  int runsPlayed = 0;
  int debugRejected = 0;

  SpawnManager({Random? rng, ObstaclePatternValidator? validator})
      : _rng = rng ?? Random(),
        validator = validator ?? const ObstaclePatternValidator();

  void setScreenSize(double w, double h) {
    _screenWidth = w;
    _screenHeight = h;
    if (_lastGapX <= 0) _lastGapX = w / 2;
  }

  double get lastGapX => _lastGapX;
  double get screenWidth => _screenWidth;
  double get screenHeight => _screenHeight;

  void update(
    double dt,
    double spawnInterval,
    double survivalTime,
    double shipX,
    double obstacleSpeed,
    List<Obstacle> obstacles,
    List<Coin> coins,
    List<PowerUpEntity> powerUps, {
    List<Coin>? coinPool,
    List<PowerUpEntity>? powerUpPool,
    bool wantStrategicPower = false,
    PowerType? preferredPower,
  }) {
    if (_restTimer > 0) {
      _restTimer -= dt;
      _coinTimer += dt;
      if (_coinTimer >= 0.7) {
        _coinTimer = 0;
        _spawnCoinGroup(coins, coinPool, alongGap: true);
      }
      return;
    }

    _obstacleTimer += dt;
    _coinTimer += dt;
    _powerUpTimer += dt;

    final jitter = spawnInterval * GameConfig.spawnJitter * (_rng.nextDouble() - 0.5);
    if (_obstacleTimer >= spawnInterval + jitter) {
      _obstacleTimer = 0;
      final spawned = _spawnObstacle(survivalTime, shipX, obstacleSpeed, obstacles);
      if (spawned != null) {
        if (_rng.nextDouble() < 0.55) {
          _spawnSafeCoinTrail(coins, coinPool, spawned.gapX);
        }
        if (_rng.nextDouble() < GameConfig.microRestChance) {
          _restTimer = GameConfig.microRestMin +
              _rng.nextDouble() * (GameConfig.microRestMax - GameConfig.microRestMin);
        }
      }
    }

    if (_coinTimer >= 0.9) {
      _coinTimer = 0;
      if (_rng.nextDouble() < GameConfig.coinSpawnChance) {
        _spawnCoinGroup(coins, coinPool, alongGap: _rng.nextDouble() < 0.65);
      }
    }

    if (_powerUpTimer >= 5.2) {
      _powerUpTimer = 0;
      final chance = GameConfig.powerUpSpawnChance * (1 + survivalTime * 0.0015);
      if (_rng.nextDouble() < chance || wantStrategicPower) {
        _spawnPowerUp(
          powerUps,
          powerUpPool,
          survivalTime: survivalTime,
          preferred: preferredPower,
        );
      }
    }
  }

  Obstacle? _spawnObstacle(
    double survivalTime,
    double shipX,
    double obstacleSpeed,
    List<Obstacle> obstacles,
  ) {
    if (obstacles.length >= GameConfig.maxActiveObstacles) return null;

    Obstacle? chosen;
    for (int attempt = 0; attempt < 8; attempt++) {
      final def = _pickDefinition(survivalTime);
      final obstacle = Obstacle(definition: def);
      obstacle.screenHeight = _screenHeight;
      obstacle.centerX = _screenWidth / 2;
      obstacle.centerY = -GameConfig.segmentSize * 1.2;
      _build(def.type, obstacle, survivalTime);

      final distance = (_screenHeight * GameConfig.shipYRatio) - obstacle.centerY;
      final result = validator.findBestGap(
        occupied: obstacle.occupiedBands(),
        shipX: shipX,
        previousGapX: _lastGapX,
        obstacleSpeed: max(obstacleSpeed, 40),
        distanceToShip: distance,
        survivalTime: survivalTime,
        screenWidth: _screenWidth,
        beginner: beginner,
        narrow: def.type == ObstacleType.narrowWindow,
      );

      if (!result.playable) {
        debugRejected++;
        continue;
      }
      if (!validator.difficultyJumpOk(_lastRating, def.difficultyRating) &&
          attempt < 5) {
        continue;
      }

      obstacle.gapX = result.gapX;
      obstacle.gapWidth = result.gapWidth;
      chosen = obstacle;
      _lastRating = def.difficultyRating;
      break;
    }

    if (chosen == null) {
      chosen = Obstacle(definition: ObstacleDefinitions.forType(ObstacleType.gapWall));
      chosen.screenHeight = _screenHeight;
      chosen.centerX = _screenWidth / 2;
      chosen.centerY = -GameConfig.segmentSize;
      _buildGapWall(chosen, forceGapX: _lastGapX);
      chosen.gapX = _lastGapX;
      chosen.gapWidth = validator.minGapWidth(beginner: beginner) + 20;
    }

    obstacles.add(chosen);
    _lastGapX = chosen.gapX;
    _recentGaps.add(_lastGapX);
    if (_recentGaps.length > 6) _recentGaps.removeAt(0);
    _recentTypes.add(chosen.definition.type);
    if (_recentTypes.length > 4) _recentTypes.removeAt(0);
    _recentFamilies.add(chosen.definition.family);
    if (_recentFamilies.length > 3) _recentFamilies.removeAt(0);
    return chosen;
  }

  ObstacleDefinition _pickDefinition(double survivalTime) {
    final avoidType = _recentTypes.isEmpty ? null : _recentTypes.last;
    final avoidFamily = _recentFamilies.length >= 2 &&
            _recentFamilies[_recentFamilies.length - 1] ==
                _recentFamilies[_recentFamilies.length - 2]
        ? _recentFamilies.last
        : null;
    final eligible = ObstacleDefinitions.eligibleFor(
      survivalTime: survivalTime,
      maxRating: ObstacleDefinitions.maxRatingForTime(survivalTime),
      avoidFamily: avoidFamily,
      avoidType: avoidType,
      combos: survivalTime >= GameConfig.phase4End - 120,
      beginner: beginner,
    );
    final pool = eligible.isEmpty
        ? ObstacleDefinitions.all
            .where((o) => o.minPhase <= survivalTime)
            .toList()
        : eligible;
    final total = pool.fold<int>(0, (s, o) => s + o.spawnWeight);
    var roll = _rng.nextInt(max(1, total));
    for (final o in pool) {
      roll -= o.spawnWeight;
      if (roll < 0) return o;
    }
    return pool.last;
  }

  void _build(ObstacleType type, Obstacle o, double survivalTime) {
    switch (type) {
      case ObstacleType.basicWall:
        _buildBasicWall(o);
        break;
      case ObstacleType.gapWall:
        _buildGapWall(o);
        break;
      case ObstacleType.doubleGap:
        _buildDoubleGap(o);
        break;
      case ObstacleType.alternatingGap:
        _buildAlternatingGap(o);
        break;
      case ObstacleType.laserGate:
        _buildLaserGate(o);
        break;
      case ObstacleType.rotatingBar:
        _buildRotatingBar(o);
        break;
      case ObstacleType.movingPiston:
        _buildMovingPiston(o);
        break;
      case ObstacleType.asteroidCluster:
        _buildAsteroidCluster(o);
        break;
      case ObstacleType.energyMine:
        _buildEnergyMine(o);
        break;
      case ObstacleType.electricField:
        _buildElectricField(o);
        break;
      case ObstacleType.splitWall:
        _buildSplitWall(o);
        break;
      case ObstacleType.zigzagBarrier:
        _buildZigzagBarrier(o);
        break;
      case ObstacleType.narrowWindow:
        _buildNarrowWindow(o);
        break;
      case ObstacleType.breakableWall:
        _buildBreakableWall(o);
        break;
      case ObstacleType.comboBasicLaser:
        _buildComboBasicLaser(o);
        break;
      case ObstacleType.comboAsteroidPiston:
        _buildAsteroidCluster(o);
        _buildMovingPiston(o);
        break;
      case ObstacleType.comboRotatingCoins:
        _buildRotatingBar(o);
        break;
      case ObstacleType.comboBreakableMine:
        _buildBreakableWall(o);
        _buildEnergyMine(o);
        break;
      case ObstacleType.comboElectricBarrier:
        _buildElectricField(o);
        _buildGapWall(o, yOff: -GameConfig.segmentSize * 3);
        break;
    }
  }

  double _nextGapX({double maxShift = 90}) {
    final g = (_lastGapX + (_rng.nextDouble() - 0.5) * maxShift * 2)
        .clamp(56.0, _screenWidth - 56.0);
    return g;
  }

  double get _gapHalf {
    final minG = validator.minGapWidth(beginner: beginner);
    final extra = beginner ? 24.0 : 10.0 + _rng.nextDouble() * 16;
    return (minG + extra) / 2;
  }

  ObstacleSegment _seg(
    Obstacle o,
    double worldX,
    double localY,
    double w,
    double h,
    ObstacleDefinition def, {
    SegmentTag tag = SegmentTag.body,
    bool? destructible,
    int? health,
  }) {
    final localX = worldX - o.centerX;
    final dest = destructible ?? def.destructible;
    final hp = health ?? (dest ? def.defaultHealth : 1);
    final seg = ObstacleSegment(
      x: o.centerX + localX,
      y: o.centerY + localY,
      w: w,
      h: h,
      health: hp,
      maxHealth: hp,
      material: def.material,
      destructible: dest,
      tag: tag,
    )
      ..localX = localX
      ..localY = localY
      ..baseX = localX
      ..baseY = localY;
    return seg;
  }

  void _wallWithGap(Obstacle o, double gapX, {double yOff = 0, double? gapHalf, ObstacleDefinition? def, SegmentTag tag = SegmentTag.body}) {
    final d = def ?? o.definition;
    final gh = gapHalf ?? _gapHalf;
    final segW = GameConfig.segmentSize;
    for (double x = segW / 2; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < gh) continue;
      o.segments.add(_seg(o, x, yOff, segW, segW, d, tag: tag));
    }
    o.gapX = gapX;
    o.gapWidth = gh * 2;
  }

  void _buildBasicWall(Obstacle o) {
    final gapX = _nextGapX(maxShift: 70);
    _wallWithGap(o, gapX);
  }

  void _buildGapWall(Obstacle o, {double? forceGapX, double yOff = 0}) {
    final gapX = forceGapX ?? _nextGapX();
    _wallWithGap(o, gapX, yOff: yOff);
  }

  void _buildDoubleGap(Obstacle o) {
    final g1 = _screenWidth * 0.28;
    final g2 = _screenWidth * 0.72;
    final gh = _gapHalf;
    final segW = GameConfig.segmentSize;
    for (double x = segW / 2; x < _screenWidth; x += segW + 2) {
      if ((x - g1).abs() < gh || (x - g2).abs() < gh) continue;
      o.segments.add(_seg(o, x, 0, segW, segW, o.definition));
    }
    o.gapX = (_lastGapX - g1).abs() < (_lastGapX - g2).abs() ? g1 : g2;
    o.gapWidth = gh * 2;
  }

  void _buildAlternatingGap(Obstacle o) {
    final gapX = _nextGapX(maxShift: 60);
    _wallWithGap(o, gapX, yOff: -GameConfig.segmentSize * 1.6);
    final alt = (gapX + _screenWidth * 0.42).clamp(60.0, _screenWidth - 60.0);
    _wallWithGap(o, alt, yOff: 0);
    o.gapX = gapX;
  }

  void _buildLaserGate(Obstacle o) {
    final gapX = _nextGapX(maxShift: 70);
    final laserDef = ObstacleDefinition(
      type: ObstacleType.laserGate,
      name: 'Laser',
      material: ObstacleMaterial.laser,
    );
    _wallWithGap(o, gapX, yOff: -GameConfig.segmentSize * 1.4);
    _wallWithGap(
      o,
      gapX,
      yOff: 0,
      def: laserDef,
      tag: SegmentTag.laser,
      gapHalf: _gapHalf,
    );
  }

  void _buildRotatingBar(Obstacle o) {
    o.rotationSpeed = 1.15 + _rng.nextDouble() * 0.35;
    o.centerX = _screenWidth / 2;
    final barLen = GameConfig.rotatingBarLength;
    final segW = barLen / 6;
    for (int i = 0; i < 6; i++) {
      final lx = -barLen / 2 + i * (segW + 2) + segW / 2;
      o.segments.add(_seg(o, o.centerX + lx, 0, segW, GameConfig.segmentSize * 0.55, o.definition));
    }
    o.gapX = _lastGapX;
    o.gapWidth = _screenWidth * 0.35;
  }

  void _buildMovingPiston(Obstacle o) {
    o.oscillationAmplitude = GameConfig.pistonStroke;
    o.centerX = _screenWidth / 2;
    final segW = GameConfig.segmentSize;
    for (int i = 0; i < 3; i++) {
      o.segments.add(_seg(o, _screenWidth * 0.22, -i * (segW + 2), segW, segW, o.definition));
      o.segments.add(_seg(o, _screenWidth * 0.78, -i * (segW + 2), segW, segW, o.definition));
    }
    o.gapX = _screenWidth / 2;
    o.gapWidth = _screenWidth * 0.32;
  }

  void _buildAsteroidCluster(Obstacle o) {
    final gapX = _nextGapX(maxShift: 80);
    final gh = _gapHalf + 8;
    final count = 3 + _rng.nextInt(3);
    var placed = 0;
    var tries = 0;
    while (placed < count && tries < 24) {
      tries++;
      final size = GameConfig.asteroidMinSize +
          _rng.nextDouble() * (GameConfig.asteroidMaxSize - GameConfig.asteroidMinSize);
      final x = _rng.nextDouble() * (_screenWidth - 50) + 25;
      if ((x - gapX).abs() < gh + size / 2) continue;
      final yOff = _rng.nextDouble() * 36 - 18;
      final seg = _seg(o, x, yOff, size, size, o.definition, tag: SegmentTag.asteroid);
      seg.drift = (_rng.nextDouble() - 0.5) * 18;
      seg.spinSpeed = (_rng.nextDouble() - 0.5) * 1.4;
      o.segments.add(seg);
      placed++;
    }
    o.gapX = gapX;
    o.gapWidth = gh * 2;
  }

  void _buildEnergyMine(Obstacle o) {
    final gapX = _nextGapX(maxShift: 70);
    final count = 2 + _rng.nextInt(2);
    var placed = 0;
    var tries = 0;
    while (placed < count && tries < 16) {
      tries++;
      final x = _rng.nextDouble() * (_screenWidth - 80) + 40;
      if ((x - gapX).abs() < _gapHalf + GameConfig.mineRadius) continue;
      final seg = _seg(
        o,
        x,
        _rng.nextDouble() * 24,
        GameConfig.mineRadius * 2,
        GameConfig.mineRadius * 2,
        o.definition,
        tag: SegmentTag.mine,
      );
      o.segments.add(seg);
      placed++;
    }
    o.gapX = gapX;
    o.gapWidth = _gapHalf * 2;
  }

  void _buildElectricField(Obstacle o) {
    final fieldX = (_lastGapX < _screenWidth / 2)
        ? _screenWidth * 0.62
        : _screenWidth * 0.38;
    final segW = GameConfig.segmentSize;
    final half = GameConfig.electricFieldWidth / 2;
    for (int y = 0; y < 3; y++) {
      o.segments.add(_seg(o, fieldX - half - segW / 2, -y * (segW + 2), segW, segW, o.definition));
      o.segments.add(_seg(o, fieldX + half + segW / 2, -y * (segW + 2), segW, segW, o.definition));
    }
    final fieldDef = ObstacleDefinition(
      type: o.definition.type,
      name: 'Electric',
      material: ObstacleMaterial.electric,
    );
    for (double x = fieldX - half + 8; x < fieldX + half - 8; x += segW * 0.55) {
      o.segments.add(_seg(
        o,
        x,
        -segW,
        segW * 0.5,
        segW * 2.2,
        fieldDef,
        tag: SegmentTag.field,
        destructible: true,
        health: 1,
      ));
    }
    o.gapX = fieldX < _screenWidth / 2 ? fieldX + half + 50 : fieldX - half - 50;
    o.gapWidth = 70;
  }

  void _buildSplitWall(Obstacle o) {
    o.oscillationAmplitude = 28;
    o.centerX = _screenWidth / 2;
    final gapX = _nextGapX(maxShift: 50);
    final segW = GameConfig.segmentSize;
    for (double x = segW / 2; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < _gapHalf) continue;
      o.segments.add(_seg(o, x, 0, segW, segW, o.definition));
    }
    o.gapX = gapX;
    o.gapWidth = _gapHalf * 2;
  }

  void _buildZigzagBarrier(Obstacle o) {
    final minG = validator.minGapWidth(beginner: beginner) + 8;
    var gap = _nextGapX(maxShift: 40);
    final segW = GameConfig.segmentSize;
    for (int row = 0; row < 3; row++) {
      final shift = row.isEven ? 0.0 : min(70.0, _screenWidth * 0.22);
      gap = (gap + (row.isEven ? shift : -shift)).clamp(60.0, _screenWidth - 60.0);
      for (double x = segW / 2; x < _screenWidth; x += segW + 2) {
        if ((x - gap).abs() < minG / 2) continue;
        o.segments.add(_seg(o, x, -row * (segW + 10), segW * 1.15, segW, o.definition));
      }
    }
    o.gapX = gap;
    o.gapWidth = minG;
  }

  void _buildNarrowWindow(Obstacle o) {
    final gapX = _nextGapX(maxShift: 50);
    final minG = validator.minGapWidth(narrow: true);
    _wallWithGap(o, gapX, gapHalf: minG / 2);
  }

  void _buildBreakableWall(Obstacle o) {
    final gapX = _nextGapX(maxShift: 55);
    final segW = GameConfig.segmentSize;
    final gh = _gapHalf;
    for (double x = segW / 2; x < _screenWidth; x += segW + 2) {
      final inSafe = (x - gapX).abs() < gh;
      final dest = true;
      final hp = inSafe ? 1 : o.definition.defaultHealth;
      o.segments.add(_seg(
        o,
        x,
        0,
        segW,
        segW,
        o.definition,
        destructible: dest,
        health: hp,
      ));
    }
    o.gapX = gapX;
    o.gapWidth = gh * 2;
  }

  void _buildComboBasicLaser(Obstacle o) {
    final gapX = _nextGapX(maxShift: 60);
    _wallWithGap(o, gapX, yOff: -GameConfig.segmentSize * 2.2);
    final laserDef = ObstacleDefinition(
      type: ObstacleType.laserGate,
      name: 'Laser',
      material: ObstacleMaterial.laser,
    );
    _wallWithGap(o, gapX, yOff: 0, def: laserDef, tag: SegmentTag.laser);
  }

  void _spawnCoinGroup(List<Coin> coins, List<Coin>? coinPool, {bool alongGap = false}) {
    if (coins.where((c) => c.active).length >= GameConfig.maxActiveCoins) return;
    final count = 2 + _rng.nextInt(5);
    final startX = alongGap
        ? _lastGapX + (_rng.nextDouble() - 0.5) * 20
        : _rng.nextDouble() * (_screenWidth - 80) + 40;
    final pattern = alongGap ? 0 : _rng.nextInt(3);
    for (int i = 0; i < count; i++) {
      late double cx, cy;
      switch (pattern) {
        case 0:
          cx = startX;
          cy = -i * 26.0 - 40;
          break;
        case 1:
          cx = startX + sin(i * 0.8) * 36;
          cy = -i * 26.0 - 40;
          break;
        default:
          cx = (_rng.nextDouble() * (_screenWidth - 70) + 35);
          cy = -i * 22.0 - 40;
      }
      cx = cx.clamp(GameConfig.powerDecisionMargin, _screenWidth - GameConfig.powerDecisionMargin);
      _spawnSingleCoin(cx, cy, coins, coinPool);
    }
  }

  void _spawnSafeCoinTrail(List<Coin> coins, List<Coin>? coinPool, double gapX) {
    for (int i = 0; i < 4; i++) {
      _spawnSingleCoin(gapX, -i * 24.0 - 50, coins, coinPool);
    }
  }

  void _spawnSingleCoin(double x, double y, List<Coin> coins, List<Coin>? coinPool) {
    if (coinPool != null) {
      for (final c in coinPool) {
        if (!c.active) {
          c.resetCoin(x, y);
          if (!coins.contains(c)) coins.add(c);
          return;
        }
      }
    }
    final coin = Coin()..resetCoin(x, y);
    coins.add(coin);
  }

  bool validateReachability(double x) {
    if (x < GameConfig.powerDecisionMargin) return false;
    if (x > _screenWidth - GameConfig.powerDecisionMargin) return false;
    return (x - _lastGapX).abs() < _screenWidth * 0.42;
  }

  void _spawnPowerUp(
    List<PowerUpEntity> powerUps,
    List<PowerUpEntity>? powerUpPool, {
    required double survivalTime,
    PowerType? preferred,
  }) {
    if (powerUps.where((p) => p.active).length >= GameConfig.maxActivePowerUpsWorld) {
      return;
    }
    final type = preferred ?? _rollPower(survivalTime);
    var x = _lastGapX + (_rng.nextDouble() - 0.5) * 36;
    x = x.clamp(GameConfig.powerDecisionMargin, _screenWidth - GameConfig.powerDecisionMargin);
    if (!validateReachability(x)) x = _lastGapX;
    const y = -48.0;

    if (powerUpPool != null) {
      for (final p in powerUpPool) {
        if (!p.active) {
          p.resetPowerUp(x, y, type);
          if (!powerUps.contains(p)) powerUps.add(p);
          return;
        }
      }
    }
    powerUps.add(PowerUpEntity.create(x, y, type));
  }

  PowerType _rollPower(double survivalTime) {
    final allowed = PowerDefinitions.introOrder(runsPlayed);
    final defs = PowerDefinitions.all.where((p) => allowed.contains(p.type)).toList();
    final weights = defs
        .map((p) => PowerDefinitions.rarityWeight(p.rarity, survivalTime: survivalTime))
        .toList();
    final total = weights.fold<double>(0, (s, w) => s + w);
    var roll = _rng.nextDouble() * total;
    for (int i = 0; i < defs.length; i++) {
      roll -= weights[i];
      if (roll <= 0) return defs[i].type;
    }
    return defs.last.type;
  }

  void debugSpawnPower(List<PowerUpEntity> list, PowerType type, {List<PowerUpEntity>? pool}) {
    _spawnPowerUp(list, pool, survivalTime: 30, preferred: type);
  }

  void reset() {
    _obstacleTimer = 0.4;
    _coinTimer = 0;
    _powerUpTimer = 2.5;
    _lastGapX = _screenWidth / 2;
    _restTimer = 0;
    _recentTypes.clear();
    _recentFamilies.clear();
    _recentGaps.clear();
    _lastRating = 1;
    debugRejected = 0;
  }
}
