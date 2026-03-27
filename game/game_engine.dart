import 'dart:math';
import '../utils/constants.dart';
import '../utils/audio_manager.dart';
import 'player.dart';
import 'enemy.dart';
import 'enemy_types.dart';
import 'projectile.dart';
import 'pickup.dart';
import 'weapon.dart';
import 'game_map.dart';
import 'levels.dart';
import 'collision.dart';

/// Main game engine with HORDE MODE
class GameEngine {
  GameState state = GameState.menu;
  late Player player;
  late GameMap currentMap;
  late CollisionSystem collision;
  late WeaponManager weaponManager;
  List<Projectile> projectiles = [];
  int currentLevel = 0;
  int killCount = 0;
  int totalKills = 0;

  // HORDE MODE variables
  double levelTimer = 0;
  double levelDuration = 0;
  double spawnTimer = 0;
  double currentSpawnRate = GameConstants.baseSpawnRate;
  int waveNumber = 1;
  List<Enemy> deadEnemies = []; // For Archvile resurrection

  // Effects
  List<ParticleEffect> particles = [];
  List<Explosion> explosions = [];

  final AudioManager audio = AudioManager();

  GameEngine() {
    player = Player(x: 0, y: 0);
    weaponManager = WeaponManager();
    _loadLevel(0);
  }

  void _loadLevel(int level) {
    currentLevel = level;
    currentMap = Levels.getLevel(level);
    collision = CollisionSystem(currentMap);
    projectiles.clear();
    particles.clear();
    explosions.clear();
    deadEnemies.clear();
    killCount = 0;
    waveNumber = 1;

    // Set level duration based on level
    switch (level) {
      case 0:
        levelDuration = GameConstants.level1Duration; // 10 min
        break;
      case 1:
        levelDuration = GameConstants.level2Duration; // 20 min
        break;
      case 2:
        levelDuration = GameConstants.level3Duration; // 40 min
        break;
    }

    levelTimer = 0;
    spawnTimer = 0;
    currentSpawnRate = GameConstants.baseSpawnRate;

    player.reset(currentMap.playerSpawnX, currentMap.playerSpawnY);
    weaponManager = WeaponManager();
  }

  void startNewGame() {
    currentLevel = 0;
    totalKills = 0;
    player.fullReset(0, 0);
    _loadLevel(0);
    state = GameState.playing;
    audio.playGameMusic();
  }

  void nextLevel() {
    if (currentLevel + 1 >= GameConstants.totalLevels) {
      state = GameState.victory;
      audio.playLevelComplete();
      return;
    }

    totalKills += killCount;
    int savedScore = player.score;
    int savedHealth = player.health;

    // Keep weapons and ammo
    var savedAmmo = Map<WeaponType, int>.from(player.ammo);
    var savedWeapons = Map<WeaponType, bool>.from(player.weaponsOwned);
    var savedCurrentWeapon = player.currentWeapon;

    _loadLevel(currentLevel + 1);

    player.score = savedScore;
    player.health = savedHealth;
    player.ammo = savedAmmo;
    player.weaponsOwned = savedWeapons;
    player.currentWeapon = savedCurrentWeapon;
    
    state = GameState.playing;
  }

