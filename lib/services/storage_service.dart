/// Storage Service
/// Handles local data persistence using SharedPreferences

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _musicEnabledKey = 'music_enabled';
  static const String _vibrationEnabledKey = 'vibration_enabled';
  static const String _themeKey = 'selected_theme';
  static const String _tripleSixSkipKey = 'triple_six_skip';
  static const String _strictModeKey = 'strict_mode';
  
  /// Get SharedPreferences instance
  Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();
  
  // Sound Settings
  
  Future<bool> getSoundEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_soundEnabledKey) ?? true;
  }
  
  Future<void> saveSoundEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_soundEnabledKey, value);
  }
  
  // Music Settings
  
  Future<bool> getMusicEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_musicEnabledKey) ?? false;
  }
  
  Future<void> saveMusicEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_musicEnabledKey, value);
  }
  
  // Vibration Settings
  
  Future<bool> getVibrationEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_vibrationEnabledKey) ?? true;
  }
  
  Future<void> saveVibrationEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_vibrationEnabledKey, value);
  }
  
  // Theme Settings
  
  Future<int> getTheme() async {
    final prefs = await _prefs;
    return prefs.getInt(_themeKey) ?? 0;
  }
  
  Future<void> saveTheme(int value) async {
    final prefs = await _prefs;
    await prefs.setInt(_themeKey, value);
  }
  
  // Game Rules
  
  Future<bool> getTripleSixSkip() async {
    final prefs = await _prefs;
    return prefs.getBool(_tripleSixSkipKey) ?? true;
  }
  
  Future<void> saveTripleSixSkip(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_tripleSixSkipKey, value);
  }
  
  Future<bool> getStrictMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_strictModeKey) ?? false;
  }
  
  Future<void> saveStrictMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_strictModeKey, value);
  }
  
  // Player Statistics
  
  Future<int> getWins(int playerId) async {
    final prefs = await _prefs;
    return prefs.getInt('wins_player_$playerId') ?? 0;
  }
  
  Future<void> incrementWins(int playerId) async {
    final prefs = await _prefs;
    int currentWins = await getWins(playerId);
    await prefs.setInt('wins_player_$playerId', currentWins + 1);
  }
  
  Future<int> getGamesPlayed(int playerId) async {
    final prefs = await _prefs;
    return prefs.getInt('games_played_player_$playerId') ?? 0;
  }
  
  Future<void> recordGameResult(int playerId, bool isWin) async {
    final prefs = await _prefs;
    int gamesPlayed = await getGamesPlayed(playerId);
    await prefs.setInt('games_played_player_$playerId', gamesPlayed + 1);
    
    if (isWin) {
      await incrementWins(playerId);
    }
  }
  
  // Save Game State (for resume feature)
  
  Future<void> saveGameState(Map<String, dynamic> gameState) async {
    final prefs = await _prefs;
    // Simple implementation - can be enhanced with JSON serialization
    await prefs.setBool('game_saved', true);
    // Add more detailed state saving as needed
  }
  
  Future<Map<String, dynamic>?> loadGameState() async {
    final prefs = await _prefs;
    bool hasSavedGame = prefs.getBool('game_saved') ?? false;
    
    if (!hasSavedGame) return null;
    
    // Return saved state - can be enhanced with full state restoration
    return {'saved': true};
  }
  
  Future<void> clearGameState() async {
    final prefs = await _prefs;
    await prefs.remove('game_saved');
  }
  
  // High Scores
  
  Future<List<Map<String, dynamic>>> getHighScores() async {
    final prefs = await _prefs;
    List<Map<String, dynamic>> scores = [];
    
    for (int i = 0; i < 4; i++) {
      int wins = await getWins(i);
      int games = await getGamesPlayed(i);
      double winRate = games > 0 ? (wins / games * 100) : 0;
      
      scores.add({
        'playerId': i,
        'wins': wins,
        'gamesPlayed': games,
        'winRate': winRate,
      });
    }
    
    // Sort by wins descending
    scores.sort((a, b) => b['wins'].compareTo(a['wins']));
    
    return scores;
  }
  
  // Clear all data (for testing or reset)
  
  Future<void> clearAllData() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
