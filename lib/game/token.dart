/// Token Model
/// Represents a single Ludo token/piece

import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum TokenState {
  inBase,      // Token is in home base (not yet on board)
  onBoard,     // Token is moving on the main path
  inHomeColumn, // Token is in the final home column
  finished     // Token has reached the center (finished)
}

class Token {
  final int id; // 0-3 for each player's tokens
  final int playerId; // Which player this token belongs to (0-3)
  final Color playerColor;
  
  TokenState state = TokenState.inBase;
  
  // Position tracking
  int position = -1; // -1 = in base, 0-51 = main path, 100+ = home column
  
  // Steps taken (for calculating position)
  int stepsTaken = 0;
  
  // Total steps needed to finish (52 path + 6 home column = 57, but we use different logic)
  static const int totalStepsToFinish = 57; // 51 path squares + 6 home column
  
  Token({
    required this.id,
    required this.playerId,
    required this.playerColor,
  });
  
  /// Check if token can be moved out of base (needs roll of 6)
  bool canMoveOutOfBase() {
    return state == TokenState.inBase;
  }
  
  /// Get the starting position on main path for this player
  int getStartPosOnMainPath() {
    switch (playerId) {
      case 0: return BoardConfig.redStartPos;
      case 1: return BoardConfig.greenStartPos;
      case 2: return BoardConfig.yellowStartPos;
      case 3: return BoardConfig.blueStartPos;
      default: return 0;
    }
  }
  
  /// Move token out of base onto the board
  void moveOutOfBase() {
    if (state == TokenState.inBase) {
      state = TokenState.onBoard;
      position = getStartPosOnMainPath();
      stepsTaken = 0;
    }
  }
  
  /// Move token forward by given steps
  /// Returns true if move was successful
  bool moveForward(int steps) {
    if (state == TokenState.inBase) {
      return false; // Can't move from base without rolling 6
    }
    
    if (state == TokenState.finished) {
      return false; // Already finished
    }
    
    stepsTaken += steps;
    
    // Check if entering home column
    if (stepsTaken >= BoardConfig.totalPathSquares) {
      state = TokenState.inHomeColumn;
      position = 100 + (stepsTaken - BoardConfig.totalPathSquares);
      
      // Check if finished (reached center)
      if (stepsTaken >= totalStepsToFinish) {
        state = TokenState.finished;
        position = 999; // Special value for finished
      }
    } else {
      // On main path - calculate actual position with offset
      state = TokenState.onBoard;
      position = (getStartPosOnMainPath() + stepsTaken) % BoardConfig.totalPathSquares;
    }
    
    return true;
  }
  
  /// Get current grid coordinates (row, col) for rendering
  (int, int) getGridPosition() {
    switch (state) {
      case TokenState.inBase:
        var basePositions = HomeBasePositions.getForPlayer(playerId);
        var pos = basePositions[id];
        return pos;
        
      case TokenState.onBoard:
        if (position >= 0 && position < mainPath.length) {
          return mainPath[position];
        }
        return (0, 0);
        
      case TokenState.inHomeColumn:
        var homeColIndex = position - 100;
        var homePositions = HomeColumnPositions.getForPlayer(playerId);
        if (homeColIndex >= 0 && homeColIndex < homePositions.length) {
          return homePositions[homeColIndex];
        }
        return (7, 7); // Center fallback
        
      case TokenState.finished:
        return (7, 7); // Center of board
        
      default:
        return (0, 0);
    }
  }
  
  /// Reset token to initial state
  void reset() {
    state = TokenState.inBase;
    position = -1;
    stepsTaken = 0;
  }
  
  /// Check if this token is on a safe square
  bool isOnSafeSquare() {
    if (state != TokenState.onBoard) return false;
    return BoardConfig.safeSquares.contains(position);
  }
  
  @override
  String toString() {
    return 'Token(id: $id, player: $playerId, state: $state, pos: $position, steps: $stepsTaken)';
  }
}