  void update(double dt) {
    if (state != GameState.playing) return;

    // Update timer
    levelTimer += dt;
    
    // Check if level completed (survived the duration)
    if (levelTimer >= levelDuration) {
      // Clear all enemies
      currentMap.enemies.clear();
      projectiles.clear();
      audio.playWaveComplete();
      state = GameState.waveComplete;
      return;
    }

    // Update spawn rate (increases over time)
    currentSpawnRate = GameConstants.baseSpawnRate + 
        (levelTimer / levelDuration) * GameConstants.spawnRateIncrease * 5;

    // Spawn enemies
    spawnTimer -= dt;
    if (spawnTimer <= 0 && currentMap.enemies.length < GameConstants.maxEnemiesOnScreen) {
      _spawnRandomEnemy();
      spawnTimer = 1.0 / currentSpawnRate;
    }

    // Update player
    player.update(dt);
    collision.resolvePlayerWallCollision(player);

    // Update weapon manager
    weaponManager.switchTo(player.currentWeapon);
    weaponManager.update(dt);

    // Handle shooting
    if (player.isShooting && player.hasAmmo()) {
      List<Projectile> newBullets = weaponManager.tryFire(player.x, player.y, player.angle);
      if (newBullets.isNotEmpty) {
        projectiles.addAll(newBullets);
        player.consumeAmmo(weaponManager.current.ammoPerShot);
      }
    }

    // Update enemies
    for (var enemy in currentMap.enemies) {
      if (!enemy.isActive) continue;
      enemy.update(dt, player.x, player.y);
      collision.resolveEnemyWallCollision(enemy);

      // Archvile special ability
      if (enemy is Archvile) {
        enemy.updateResurrectTimer(dt);
        if (enemy.canResurrect && deadEnemies.isNotEmpty) {
          _tryResurrectEnemy(enemy);
        }
      }

      // Enemy shooting
      if (enemy.shouldShoot(player.x, player.y)) {
        enemy.resetAttackTimer();
        projectiles.add(Projectile.enemyBullet(
          enemy.x, 
          enemy.y, 
          player.x, 
          player.y,
          damage: enemy.projectileDamage,
        ));
      }
    }

    // Update projectiles
    for (var proj in projectiles) {
      proj.update(dt);

      if (!proj.isActive) continue;

      // Wall collision
      if (collision.projectileHitsWall(proj)) {
        proj.isActive = false;
        if (proj.hasExplosion) {
          _createExplosion(proj.x, proj.y, proj.explosionRadius, proj.damage);
          audio.playExplosion();
        } else {
          _spawnImpactParticles(proj.x, proj.y);
        }
        continue;
      }

      if (proj.isPlayerBullet) {
        // Player bullet vs enemy
        Enemy? hitEnemy = collision.projectileHitsEnemy(proj, currentMap.enemies);
        if (hitEnemy != null) {
          proj.isActive = false;
          
          if (proj.hasExplosion) {
            _createExplosion(proj.x, proj.y, proj.explosionRadius, proj.damage);
            audio.playExplosion();
          } else {
            hitEnemy.takeDamage(proj.damage);
            audio.playEnemyHit();
            _spawnImpactParticles(proj.x, proj.y);

            if (hitEnemy.isDying) {
              player.score += hitEnemy.scoreValue;
              killCount++;
              audio.playEnemyDeath();
              _spawnDeathParticles(hitEnemy.x, hitEnemy.y);
              
              // Save dead enemy for potential resurrection
              deadEnemies.add(hitEnemy);
              if (deadEnemies.length > 10) deadEnemies.removeAt(0);
            }
          }
        }
      } else {
        // Enemy bullet vs player
        if (collision.projectileHitsPlayer(proj, player)) {
          proj.isActive = false;
          player.takeDamage(proj.damage);
          audio.playPlayerHurt();
        }
      }
    }

    // Update explosions
    for (var explosion in explosions) {
      explosion.update(dt);
    }

    // Contact damage
    Enemy? touchedEnemy = collision.playerTouchesEnemy(player, currentMap.enemies);
    if (touchedEnemy != null && touchedEnemy.canAttack) {
      player.takeDamage(touchedEnemy.contactDamage);
      touchedEnemy.resetAttackTimer();
      audio.playPlayerHurt();
    }

    // Pickups
    Pickup? touchedPickup = collision.playerTouchesPickup(player, currentMap.pickups);
    if (touchedPickup != null) {
      _handlePickup(touchedPickup);
    }

    // Door auto-open
    _checkDoors();

    // Check player death
    if (player.isDead) {
      state = GameState.gameOver;
      audio.playGameOver();
    }

    // Update particles
    for (var p in particles) {
      p.update(dt);
    }

    // Cleanup
    projectiles.removeWhere((p) => !p.isActive);
    currentMap.enemies.removeWhere((e) => e.isDead);
    currentMap.pickups.removeWhere((p) => !p.isActive);
    particles.removeWhere((p) => !p.isActive);
    explosions.removeWhere((e) => !e.isActive);
  }

