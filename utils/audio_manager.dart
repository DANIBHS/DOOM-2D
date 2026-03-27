import 'package:audioplayers/audioplayers.dart';

/// Audio manager for DOOM 2D with full audioplayers integration
class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  // Audio players
  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  double _sfxVolume = 0.7;
  double _musicVolume = 0.5;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;

  Future<void> initialize() async {
    // Set release mode for music (loop)
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    await _musicPlayer.setVolume(_musicVolume);
    
    // SFX player (one-shot)
    await _sfxPlayer.setReleaseMode(ReleaseMode.release);
    await _sfxPlayer.setVolume(_sfxVolume);
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
  }

  void toggleMusic() {
    _musicEnabled = !_musicEnabled;
    if (!_musicEnabled) {
      stopMusic();
    }
  }

  void setSfxVolume(double volume) {
    _sfxVolume = volume.clamp(0.0, 1.0);
    _sfxPlayer.setVolume(_sfxVolume);
  }

  void setMusicVolume(double volume) {
    _musicVolume = volume.clamp(0.0, 1.0);
    _musicPlayer.setVolume(_musicVolume);
  }

  // ===== SOUND EFFECTS =====
  
  void playShoot() {
    if (!_soundEnabled) return;
    _playSfx('audio/shoot.mp3');
  }

  void playShotgun() {
    if (!_soundEnabled) return;
    _playSfx('audio/shotgun.mp3');
  }

  void playPlasma() {
    if (!_soundEnabled) return;
    _playSfx('audio/plasma.mp3');
  }

  void playRocketLaunch() {
    if (!_soundEnabled) return;
    _playSfx('audio/rocket.mp3');
  }

  void playBFGFire() {
    if (!_soundEnabled) return;
    _playSfx('audio/bfg.mp3');
  }

  void playChaingun() {
    if (!_soundEnabled) return;
    _playSfx('audio/chaingun.mp3');
  }

  void playEnemyHit() {
    if (!_soundEnabled) return;
    _playSfx('audio/enemy_hit.mp3');
  }

  void playEnemyDeath() {
    if (!_soundEnabled) return;
    _playSfx('audio/enemy_death.mp3');
  }

  void playPlayerHurt() {
    if (!_soundEnabled) return;
    _playSfx('audio/player_hurt.mp3');
  }

  void playPickup() {
    if (!_soundEnabled) return;
    _playSfx('audio/pickup.mp3');
  }

  void playDoorOpen() {
    if (!_soundEnabled) return;
    _playSfx('audio/door.mp3');
  }

  void playExplosion() {
    if (!_soundEnabled) return;
    _playSfx('audio/explosion.mp3');
  }

  void playWaveComplete() {
    if (!_soundEnabled) return;
    _playSfx('audio/wave_complete.mp3');
  }

  void playLevelComplete() {
    if (!_soundEnabled) return;
    _playSfx('audio/level_complete.mp3');
  }

  void playGameOver() {
    if (!_soundEnabled) return;
    _playSfx('audio/game_over.mp3');
  }

  // ===== MUSIC =====

  Future<void> playMenuMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.stop();
      await _musicPlayer.play(AssetSource('audio/menu_music.mp3'));
    } catch (e) {
      print('Error playing menu music: $e');
    }
  }

  Future<void> playGameMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.stop();
      await _musicPlayer.play(AssetSource('audio/game_music.mp3'));
    } catch (e) {
      print('Error playing game music: $e');
    }
  }

  Future<void> playBossMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.stop();
      await _musicPlayer.play(AssetSource('audio/boss_music.mp3'));
    } catch (e) {
      print('Error playing boss music: $e');
    }
  }

  Future<void> stopMusic() async {
    await _musicPlayer.stop();
  }

  // ===== PRIVATE METHODS =====

  void _playSfx(String path) {
    try {
      // Create new player for overlapping sounds
      final player = AudioPlayer();
      player.setVolume(_sfxVolume);
      player.play(AssetSource(path));
      player.onPlayerComplete.listen((_) {
        player.dispose();
      });
    } catch (e) {
      print('Error playing SFX: $e');
    }
  }

  Future<void> dispose() async {
    await _musicPlayer.dispose();
    await _sfxPlayer.dispose();
  }
}
