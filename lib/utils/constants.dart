/// Ludo Game Constants
/// Defines all fixed values for the game board, paths, and configuration

import 'package:flutter/material.dart';

class PlayerColor {
  static const Color red = Color(0xFFE53935);
  static const Color green = Color(0xFF43A047);
  static const Color yellow = Color(0xFFFDD835);
  static const Color blue = Color(0xFF1E88E5);
  
  static List<Color> get all => [red, green, yellow, blue];
  
  static String getName(Color color) {
    if (color == red) return 'Red';
    if (color == green) return 'Green';
    if (color == yellow) return 'Yellow';
    if (color == blue) return 'Blue';
    return 'Unknown';
  }
}

/// Board Configuration
class BoardConfig {
  // Total squares on the outer path
  static const int totalPathSquares = 52;
  
  // Number of tokens per player
  static const int tokensPerPlayer = 4;
  
  // Home column length (squares to reach center)
  static const int homeColumnLength = 6;
  
  // Safe squares indices (0-51) - tokens here cannot be captured
  static const List<int> safeSquares = [0, 8, 13, 21, 26, 34, 39, 47];
  
  // Star squares (visual only, same as safe squares)
  static const List<int> starSquares = safeSquares;
  
  // Starting positions for each player on the main path (0-51)
  static const int redStartPos = 0;
  static const int greenStartPos = 13;
  static const int yellowStartPos = 26;
  static const int blueStartPos = 39;
  
  // Grid size for rendering (board is divided into 15x15 cells)
  static const int gridSize = 15;
  
  // Center area coordinates (for home/finish)
  static const int centerStart = 6;
  static const int centerEnd = 8;
}

/// Player starting positions in grid coordinates (row, col)
/// Each player has a 2x2 home base area
class HomeBasePositions {
  // Red home base (top-left quadrant)
  static const List<(int, int)> red = [(2, 2), (2, 3), (3, 2), (3, 3)];
  
  // Green home base (top-right quadrant)
  static const List<(int, int)> green = [(2, 11), (2, 12), (3, 11), (3, 12)];
  
  // Yellow home base (bottom-right quadrant)
  static const List<(int, int)> yellow = [(11, 11), (11, 12), (12, 11), (12, 12)];
  
  // Blue home base (bottom-left quadrant)
  static const List<(int, int)> blue = [(11, 2), (11, 3), (12, 2), (12, 3)];
  
  static List<(int, int)> getForPlayer(int playerIndex) {
    switch (playerIndex) {
      case 0: return red;
      case 1: return green;
      case 2: return yellow;
      case 3: return blue;
      default: return red;
    }
  }
}

/// Main path coordinates in grid (row, col) - 52 squares clockwise from Red start
const List<(int, int)> mainPath = [
  // Red straight (6 squares before turn)
  (6, 1), (6, 2), (6, 3), (6, 4), (6, 5),
  // Up section
  (5, 6), (4, 6), (3, 6), (2, 6), (1, 6), (0, 6),
  // Top turn
  (0, 7), (0, 8),
  // Right section
  (1, 8), (2, 8), (3, 8), (4, 8), (5, 8),
  // Right straight
  (6, 9), (6, 10), (6, 11), (6, 12), (6, 13), (6, 14),
  // Bottom turn
  (7, 14), (8, 14),
  // Down section
  (8, 13), (8, 12), (8, 11), (8, 10), (8, 9),
  // Bottom straight
  (9, 8), (10, 8), (11, 8), (12, 8), (13, 8), (14, 8),
  // Left turn
  (14, 7), (14, 6),
  // Left section
  (13, 6), (12, 6), (11, 6), (10, 6), (9, 6),
  // Left straight back to start
  (8, 5), (8, 4), (8, 3), (8, 2), (8, 1), (8, 0),
  // Final turn before Red start
  (7, 0),
];

/// Home column paths for each player (leading to center)
/// Each player has 5 squares + center (position 6 = finished)
class HomeColumnPositions {
  // Red home column (from position 50 on main path)
  static const List<(int, int)> red = [
    (7, 1), (7, 2), (7, 3), (7, 4), (7, 5), (7, 6) // Last one is center
  ];
  
  // Green home column (from position 11 on main path)
  static const List<(int, int)> green = [
    (1, 7), (2, 7), (3, 7), (4, 7), (5, 7), (6, 7)
  ];
  
  // Yellow home column (from position 24 on main path)
  static const List<(int, int)> yellow = [
    (7, 13), (7, 12), (7, 11), (7, 10), (7, 9), (7, 8)
  ];
  
  // Blue home column (from position 37 on main path)
  static const List<(int, int)> blue = [
    (13, 7), (12, 7), (11, 7), (10, 7), (9, 7), (8, 7)
  ];
  
  static List<(int, int)> getForPlayer(int playerIndex) {
    switch (playerIndex) {
      case 0: return red;
      case 1: return green;
      case 2: return yellow;
      case 3: return blue;
      default: return red;
    }
  }
}

/// Game Configuration (toggleable rules)
class GameConfig {
  static bool tripleSixSkip = true; // Skip turn after 3 consecutive 6s
  static bool strictMode = false;   // Require exact roll to enter home
  static bool autoMoveSingleToken = true; // Auto-move when only one option
  
  // AI difficulty levels
  static const int aiEasy = 0;
  static const int aiMedium = 1;
  static const int aiHard = 2;
}

/// Dice configuration
class DiceConfig {
  static const int minRoll = 1;
  static const int maxRoll = 6;
  static const int sixValue = 6;
  static const int tokensNeededToStart = 1; // Need to roll 6 to start
}

/// Animation durations (milliseconds)
class AnimationDuration {
  static const int diceRoll = 500;
  static const tokenMove = 300;
  static const tokenCapture = 400;
  static const winCelebration = 3000;
}

/// Sound file names
class SoundFiles {
  static const String diceRoll = 'dice_roll.mp3';
  static const String tokenMove = 'token_move.mp3';
  static const String tokenCapture = 'token_capture.mp3';
  static const String win = 'win.mp3';
  static const String backgroundMusic = 'background_music.mp3';
}
