/// Audio Service
/// Handles sound effects and background music

import 'package:audioplayers/audioplayers.dart';
import '../utils/constants.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();
  
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  
  bool _isInitialized = false;
  bool _soundEnabled = true;
  bool _musicEnabled = false;
  
  /// Initialize audio service
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Configure audio players
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
      
      _isInitialized = true;
    } catch (e) {
      print('Error initializing audio: $e');
    }
  }
  
  /// Set sound enabled/disabled
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }
  
  /// Set music enabled/disabled
  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
    if (!enabled) {
      stopMusic();
    }
  }
  
  /// Play dice roll sound effect
  Future<void> playDiceRoll() async {
    if (!_soundEnabled) return;
    await _playSound(SoundFiles.diceRoll);
  }
  
  /// Play token move sound effect
  Future<void> playTokenMove() async {
    if (!_soundEnabled) return;
    await _playSound(SoundFiles.tokenMove);
  }
  
  /// Play token capture sound effect
  Future<void> playTokenCapture() async {
    if (!_soundEnabled) return;
    await _playSound(SoundFiles.tokenCapture);
  }
  
  /// Play win sound effect
  Future<void> playWin() async {
    if (!_soundEnabled) return;
    await _playSound(SoundFiles.win);
  }
  
  /// Play a sound effect
  Future<void> _playSound(String fileName) async {
    if (!_isInitialized) await initialize();
    
    try {
      await _sfxPlayer.play(AssetSource(fileName));
    } catch (e) {
      // Sound file might not exist yet - silent fail for development
      print('Could not play sound: $fileName ($e)');
    }
  }
  
  /// Start background music
  Future<void> startMusic() async {
    if (!_musicEnabled) return;
    if (!_isInitialized) await initialize();
    
    try {
      await _audioPlayer.play(AssetSource(SoundFiles.backgroundMusic));
    } catch (e) {
      print('Could not play background music: $e');
    }
  }
  
  /// Stop background music
  Future<void> stopMusic() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      print('Error stopping music: $e');
    }
  }
  
  /// Pause background music
  Future<void> pauseMusic() async {
    try {
      await _audioPlayer.pause();
    } catch (e) {
      print('Error pausing music: $e');
    }
  }
  
  /// Resume background music
  Future<void> resumeMusic() async {
    if (!_musicEnabled) return;
    try {
      await _audioPlayer.resume();
    } catch (e) {
      print('Error resuming music: $e');
    }
  }
  
  /// Dispose audio resources
  Future<void> dispose() async {
    try {
      await _audioPlayer.dispose();
      await _sfxPlayer.dispose();
      _isInitialized = false;
    } catch (e) {
      print('Error disposing audio: $e');
    }
  }
}
