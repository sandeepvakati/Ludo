/// Win Screen
/// Displays game results with confetti celebration

import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../game/ludo_controller.dart';
import '../utils/constants.dart';
import '../services/ad_service.dart';
import 'home_screen.dart';

class WinScreen extends StatefulWidget {
  final List<int> winners;
  final List<Player> players;
  
  const WinScreen({
    Key? key,
    required this.winners,
    required this.players,
  }) : super(key: key);
  
  @override
  State<WinScreen> createState() => _WinScreenState();
}

class _WinScreenState extends State<WinScreen> {
  late ConfettiController _confettiController;
  
  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 5));
    _confettiController.play();
  }
  
  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    if (widget.winners.isEmpty || widget.players.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    int winnerIndex = widget.winners.first;
    Player winner = widget.players[winnerIndex];
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              winner.color.withOpacity(0.3),
              Colors.white,
              winner.color.withOpacity(0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Confetti
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  particleDrag: 0.05,
                  emissionFrequency: 0.05,
                  numberOfParticles: 50,
                  gravity: 0.1,
                  shouldLoop: true,
                  colors: PlayerColor.all,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Trophy icon
              Icon(
                Icons.emoji_events,
                size: 100,
                color: Colors.amber.shade600,
              ),
              
              const SizedBox(height: 20),
              
              // Winner announcement
              Text(
                '🎉 ${winner.name} Wins! 🎉',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: winner.color,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 30),
              
              // Rankings
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rankings',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Ranked list
                      ...widget.winners.asMap().entries.map((entry) {
                        int rank = entry.key + 1;
                        int playerIndex = entry.value;
                        Player player = widget.players[playerIndex];
                        
                        return _buildRankItem(player, rank);
                      }),
                      
                      // Add non-winners
                      ...List.generate(widget.players.length - widget.winners.length, (index) {
                        int playerIndex = widget.winners.last + index + 1;
                        if (playerIndex >= widget.players.length) return const SizedBox();
                        Player player = widget.players[playerIndex];
                        return _buildRankItem(player, widget.players.length - index);
                      }).reversed,
                    ],
                  ),
                ),
              ),
              
              // Action buttons
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.home),
                        label: const Text('Main Menu'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          AdService().showInterstitialAd();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const HomeScreen()),
                            (route) => false,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.replay),
                        label: const Text('Play Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: winner.color,
                          foregroundColor: _getContrastColor(winner.color),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildRankItem(Player player, int rank) {
    String medal;
    Color medalColor;
    
    switch (rank) {
      case 1:
        medal = '🥇';
        medalColor = Colors.amber;
        break;
      case 2:
        medal = '🥈';
        medalColor = Colors.grey.shade400;
        break;
      case 3:
        medal = '🥉';
        medalColor = Colors.brown.shade400;
        break;
      default:
        medal = '$rank';
        medalColor = Colors.grey;
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: rank == 1 
            ? player.color.withOpacity(0.1)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: rank == 1
            ? Border.all(color: player.color, width: 2)
            : null,
      ),
      child: Row(
        children: [
          // Rank/Medal
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: medalColor.withOpacity(0.2),
            ),
            child: Center(
              child: Text(
                medal,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Player info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${player.tokensFinished}/4 tokens finished',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          // Player color indicator
          CircleAvatar(
            radius: 12,
            backgroundColor: player.color,
            child: Icon(
              player.isAI ? Icons.robot : Icons.person,
              size: 16,
              color: _getContrastColor(player.color),
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getContrastColor(Color color) {
    double luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
