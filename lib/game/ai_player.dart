/// AI Player Logic
/// Handles computer opponent decision-making

import 'dart:math';
import '../utils/constants.dart';
import '../game/token.dart';
import 'ludo_controller.dart';

class AIPlayer {
  final int difficulty; // 0 = Easy, 1 = Medium, 2 = Hard
  final Random _random = Random();
  
  AIPlayer({required this.difficulty});
  
  /// Choose which token to move for the AI player
  /// Returns the token index (0-3) or -1 if no valid move
  int chooseTokenToMove({
    required LudoController controller,
    required int playerId,
    required int diceValue,
  }) {
    final playerTokens = controller.getPlayerTokens(playerId);
    final validMoves = <int>[];
    
    // Find all valid moves
    for (int i = 0; i < playerTokens.length; i++) {
      if (_isValidMove(playerTokens[i], diceValue, controller, playerId)) {
        validMoves.add(i);
      }
    }
    
    if (validMoves.isEmpty) return -1;
    if (validMoves.length == 1) return validMoves.first;
    
    // Choose based on difficulty
    switch (difficulty) {
      case GameConfig.aiEasy:
        return _chooseRandom(validMoves);
      case GameConfig.aiMedium:
        return _chooseMedium(validMoves, playerTokens, diceValue, controller, playerId);
      case GameConfig.aiHard:
        return _chooseBest(validMoves, playerTokens, diceValue, controller, playerId);
      default:
        return _chooseRandom(validMoves);
    }
  }
  
  bool _isValidMove(Token token, int diceValue, LudoController controller, int playerId) {
    if (token.state == TokenState.finished) return false;
    
    // Check if can move out of base
    if (token.state == TokenState.inBase) {
      return diceValue == DiceConfig.sixValue;
    }
    
    // Check if move would exceed finish (only if strict mode)
    if (GameConfig.strictMode) {
      int stepsNeeded = Token.totalStepsToFinish - token.stepsTaken;
      if (diceValue > stepsNeeded) return false;
    }
    
    return true;
  }
  
  int _chooseRandom(List<int> validMoves) {
    return validMoves[_random.nextInt(validMoves.length)];
  }
  
  int _chooseMedium(
    List<int> validMoves,
    List<Token> tokens,
    int diceValue,
    LudoController controller,
    int playerId,
  ) {
    // Priority 1: Capture opponent
    for (int idx in validMoves) {
      if (_wouldCapture(idx, tokens, diceValue, controller, playerId)) {
        return idx;
      }
    }
    
    // Priority 2: Move out of base
    for (int idx in validMoves) {
      if (tokens[idx].state == TokenState.inBase) {
        return idx;
      }
    }
    
    // Priority 3: Move token closest to finish
    return _getClosestToFinish(validMoves, tokens);
  }
  
  int _chooseBest(
    List<int> validMoves,
    List<Token> tokens,
    int diceValue,
    LudoController controller,
    int playerId,
  ) {
    Map<int, double> scores = {};
    
    for (int idx in validMoves) {
      scores[idx] = _calculateMoveScore(idx, tokens, diceValue, controller, playerId);
    }
    
    // Find highest score
    int bestMove = validMoves.first;
    double bestScore = scores[bestMove]!;
    
    for (int idx in validMoves) {
      if (scores[idx]! > bestScore) {
        bestScore = scores[idx]!;
        bestMove = idx;
      }
    }
    
    return bestMove;
  }
  
  double _calculateMoveScore(
    int tokenIndex,
    List<Token> tokens,
    int diceValue,
    LudoController controller,
    int playerId,
  ) {
    double score = 0;
    Token token = tokens[tokenIndex];
    
    // Weight factors for AI decision making
    const captureWeight = 100.0;
    const safeSquareWeight = 50.0;
    const exitBaseWeight = 40.0;
    const progressWeight = 1.0;
    const finishTokenWeight = 80.0;
    const blockWeight = 30.0;
    const dangerAvoidanceWeight = 60.0;
    
    // Calculate simulated position after move
    int simulatedSteps = token.stepsTaken + diceValue;
    bool wouldFinish = simulatedSteps >= Token.totalStepsToFinish;
    
    // Bonus for finishing a token
    if (wouldFinish) {
      score += finishTokenWeight;
    }
    
    // Bonus for capturing opponent
    if (_wouldCapture(tokenIndex, tokens, diceValue, controller, playerId)) {
      score += captureWeight;
    }
    
    // Bonus for moving to safe square
    if (_wouldLandOnSafeSquare(token, diceValue)) {
      score += safeSquareWeight;
    }
    
    // Bonus for exiting base
    if (token.state == TokenState.inBase) {
      score += exitBaseWeight;
    }
    
    // Progress towards finish
    score += simulatedSteps * progressWeight;
    
    // Bonus for forming blocks with own tokens
    if (_wouldFormBlock(tokenIndex, tokens, diceValue, playerId)) {
      score += blockWeight;
    }
    
    // Avoid dangerous squares (where opponents might capture)
    if (_wouldLandInDanger(token, diceValue, controller, playerId)) {
      score -= dangerAvoidanceWeight;
    }
    
    return score;
  }
  
