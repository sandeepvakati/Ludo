/// Ludo Game Controller
/// Main game logic, turn management, and state handling

import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../game/token.dart';
import '../game/dice.dart';
import '../game/ai_player.dart';

enum GameState {
  notStarted,
  waitingForRoll,
  waitingForMove,
  movingToken,
  gameOver,
}

class Player {
  final int id;
  final String name;
  final Color color;
  final bool isAI;
  final int aiDifficulty;
  int tokensFinished = 0;
  
  Player({
    required this.id,
    required this.name,
    required this.color,
    this.isAI = false,
    this.aiDifficulty = GameConfig.aiEasy,
  });
}

class LudoController extends ChangeNotifier {
  // Game state
  GameState _gameState = GameState.notStarted;
  int _currentPlayerIndex = 0;
  int? _lastDiceValue;
  int _consecutiveSixes = 0;
  
  // Players and tokens
  List<Player> _players = [];
  Map<int, List<Token>> _playerTokens = {};
  
  // AI controllers
  Map<int, AIPlayer> _aiPlayers = {};
  
  // Winners list for ranking
  List<int> _winners = [];
  
  // Getters
  GameState get gameState => _gameState;
  int get currentPlayerIndex => _currentPlayerIndex;
  Player? get currentPlayer => _players.isNotEmpty ? _players[_currentPlayerIndex] : null;
  int? get lastDiceValue => _lastDiceValue;
  List<int> get winners => List.unmodifiable(_winners);
  bool get isGameOver => _gameState == GameState.gameOver;
  
  /// Initialize game with players
  void initializeGame(List<Player> players) {
    _players = players;
    _playerTokens.clear();
    _aiPlayers.clear();
    _winners.clear();
    _currentPlayerIndex = 0;
    _lastDiceValue = null;
    _consecutiveSixes = 0;
    
    // Create tokens for each player
    for (var player in players) {
      _playerTokens[player.id] = List.generate(
        BoardConfig.tokensPerPlayer,
        (i) => Token(id: i, playerId: player.id, playerColor: player.color),
      );
      
      // Create AI controller if needed
      if (player.isAI) {
        _aiPlayers[player.id] = AIPlayer(difficulty: player.aiDifficulty);
      }
    }
    
    _gameState = GameState.waitingForRoll;
    notifyListeners();
  }
  
  /// Get tokens for a specific player
  List<Token> getPlayerTokens(int playerId) {
    return _playerTokens[playerId] ?? [];
  }
  
  /// Get all tokens on a specific board position
  List<Token> getTokensAtPosition(int position) {
    List<Token> tokens = [];
    for (var playerTokens in _playerTokens.values) {
      for (var token in playerTokens) {
        if (token.state == TokenState.onBoard && token.position == position) {
          tokens.add(token);
        }
      }
    }
    return tokens;
  }
  
  /// Roll dice for current player
  Future<int> rollDice() async {
    if (_gameState != GameState.waitingForRoll) return _lastDiceValue ?? 1;
    
    _gameState = GameState.movingToken;
    notifyListeners();
    
    // Simulate dice roll animation delay
    await Future.delayed(const Duration(milliseconds: AnimationDuration.diceRoll));
    
    final random = Random();
    _lastDiceValue = random.nextInt(6) + 1;
    
    // Track consecutive sixes
    if (_lastDiceValue == 6) {
      _consecutiveSixes++;
    } else {
      _consecutiveSixes = 0;
    }
    
    notifyListeners();
    
    // Check for triple six skip
    if (GameConfig.tripleSixSkip && _consecutiveSixes >= 3) {
      _consecutiveSixes = 0;
      _lastDiceValue = null;
      _nextTurn();
      return 0; // No move
    }
    
    // Check valid moves
    var validMoves = getValidMoves(_currentPlayerIndex, _lastDiceValue!);
    
    if (validMoves.isEmpty) {
      // No valid moves, skip turn after delay
      await Future.delayed(const Duration(milliseconds: 500));
      _lastDiceValue = null;
      _nextTurn();
    } else if (validMoves.length == 1 && GameConfig.autoMoveSingleToken) {
      // Auto-move if only one option
      await Future.delayed(const Duration(milliseconds: 300));
      await moveToken(validMoves.first);
    } else {
      _gameState = GameState.waitingForMove;
      notifyListeners();
    }
    
    return _lastDiceValue!;
  }
  
  /// Get list of valid token indices that can be moved
  List<int> getValidMoves(int playerId, int diceValue) {
    var tokens = getPlayerTokens(playerId);
    List<int> validMoves = [];
    
    for (int i = 0; i < tokens.length; i++) {
      var token = tokens[i];
      
      if (token.state == TokenState.finished) continue;
      
      // Can move out of base with 6
      if (token.state == TokenState.inBase) {
        if (diceValue == 6) {
          validMoves.add(i);
        }
        continue;
      }
      
      // Check if move is valid (considering strict mode)
      int stepsNeeded = Token.totalStepsToFinish - token.stepsTaken;
      
      if (GameConfig.strictMode) {
        if (diceValue <= stepsNeeded) {
          validMoves.add(i);
        }
      } else {
        validMoves.add(i);
      }
    }
    
    return validMoves;
  }
  
