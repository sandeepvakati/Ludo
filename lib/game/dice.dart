/// Dice Logic and Animation Controller

import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class DiceController extends ChangeNotifier {
  int _currentValue = 1;
  bool _isRolling = false;
  final Random _random = Random();
  
  // For tracking consecutive 6s
  int _consecutiveSixes = 0;
  
  int get currentValue => _currentValue;
  bool get isRolling => _isRolling;
  int get consecutiveSixes => _consecutiveSixes;
  
  /// Roll the dice and return the value
  Future<int> roll() async {
    if (_isRolling) return _currentValue;
    
    _isRolling = true;
    notifyListeners();
    
    // Animate dice roll
    const rollDuration = Duration(milliseconds: AnimationDuration.diceRoll);
    const frameDuration = Duration(milliseconds: 50);
    
    var stopwatch = Stopwatch()..start();
    
    while (stopwatch.elapsed < rollDuration) {
      await Future.delayed(frameDuration);
      _currentValue = _random.nextInt(6) + 1;
      notifyListeners();
    }
    
    // Final value
    _currentValue = _random.nextInt(6) + 1;
    
    // Track consecutive 6s
    if (_currentValue == DiceConfig.sixValue) {
      _consecutiveSixes++;
    } else {
      _consecutiveSixes = 0;
    }
    
    _isRolling = false;
    notifyListeners();
    
    return _currentValue;
  }
  
  /// Check if player should skip turn due to triple 6s
  bool shouldSkipTurn() {
    return GameConfig.tripleSixSkip && _consecutiveSixes >= 3;
  }
  
  /// Reset consecutive six counter (called when turn changes naturally)
  void resetConsecutiveSixes() {
    _consecutiveSixes = 0;
    notifyListeners();
  }
  
  /// Reset dice state
  void reset() {
    _currentValue = 1;
    _isRolling = false;
    _consecutiveSixes = 0;
    notifyListeners();
  }
  
  /// Check if rolled a 6 (grants extra turn)
  bool get rolledSix => _currentValue == DiceConfig.sixValue;
}
