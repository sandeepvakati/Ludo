/// Game Provider
/// State management wrapper for LudoController

import 'package:flutter/material.dart';
import '../game/ludo_controller.dart';
import '../services/storage_service.dart';

class GameProvider extends ChangeNotifier {
  final LudoController _controller = LudoController();
  final StorageService _storageService = StorageService();
  
  // Settings
  bool _soundEnabled = true;
  bool _musicEnabled = false;
  bool _vibrationEnabled = true;
  int _selectedTheme = 0; // 0 = Classic, 1 = Dark, 2 = Neon
  
  LudoController get controller => _controller;
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  int get selectedTheme => _selectedTheme;
  
  /// Load settings from storage
  Future<void> loadSettings() async {
    _soundEnabled = await _storageService.getSoundEnabled();
    _musicEnabled = await _storageService.getMusicEnabled();
    _vibrationEnabled = await _storageService.getVibrationEnabled();
    _selectedTheme = await _storageService.getTheme();
    notifyListeners();
  }
  
  /// Save settings to storage
  Future<void> saveSettings() async {
    await _storageService.saveSoundEnabled(_soundEnabled);
    await _storageService.saveMusicEnabled(_musicEnabled);
    await _storageService.saveVibrationEnabled(_vibrationEnabled);
    await _storageService.saveTheme(_selectedTheme);
  }
  
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
  }
  
  void toggleMusic() {
    _musicEnabled = !_musicEnabled;
    notifyListeners();
  }
  
  void toggleVibration() {
    _vibrationEnabled = !_vibrationEnabled;
    notifyListeners();
  }
  
  void setTheme(int theme) {
    _selectedTheme = theme;
    notifyListeners();
  }
  
  /// Get theme colors
  ThemeData get currentTheme {
    switch (_selectedTheme) {
      case 1: // Dark
        return ThemeData.dark().copyWith(
          primarySwatch: Colors.purple,
          scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        );
      case 2: // Neon
        return ThemeData.dark().copyWith(
          primarySwatch: Colors.cyan,
          scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        );
      default: // Classic
        return ThemeData.light().copyWith(
          primarySwatch: Colors.purple,
        );
    }
  }
  
  /// Record win for a player
  Future<void> recordWin(int playerId, String playerName) async {
    await _storageService.incrementWins(playerId);
    await _storageService.recordGameResult(playerId, true);
  }
  
  /// Record loss for a player
  Future<void> recordLoss(int playerId) async {
    await _storageService.recordGameResult(playerId, false);
  }
  
  /// Get win statistics for a player
  Future<Map<String, int>> getPlayerStats(int playerId) async {
    int wins = await _storageService.getWins(playerId);
    int gamesPlayed = await _storageService.getGamesPlayed(playerId);
    return {'wins': wins, 'gamesPlayed': gamesPlayed};
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
