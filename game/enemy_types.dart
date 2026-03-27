import 'enemy.dart';

/// Fast, low-health ranged enemy
class Imp extends Enemy {
  Imp({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 40,
          speed: 90.0,
          contactDamage: 8,
          projectileDamage: 10,
          attackCooldown: 1.5,
          radius: 11.0,
          canShoot: true,
          scoreValue: 100,
          typeName: 'Imp',
        );
}

/// Slow, high-health melee enemy
class Demon extends Enemy {
  Demon({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 120,
          speed: 55.0,
          contactDamage: 25,
          projectileDamage: 0,
          attackCooldown: 0.8,
          radius: 16.0,
          canShoot: false,
          scoreValue: 200,
          typeName: 'Demon',
        );
}

/// Flying, medium enemy with ranged attack
class Cacodemon extends Enemy {
  Cacodemon({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 80,
          speed: 65.0,
          contactDamage: 12,
          projectileDamage: 15,
          attackCooldown: 2.0,
          radius: 18.0,
          canShoot: true,
          scoreValue: 300,
          typeName: 'Cacodemon',
        );
}

/// NEW: Baron of Hell - Tank enemy with high damage
class BaronOfHell extends Enemy {
  BaronOfHell({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 300,
          speed: 45.0,
          contactDamage: 40,
          projectileDamage: 25,
          attackCooldown: 2.5,
          radius: 20.0,
          canShoot: true,
          scoreValue: 1000,
          typeName: 'Baron of Hell',
        );
}

/// NEW: Archvile - Support enemy that resurrects dead enemies
class Archvile extends Enemy {
  Archvile({required double x, required double y})
      : super(
          x: x,
          y: y,
          health: 150,
          speed: 70.0,
          contactDamage: 15,
          projectileDamage: 30,
          attackCooldown: 3.0,
          radius: 14.0,
          canShoot: true,
          scoreValue: 800,
          typeName: 'Archvile',
        );

  // Special ability: can resurrect nearby dead enemies (implemented in game_engine)
  bool canResurrect = true;
  double resurrectCooldown = 10.0;
  double _resurrectTimer = 0;

  void updateResurrectTimer(double dt) {
    if (_resurrectTimer > 0) {
      _resurrectTimer -= dt;
      if (_resurrectTimer <= 0) {
        canResurrect = true;
      }
    }
  }

  void useResurrect() {
    canResurrect = false;
    _resurrectTimer = resurrectCooldown;
  }
}