  /// Move a specific token
  Future<void> moveToken(int tokenIndex) async {
    if (_gameState != GameState.waitingForMove && _gameState != GameState.movingToken) {
      return;
    }
    
    var tokens = getPlayerTokens(_currentPlayerIndex);
    if (tokenIndex < 0 || tokenIndex >= tokens.length) return;
    
    var token = tokens[tokenIndex];
    int diceValue = _lastDiceValue ?? 0;
    
    if (diceValue == 0) return;
    
    _gameState = GameState.movingToken;
    notifyListeners();
    
    // Move out of base
    if (token.state == TokenState.inBase) {
      if (diceValue == 6) {
        token.moveOutOfBase();
        await _playMoveAnimation(token);
      }
    } else {
      // Move forward
      int oldPosition = token.position;
      token.moveForward(diceValue);
      await _playMoveAnimation(token);
      
      // Check for captures (only if landed on main path)
      if (token.state == TokenState.onBoard) {
        await _checkCaptures(token);
      }
      
      // Check if token finished
      if (token.state == TokenState.finished) {
        _players[_currentPlayerIndex].tokensFinished++;
        await _checkWinCondition();
      }
    }
    
    notifyListeners();
    
    // Determine if player gets another turn
    bool extraTurn = diceValue == 6 || token.state == TokenState.finished;
    
    if (extraTurn && _gameState != GameState.gameOver) {
      _lastDiceValue = null;
      _gameState = GameState.waitingForRoll;
      
      // If AI player, trigger next roll
      if (_players[_currentPlayerIndex].isAI) {
        await _triggerAIMove();
      }
    } else {
      _lastDiceValue = null;
      _nextTurn();
    }
    
    notifyListeners();
  }
  
  Future<void> _playMoveAnimation(Token token) async {
    // Animation delay - can be enhanced with actual animations
    await Future.delayed(const Duration(milliseconds: AnimationDuration.tokenMove));
  }
  
  Future<void> _checkCaptures(Token movedToken) async {
    for (int p = 0; p < _players.length; p++) {
      if (p == _currentPlayerIndex) continue;
      
      var opponentTokens = getPlayerTokens(p);
      for (var oppToken in opponentTokens) {
        if (oppToken.state != TokenState.onBoard) continue;
        if (oppToken.position != movedToken.position) continue;
        if (oppToken.isOnSafeSquare()) continue;
        
        // Capture! Send opponent back to base
        oppToken.reset();
        await Future.delayed(const Duration(milliseconds: AnimationDuration.tokenCapture));
      }
    }
  }
  
  Future<void> _checkWinCondition() async {
    if (_players[_currentPlayerIndex].tokensFinished >= BoardConfig.tokensPerPlayer) {
      _winners.add(_currentPlayerIndex);
      
      // Check if game is over (all but one player finished or only one player)
      int finishedPlayers = _players.where((p) => p.tokensFinished >= BoardConfig.tokensPerPlayer).length;
      
      if (finishedPlayers >= _players.length - 1 && _players.length > 1) {
        _gameState = GameState.gameOver;
        
        // Add remaining players to winners list
        for (int i = 0; i < _players.length; i++) {
          if (!_winners.contains(i)) {
            _winners.add(i);
          }
        }
      }
    }
  }
  
  void _nextTurn() {
    // Find next player who hasn't finished all tokens
    do {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
    } while (_players[_currentPlayerIndex].tokensFinished >= BoardConfig.tokensPerPlayer 
             && _players.length > 1);
    
    _consecutiveSixes = 0;
    _gameState = GameState.waitingForRoll;
    notifyListeners();
    
    // If AI player, trigger move
    if (_players[_currentPlayerIndex].isAI && _gameState != GameState.gameOver) {
      _triggerAIMove();
    }
  }
  
  Future<void> _triggerAIMove() async {
    if (!_players[_currentPlayerIndex].isAI) return;
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    int diceValue = await rollDice();
    
    if (diceValue > 0 && _gameState == GameState.waitingForMove) {
      await Future.delayed(const Duration(milliseconds: 300));
      
      var aiPlayer = _aiPlayers[_currentPlayerIndex];
      int tokenIndex = aiPlayer!.chooseTokenToMove(
        controller: this,
        playerId: _currentPlayerIndex,
        diceValue: diceValue,
      );
      
      if (tokenIndex >= 0) {
        await moveToken(tokenIndex);
      }
    }
  }
  
  /// Reset the game
  void reset() {
    _gameState = GameState.notStarted;
    _currentPlayerIndex = 0;
    _lastDiceValue = null;
    _consecutiveSixes = 0;
    _players.clear();
    _playerTokens.clear();
    _aiPlayers.clear();
    _winners.clear();
    notifyListeners();
  }
  
  /// Get player by index
  Player? getPlayer(int index) {
    if (index < 0 || index >= _players.length) return null;
    return _players[index];
  }
  
  /// Check if a specific player can interact (not AI turn)
  bool get isPlayerTurn => !_players[_currentPlayerIndex].isAI;
}

