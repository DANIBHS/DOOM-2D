import 'package:flutter/material.dart';
import '../utils/constants.dart';

class WaveCompleteScreen extends StatelessWidget {
  final int level;
  final int kills;
  final int score;
  final VoidCallback onNextLevel;

  const WaveCompleteScreen({
    super.key,
    required this.level,
    required this.kills,
    required this.score,
    required this.onNextLevel,
  });

  String get levelName {
    switch (level) {
      case 0:
        return 'LEVEL 1: SURVIVED!';
      case 1:
        return 'LEVEL 2: SURVIVED!';
      case 2:
        return 'LEVEL 3: SURVIVED!';
      default:
        return 'LEVEL COMPLETE!';
    }
  }

  String get survivalTime {
    switch (level) {
      case 0:
        return '10 MINUTES';
      case 1:
        return '20 MINUTES';
      case 2:
        return '40 MINUTES';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DoomColors.menuBg.withOpacity(0.9),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: DoomColors.darkGray,
            border: Border.all(color: DoomColors.hudBorder, width: 4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                levelName,
                style: const TextStyle(
                  color: DoomColors.healthGreen,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                survivalTime,
                style: const TextStyle(
                  color: DoomColors.timerColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              // Stats
              _buildStat('KILLS', kills.toString(), DoomColors.scoreColor),
              const SizedBox(height: 15),
              _buildStat('SCORE', score.toString(), DoomColors.scoreColor),
              const SizedBox(height: 40),

              // Continue button
              ElevatedButton(
                onPressed: onNextLevel,
                style: ElevatedButton.styleFrom(
                  backgroundColor: DoomColors.menuButton,
                  foregroundColor: DoomColors.textWhite,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 20,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: Text(level < 2 ? 'NEXT LEVEL' : 'FINAL LEVEL'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              color: DoomColors.textGray,
              fontSize: 18,
            ),
            textAlign: TextAlign.right,
          ),
        ),
        const SizedBox(width: 20),
        SizedBox(
          width: 150,
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }
}
