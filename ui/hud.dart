import 'package:flutter/material.dart';
import '../game/game_engine.dart';
import '../utils/constants.dart';

class HudOverlay extends StatelessWidget {
  final GameEngine engine;

  const HudOverlay({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final player = engine.player;
    final weapon = engine.weaponManager.current;

    // Health percentage
    double healthPercent = player.health / player.maxHealth;
    Color healthColor = healthPercent > 0.6
        ? DoomColors.healthGreen
        : healthPercent > 0.3
            ? DoomColors.healthYellow
            : DoomColors.healthRed;

    return SafeArea(
      child: Stack(
        children: [
          // Top bar with timer and score
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Level info
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LEVEL ${engine.currentLevel + 1}',
                        style: const TextStyle(
                          color: DoomColors.textWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'WAVE ${engine.waveNumber}',
                        style: const TextStyle(
                          color: DoomColors.textGray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  // Timer (BIG AND CENTERED)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: DoomColors.hudBackground,
                      border: Border.all(color: DoomColors.timerColor, width: 2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'TIME',
                          style: TextStyle(
                            color: DoomColors.textGray,
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          engine.timeRemainingFormatted,
                          style: const TextStyle(
                            color: DoomColors.timerColor,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Score and kills
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'SCORE: ${player.score}',
                        style: const TextStyle(
                          color: DoomColors.scoreColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'KILLS: ${engine.killCount + engine.totalKills}',
                        style: const TextStyle(
                          color: DoomColors.textGray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom left - Health
          Positioned(
            bottom: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DoomColors.hudBackground,
                border: Border.all(color: DoomColors.hudBorder, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HEALTH',
                    style: TextStyle(
                      color: DoomColors.textGray,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.favorite,
                        color: healthColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${player.health}',
                        style: TextStyle(
                          color: healthColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 120,
                    height: 8,
                    decoration: BoxDecoration(
                      color: DoomColors.darkGray,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: healthPercent,
                      child: Container(
                        decoration: BoxDecoration(
                          color: healthColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom center - Weapon & Ammo
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DoomColors.hudBackground,
                  border: Border.all(color: DoomColors.hudBorder, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      weapon.name.toUpperCase(),
                      style: const TextStyle(
                        color: DoomColors.textWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.circle,
                          color: DoomColors.ammoColor,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          player.currentWeapon == WeaponType.pistol
                              ? '∞'
                              : '${player.ammo[player.currentWeapon] ?? 0}',
                          style: const TextStyle(
                            color: DoomColors.ammoColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom right - Enemies remaining
          Positioned(
            bottom: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DoomColors.hudBackground,
                border: Border.all(color: DoomColors.hudBorder, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'ENEMIES',
                    style: TextStyle(
                      color: DoomColors.textGray,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.bug_report,
                        color: DoomColors.impBody,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${engine.enemiesRemaining}',
                        style: const TextStyle(
                          color: DoomColors.textWhite,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
