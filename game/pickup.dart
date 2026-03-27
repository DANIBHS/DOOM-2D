import '../utils/constants.dart';

/// Represents an item pickup in the game world
class Pickup {
  double x;
  double y;
  PickupType type;
  bool isActive;
  double bobTimer; // For visual bobbing effect
  final double radius = 12.0;

  Pickup({
    required this.x,
    required this.y,
    required this.type,
    this.isActive = true,
    this.bobTimer = 0,
  });

  void update(double dt) {
    bobTimer += dt * 3.0;
  }

  /// Visual Y offset for bobbing animation
  double get bobOffset => 3.0 * (bobTimer % 6.283).abs();

  void collect() {
    isActive = false;
  }
  
  /// Get the weapon type from pickup type
  WeaponType? getWeaponType() {
    switch (type) {
      case PickupType.shotgunPickup:
        return WeaponType.shotgun;
      case PickupType.chaingunPickup:
        return WeaponType.chaingun;
      case PickupType.rocketPickup:
        return WeaponType.rocketLauncher;
      case PickupType.plasmaRiflePickup:
        return WeaponType.plasmaRifle;
      case PickupType.bfgPickup:
        return WeaponType.bfg9000;
      default:
        return null;
    }
  }
}