  void _spawnRandomEnemy() {
    final random = Random();
    
    // Find random spawn point at map edges
    double spawnX, spawnY;
    int edge = random.nextInt(4); // 0=top, 1=right, 2=bottom, 3=left
    
    switch (edge) {
      case 0: // Top
        spawnX = random.nextDouble() * currentMap.pixelWidth;
        spawnY = 50;
        break;
      case 1: // Right
        spawnX = currentMap.pixelWidth - 50;
        spawnY = random.nextDouble() * currentMap.pixelHeight;
        break;
      case 2: // Bottom
        spawnX = random.nextDouble() * currentMap.pixelWidth;
        spawnY = currentMap.pixelHeight - 50;
        break;
      default: // Left
        spawnX = 50;
        spawnY = random.nextDouble() * currentMap.pixelHeight;
    }

    // Enemy type distribution based on level and time
    double difficulty = (currentLevel + 1) * (levelTimer / levelDuration);
    int roll = random.nextInt(100);

    Enemy enemy;
    if (difficulty < 0.3) {
      // Early game: mostly Imps
      if (roll < 70) {
        enemy = Imp(x: spawnX, y: spawnY);
      } else {
        enemy = Demon(x: spawnX, y: spawnY);
      }
    } else if (difficulty < 0.6) {
      // Mid game: Imps, Demons, Cacodemons
      if (roll < 40) {
        enemy = Imp(x: spawnX, y: spawnY);
      } else if (roll < 70) {
        enemy = Demon(x: spawnX, y: spawnY);
      } else {
        enemy = Cacodemon(x: spawnX, y: spawnY);
      }
    } else {
      // Late game: All enemy types including bosses
      if (roll < 25) {
        enemy = Imp(x: spawnX, y: spawnY);
      } else if (roll < 45) {
        enemy = Demon(x: spawnX, y: spawnY);
      } else if (roll < 65) {
        enemy = Cacodemon(x: spawnX, y: spawnY);
      } else if (roll < 85) {
        enemy = BaronOfHell(x: spawnX, y: spawnY);
      } else {
        enemy = Archvile(x: spawnX, y: spawnY);
      }
    }

    currentMap.enemies.add(enemy);
  }

  void _tryResurrectEnemy(Archvile archvile) {
    if (deadEnemies.isEmpty) return;
    
    // Find closest dead enemy within range
    Enemy? closestDead;
    double closestDist = 200.0;
    
    for (var dead in deadEnemies) {
      double dx = dead.x - archvile.x;
      double dy = dead.y - archvile.y;
      double dist = sqrt(dx * dx + dy * dy);
      
      if (dist < closestDist) {
        closestDist = dist;
        closestDead = dead;
      }
    }
    
    if (closestDead != null) {
      // Resurrect the enemy
      Enemy resurrected;
      if (closestDead is Imp) {
        resurrected = Imp(x: closestDead.x, y: closestDead.y);
      } else if (closestDead is Demon) {
        resurrected = Demon(x: closestDead.x, y: closestDead.y);
      } else if (closestDead is Cacodemon) {
        resurrected = Cacodemon(x: closestDead.x, y: closestDead.y);
      } else {
        return;
      }
      
      resurrected.health = resurrected.maxHealth ~/ 2; // Half health
      currentMap.enemies.add(resurrected);
      deadEnemies.remove(closestDead);
      archvile.useResurrect();
      
      // Visual effect
      _spawnResurrectParticles(resurrected.x, resurrected.y);
    }
  }

  void _createExplosion(double x, double y, double radius, int damage) {
    explosions.add(Explosion(x: x, y: y, radius: radius, maxLifetime: 0.5));
    _spawnExplosionParticles(x, y);
    
    // Damage all enemies in radius
    for (var enemy in currentMap.enemies) {
      if (enemy.isDead || enemy.isDying) continue;
      
      double dx = enemy.x - x;
      double dy = enemy.y - y;
      double dist = sqrt(dx * dx + dy * dy);
      
      if (dist < radius) {
        // Damage falls off with distance
        double damageMult = 1.0 - (dist / radius);
        int actualDamage = (damage * damageMult).round();
        enemy.takeDamage(actualDamage);
        
        if (enemy.isDying) {
          player.score += enemy.scoreValue;
          killCount++;
          audio.playEnemyDeath();
          _spawnDeathParticles(enemy.x, enemy.y);
          
          deadEnemies.add(enemy);
          if (deadEnemies.length > 10) deadEnemies.removeAt(0);
        }
      }
    }
  }

  void _handlePickup(Pickup pickup) {
    WeaponType? weaponType = pickup.getWeaponType();
    
    switch (pickup.type) {
      case PickupType.health:
        if (player.health < player.maxHealth) {
          player.heal(25);
          pickup.collect();
          audio.playPickup();
        }
        break;
      case PickupType.ammo:
        player.addAmmoForWeapon(player.currentWeapon, 20);
        pickup.collect();
        audio.playPickup();
        break;
      default:
        // Weapon pickups
        if (weaponType != null) {
          player.pickupWeapon(weaponType);
          pickup.collect();
          audio.playPickup();
        }
    }
  }