  bool _wouldCapture(int tokenIndex, List<Token> tokens, int diceValue, 
                     LudoController controller, int playerId) {
    Token token = tokens[tokenIndex];
    
    if (token.state == TokenState.inBase) return false;
    
    // Simulate new position
    int newSteps = token.stepsTaken + diceValue;
    int newPos;
    
    if (newSteps >= BoardConfig.totalPathSquares) {
      return false; // Can't capture in home column
    } else {
      newPos = (token.getStartPosOnMainPath() + newSteps) % BoardConfig.totalPathSquares;
    }
    
    // Check if any opponent is on this square
    for (int p = 0; p < 4; p++) {
      if (p == playerId) continue;
      
      var opponentTokens = controller.getPlayerTokens(p);
      for (var oppToken in opponentTokens) {
        if (oppToken.state == TokenState.onBoard && 
            oppToken.position == newPos &&
            !oppToken.isOnSafeSquare()) {
          return true;
        }
      }
    }
    
    return false;
  }
  
  bool _wouldLandOnSafeSquare(Token token, int diceValue) {
    if (token.state == TokenState.inBase) return false;
    
    int newSteps = token.stepsTaken + diceValue;
    
    if (newSteps >= BoardConfig.totalPathSquares) {
      return false; // Home column squares are safe by default (no captures there)
    }
    
    int newPos = (token.getStartPosOnMainPath() + newSteps) % BoardConfig.totalPathSquares;
    return BoardConfig.safeSquares.contains(newPos);
  }
  
  bool _wouldFormBlock(int tokenIndex, List<Token> tokens, int diceValue, int playerId) {
    Token token = tokens[tokenIndex];
    
    if (token.state == TokenState.inBase) return false;
    
    int newSteps = token.stepsTaken + diceValue;
    
    if (newSteps >= BoardConfig.totalPathSquares) {
      return false;
    }
    
    int newPos = (token.getStartPosOnMainPath() + newSteps) % BoardConfig.totalPathSquares;
    
    // Check if another own token is on this square
    for (int i = 0; i < tokens.length; i++) {
      if (i == tokenIndex) continue;
      if (tokens[i].state == TokenState.onBoard && tokens[i].position == newPos) {
        return true;
      }
    }
    
    return false;
  }
  
  bool _wouldLandInDanger(Token token, int diceValue, 
                          LudoController controller, int playerId) {
    if (token.state == TokenState.inBase) return false;
    
    int newSteps = token.stepsTaken + diceValue;
    
    if (newSteps >= BoardConfig.totalPathSquares) {
      return false;
    }
    
    int newPos = (token.getStartPosOnMainPath() + newSteps) % BoardConfig.totalPathSquares;
    
    // Safe squares are not dangerous
    if (BoardConfig.safeSquares.contains(newPos)) return false;
    
    // Check if any opponent could reach this square on their next turn
    for (int p = 0; p < 4; p++) {
      if (p == playerId) continue;
      
      var opponentTokens = controller.getPlayerTokens(p);
      for (var oppToken in opponentTokens) {
        if (oppToken.state != TokenState.onBoard) continue;
        
        // Check if opponent is within 6 steps
        int oppStepsNeeded = (newPos - oppToken.position + BoardConfig.totalPathSquares) 
                            % BoardConfig.totalPathSquares;
        
        if (oppStepsNeeded > 0 && oppStepsNeeded <= 6) {
          return true; // Dangerous position
        }
      }
    }
    
    return false;
  }
  
  int _getClosestToFinish(List<int> validMoves, List<Token> tokens) {
    int bestIdx = validMoves.first;
    int bestSteps = tokens[bestIdx].stepsTaken;
    
    for (int idx in validMoves) {
      if (tokens[idx].stepsTaken > bestSteps) {
        bestSteps = tokens[idx].stepsTaken;
        bestIdx = idx;
      }
    }
    
    return bestIdx;
  }
}
