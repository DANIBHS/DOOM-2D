import 'dart:math';
import '../utils/constants.dart';

/// Represents a projectile (bullet/plasma/rocket) in the game
class Projectile {
  double x;
  double y;
  double dx; // direction X
  double dy; // direction Y
  double speed;
  double radius;
  int damage;
  bool isPlayerBullet;
  bool isActive;
  ProjectileType projectileType;
  WeaponType weaponType;
  double lifetime;
  
  // Explosion properties
  bool hasExplosion;
  double explosionRadius;

  Projectile({
    required this.x,
    required this.y,
    required this.dx,
    required this.dy,
    required this.speed,
    required this.damage,
    required this.isPlayerBullet,
    this.projectileType = ProjectileType.bullet,
    this.weaponType = WeaponType.pistol,
    this.radius = GameConstants.bulletRadius,
    this.isActive = true,
    this.lifetime = 3.0,
    this.hasExplosion = false,
    this.explosionRadius = 0,
  });

  void update(double dt) {
    if (!isActive) return;

    x += dx * speed * dt;
    y += dy * speed * dt;

    lifetime -= dt;
    if (lifetime <= 0) {
      isActive = false;
    }
  }

  /// Create a player pistol bullet
  static Projectile playerPistol(double fromX, double fromY, double angle) {
    return Projectile(
      x: fromX,
      y: fromY,
      dx: cos(angle),
      dy: sin(angle),
      speed: GameConstants.bulletSpeed,
      damage: 20,
      isPlayerBullet: true,
      projectileType: ProjectileType.bullet,
      weaponType: WeaponType.pistol,
    );
  }

  /// Create player shotgun pellets (returns multiple projectiles)
  static List<Projectile> playerShotgun(double fromX, double fromY, double angle) {
    List<Projectile> pellets = [];
    final random = Random();
    for (int i = 0; i < 7; i++) {
      double spread = (random.nextDouble() - 0.5) * 0.6; // Wider spread
      pellets.add(Projectile(
        x: fromX,
        y: fromY,
        dx: cos(angle + spread),
        dy: sin(angle + spread),
        speed: GameConstants.bulletSpeed * 1.1,
        damage: 12,
        isPlayerBullet: true,
        projectileType: ProjectileType.shotgunPellet,
        weaponType: WeaponType.shotgun,
        lifetime: 1.5,
      ));
    }
    return pellets;
  }

  /// Create chaingun bullet (faster fire rate in weapon.dart)
  static Projectile playerChaingun(double fromX, double fromY, double angle) {
    final random = Random();
    double spread = (random.nextDouble() - 0.5) * 0.1; // Slight spread
    
    return Projectile(
      x: fromX,
      y: fromY,
      dx: cos(angle + spread),
      dy: sin(angle + spread),
      speed: GameConstants.bulletSpeed * 1.2,
      damage: 15,
      isPlayerBullet: true,
      projectileType: ProjectileType.bullet,
      weaponType: WeaponType.chaingun,
    );
  }

  /// Create rocket launcher projectile (splash damage)
  static Projectile playerRocket(double fromX, double fromY, double angle) {
    return Projectile(
      x: fromX,
      y: fromY,
      dx: cos(angle),
      dy: sin(angle),
      speed: GameConstants.rocketSpeed,
      damage: 100,
      isPlayerBullet: true,
      projectileType: ProjectileType.rocket,
      weaponType: WeaponType.rocketLauncher,
      radius: 8.0,
      hasExplosion: true,
      explosionRadius: GameConstants.explosionRadius,
      lifetime: 5.0,
    );
  }

  /// Create player plasma bolt
  static Projectile playerPlasma(double fromX, double fromY, double angle) {
    return Projectile(
      x: fromX,
      y: fromY,
      dx: cos(angle),
      dy: sin(angle),
      speed: GameConstants.bulletSpeed * 1.3,
      damage: 18,
      isPlayerBullet: true,
      projectileType: ProjectileType.plasma,
      weaponType: WeaponType.plasmaRifle,
      radius: 6.0,
    );
  }

  /// Create BFG 9000 ball (massive splash damage)
  static Projectile playerBFG(double fromX, double fromY, double angle) {
    return Projectile(
      x: fromX,
      y: fromY,
      dx: cos(angle),
      dy: sin(angle),
      speed: GameConstants.bulletSpeed * 0.8,
      damage: 500,
      isPlayerBullet: true,
      projectileType: ProjectileType.bfgBall,
      weaponType: WeaponType.bfg9000,
      radius: 16.0,
      hasExplosion: true,
      explosionRadius: GameConstants.explosionRadius * 2.5, // 200 radius
      lifetime: 6.0,
    );
  }

  /// Create an enemy projectile
  static Projectile enemyBullet(double fromX, double fromY, double toX, double toY, {int damage = 10}) {
    double angle = atan2(toY - fromY, toX - fromX);
    return Projectile(
      x: fromX,
      y: fromY,
      dx: cos(angle),
      dy: sin(angle),
      speed: GameConstants.bulletSpeed * 0.6,
      damage: damage,
      isPlayerBullet: false,
      projectileType: ProjectileType.enemyBullet,
      radius: 5.0,
    );
  }
}
