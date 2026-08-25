/// How to Play Screen
/// Game rules and instructions

import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('How to Play'),
        backgroundColor: Colors.purple.shade400,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Objective
          _buildSection(
            icon: Icons.flag,
            title: 'Objective',
            content: 'Be the first player to move all 4 of your tokens from your home base to the center of the board.',
            color: Colors.blue,
          ),
          
          const SizedBox(height: 16),
          
          // Getting Started
          _buildSection(
            icon: Icons.play_arrow,
            title: 'Getting Started',
            content: 'Each player starts with 4 tokens in their home base (colored corner). Roll a 6 to move a token out of your base onto the starting position.',
            color: Colors.green,
          ),
          
          const SizedBox(height: 16),
          
          // Movement
          _buildSection(
            icon: Icons.directions_run,
            title: 'Movement',
            content: '''• Tap the dice to roll
• The number rolled determines how many squares your token moves
• Tokens move clockwise around the board
• After rolling a 6, you get an extra turn''',
            color: Colors.orange,
          ),
          
          const SizedBox(height: 16),
          
          // Capturing
          _buildSection(
            icon: Icons.battle,
            title: 'Capturing Opponents',
            content: '''• Land on an opponent's token to send it back to their home base
• Safe squares (marked with stars) protect tokens from capture
• Multiple tokens on the same square form a block''',
            color: Colors.red,
          ),
          
          const SizedBox(height: 16),
          
          // Home Column
          _buildSection(
            icon: Icons.home,
            title: 'Home Column',
            content: '''• After completing a full lap, tokens enter the colored home column
• Move up the home column towards the center
• Exact roll needed to reach the center (in strict mode)''',
            color: Colors.purple,
          ),
          
          const SizedBox(height: 16),
          
          // Special Rules
          _buildSection(
            icon: Icons.rule,
            title: 'Special Rules',
            content: '''• Triple Six: Rolling three consecutive 6s skips your turn (optional)
• Extra Turn: Rolling a 6 or finishing a token grants an extra turn
• Auto-Move: If only one token can move, it moves automatically (optional)''',
            color: Colors.teal,
          ),
          
          const SizedBox(height: 16),
          
          // Winning
          _buildSection(
            icon: Icons.emoji_events,
            title: 'Winning the Game',
            content: 'The first player to get all 4 tokens to the center wins! Other players continue playing to determine 2nd, 3rd, and 4th place.',
            color: Colors.amber,
          ),
          
          const SizedBox(height: 24),
          
          // Tips
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.lightBlue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.lightBlue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.lightBlue.shade700),
                    const SizedBox(width: 8),
                    Text(
                      'Pro Tips',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.lightBlue.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTip('Try to keep tokens together for protection'),
                _buildTip('Use safe squares strategically'),
                _buildTip('Capture opponents when possible'),
                _buildTip('Don\'t leave tokens vulnerable near opponents'),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
        ],
      ),
    );
  }
  
  Widget _buildSection({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(fontSize: 16, color: Colors.lightBlue.shade700)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
