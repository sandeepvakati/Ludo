/// Game Screen
/// Main game interface with board, dice, and player info

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/game_provider.dart';
import '../game/ludo_controller.dart';
import '../widgets/board_widget.dart';
import '../widgets/dice_widget.dart';
import '../widgets/player_panel.dart';
import '../services/audio_service.dart';
import '../services/ad_service.dart';
import 'win_screen.dart';

class GameScreen extends StatefulWidget {
  final bool isVsAI;
  final int playerCount;
  
  const GameScreen({
    Key? key,
    this.isVsAI = true,
    this.playerCount = 1,
  }) : super(key: key);
  
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late ConfettiController _confettiController;
  bool _showPauseMenu = false;
  
  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    // Initialize game after a short delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGame();
    });
  }
  
  void _initializeGame() {
    final provider = Provider.of<GameProvider>(context, listen: false);
    List<Player> players = [];
    
    // Create human player (always Red - index 0)
    players.add(Player(
      id: 0,
      name: 'Player 1',
      color: PlayerColor.red,
      isAI: false,
    ));
    
    if (widget.isVsAI) {
      // Add AI opponents
      for (int i = 1; i < widget.playerCount + 2 && i < 4; i++) {
        players.add(Player(
          id: i,
          name: 'Bot ${i}',
          color: [PlayerColor.green, PlayerColor.yellow, PlayerColor.blue][i - 1],
          isAI: true,
          aiDifficulty: GameConfig.aiMedium,
        ));
      }
    } else {
      // Local multiplayer - add more human players
      for (int i = 1; i < widget.playerCount && i < 4; i++) {
        players.add(Player(
          id: i,
          name: 'Player ${i + 1}',
          color: [PlayerColor.green, PlayerColor.yellow, PlayerColor.blue][i - 1],
          isAI: false,
        ));
      }
    }
    
    provider.controller.initializeGame(players);
  }
  
  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, child) {
        final controller = provider.controller;
        
        // Check for game over
        if (controller.isGameOver) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _confettiController.play();
            AudioService().playWin();
            AdService().showInterstitialAd();
            
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => WinScreen(
                  winners: controller.winners,
                  players: controller._players, // Access via reflection or make public
                ),
              ),
            );
          });
        }
        
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.purple.shade100,
                  Colors.white,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Top bar with pause button
                  _buildTopBar(controller),
                  
                  // Player panels
                  _buildPlayerPanels(controller),
                  
                  // Game board
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: BoardWidget(
                        playerTokens: controller.currentPlayer != null
                            ? controller.getPlayerTokens(controller.currentPlayerIndex)
                            : [],
                        currentPlayerIndex: controller.currentPlayerIndex,
                        validMoveTokenIndices: _getValidMoveIndices(controller),
                        onTokenTap: (tokenIndex) => _handleTokenTap(controller, tokenIndex),
                      ),
                    ),
                  ),
                  
                  // Dice and controls
                  _buildDiceArea(controller, provider),
                  
                  // Confetti overlay
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      particleDrag: 0.05,
                      emissionFrequency: 0.05,
                      numberOfParticles: 30,
                      gravity: 0.1,
                      shouldLoop: false,
                      colors: PlayerColor.all,
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomSheet: _showPauseMenu ? _buildPauseMenu(provider) : null,
        );
      },
    );
  }
  
  Widget _buildTopBar(LudoController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.purple),
            onPressed: () => _confirmExit(),
          ),
          Text(
            controller.currentPlayer != null
                ? "${controller.currentPlayer!.name}'s Turn"
                : 'Loading...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: controller.currentPlayer?.color ?? Colors.grey,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.pause_circle_filled, color: Colors.purple, size: 32),
            onPressed: () => setState(() => _showPauseMenu = true),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPlayerPanels(LudoController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: controller._players.length,
        itemBuilder: (context, index) {
          var player = controller.getPlayer(index);
          if (player == null) return const SizedBox();
          
          return SizedBox(
            width: 120,
            child: CompactPlayerPanel(
              player: player,
              tokensFinished: player.tokensFinished,
              isCurrentPlayer: index == controller.currentPlayerIndex,
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildDiceArea(LudoController controller, GameProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Current player info
          if (controller.currentPlayer != null)
            Column(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: controller.currentPlayer!.color,
                  child: Icon(
                    controller.currentPlayer!.isAI ? Icons.robot : Icons.person,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.currentPlayer!.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          
          // Dice
          DiceWidget(
            value: controller.lastDiceValue ?? 1,
            isRolling: controller.gameState == GameState.movingToken,
            isEnabled: controller.gameState == GameState.waitingForRoll && 
                       controller.isPlayerTurn,
            playerColor: controller.currentPlayer?.color ?? Colors.purple,
            onRoll: () async {
              await AudioService().playDiceRoll();
              await controller.rollDice();
            },
          ),
          
          // Instructions
          SizedBox(
            width: 120,
            child: Text(
              _getInstructions(controller),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _getInstructions(LudoController controller) {
    switch (controller.gameState) {
      case GameState.waitingForRoll:
        return 'Tap dice to roll';
      case GameState.waitingForMove:
        return 'Select a token to move';
      case GameState.movingToken:
        return 'Moving...';
      default:
        return '';
    }
  }
  
  Set<int> _getValidMoveIndices(LudoController controller) {
    if (controller.lastDiceValue == null) return {};
    return controller.getValidMoves(
      controller.currentPlayerIndex,
      controller.lastDiceValue!,
    ).toSet();
  }
  
  void _handleTokenTap(LudoController controller, int tokenIndex) async {
    if (controller.gameState != GameState.waitingForMove) return;
    if (!controller.getValidMoves(controller.currentPlayerIndex, controller.lastDiceValue ?? 0).contains(tokenIndex)) {
      return;
    }
    
    await AudioService().playTokenMove();
    await controller.moveToken(tokenIndex);
  }
  
  Widget _buildPauseMenu(GameProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Game Paused',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _buildMenuButton(
            icon: Icons.play_arrow,
            text: 'Resume',
            onTap: () => setState(() => _showPauseMenu = false),
          ),
          _buildMenuButton(
            icon: Icons.refresh,
            text: 'Restart Game',
            onTap: () {
              setState(() => _showPauseMenu = false);
              _initializeGame();
            },
          ),
          _buildMenuButton(
            icon: Icons.settings,
            text: 'Settings',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          _buildMenuButton(
            icon: Icons.home,
            text: 'Exit to Menu',
            color: Colors.red,
            onTap: _confirmExit,
          ),
        ],
      ),
    );
  }
  
  Widget _buildMenuButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          icon: Icon(icon, color: color ?? Colors.purple),
          label: Text(text, style: TextStyle(color: color ?? Colors.purple)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            side: BorderSide(color: color ?? Colors.purple),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: onTap,
        ),
      ),
    );
  }
  
  void _confirmExit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Game'),
        content: const Text('Are you sure you want to exit? Progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Exit game screen
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Exit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