  void _checkDoors() {
    double r = player.radius + 5;
    int minCol = ((player.x - r) / GameConstants.tileSize).floor() - 1;
    int maxCol = ((player.x + r) / GameConstants.tileSize).floor() + 1;
    int minRow = ((player.y - r) / GameConstants.tileSize).floor() - 1;
    int maxRow = ((player.y + r) / GameConstants.tileSize).floor() + 1;

    for (int row = minRow; row <= maxRow; row++) {
      for (int col = minCol; col <= maxCol; col++) {
        if (currentMap.isDoor(col, row)) {
          if (collision.playerNearDoor(player, col, row)) {
            currentMap.openDoor(col, row);
            audio.playDoorOpen();
          }
        }
      }
    }
  }

  void _spawnImpactParticles(double x, double y) {
    final random = Random();
    for (int i = 0; i < 5; i++) {
      particles.add(ParticleEffect(
        x: x,
        y: y,
        dx: (random.nextDouble() - 0.5) * 100,
        dy: (random.nextDouble() - 0.5) * 100,
        lifetime: 0.3 + random.nextDouble() * 0.2,
        size: 2 + random.nextDouble() * 3,
        type: ParticleType.impact,
      ));
    }
  }

  void _spawnDeathParticles(double x, double y) {
    final random = Random();
    for (int i = 0; i < 12; i++) {
      particles.add(ParticleEffect(
        x: x,
        y: y,
        dx: (random.nextDouble() - 0.5) * 150,
        dy: (random.nextDouble() - 0.5) * 150,
        lifetime: 0.5 + random.nextDouble() * 0.5,
        size: 3 + random.nextDouble() * 5,
        type: ParticleType.death,
      ));
    }
  }

  void _spawnExplosionParticles(double x, double y) {
    final random = Random();
    for (int i = 0; i < 20; i++) {
      particles.add(ParticleEffect(
        x: x,
        y: y,
        dx: (random.nextDouble() - 0.5) * 200,
        dy: (random.nextDouble() - 0.5) * 200,
        lifetime: 0.6 + random.nextDouble() * 0.4,
        size: 4 + random.nextDouble() * 6,
        type: ParticleType.explosion,
      ));
    }
  }

  void _spawnResurrectParticles(double x, double y) {
    final random = Random();
    for (int i = 0; i < 15; i++) {
      particles.add(ParticleEffect(
        x: x,
        y: y,
        dx: (random.nextDouble() - 0.5) * 80,
        dy: (random.nextDouble() - 0.5) * 80,
        lifetime: 0.8 + random.nextDouble() * 0.3,
        size: 2 + random.nextDouble() * 4,
        type: ParticleType.resurrect,
      ));
    }
  }

  int get enemiesRemaining => currentMap.enemies.where((e) => e.isActive).length;
  
  double get timeRemaining => (levelDuration - levelTimer).clamp(0, levelDuration);
  
  String get timeRemainingFormatted {
    int minutes = (timeRemaining / 60).floor();
    int seconds = (timeRemaining % 60).floor();
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

enum ParticleType { impact, death, muzzle, explosion, resurrect }

class ParticleEffect {
  double x, y, dx, dy;
  double lifetime;
  double maxLifetime;
  double size;
  bool isActive;
  ParticleType type;

  ParticleEffect({
    required this.x,
    required this.y,
    required this.dx,
    required this.dy,
    required this.lifetime,
    this.size = 3,
    this.type = ParticleType.impact,
  })  : maxLifetime = lifetime,
        isActive = true;

  double get progress => 1.0 - (lifetime / maxLifetime);

  void update(double dt) {
    if (!isActive) return;
    x += dx * dt;
    y += dy * dt;
    dx *= 0.95;
    dy *= 0.95;
    lifetime -= dt;
    if (lifetime <= 0) isActive = false;
  }
}

class Explosion {
  double x, y, radius;
  double lifetime, maxLifetime;
  bool isActive = true;

  Explosion({
    required this.x,
    required this.y,
    required this.radius,
    required this.maxLifetime,
  }) : lifetime = maxLifetime;

  void update(double dt) {
    lifetime -= dt;
    if (lifetime <= 0) isActive = false;
  }

  double get progress => 1.0 - (lifetime / maxLifetime);
}
