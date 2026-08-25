/// Player Panel Widget
/// Displays player information and token progress

import 'package:flutter/material.dart';
import '../game/ludo_controller.dart';
import '../utils/constants.dart';

class PlayerPanel extends StatelessWidget {
  final Player player;
  final int tokensFinished;
  final bool isCurrentPlayer;
  final bool isActive;
  
  const PlayerPanel({
    Key? key,
    required this.player,
    required this.tokensFinished,
    this.isCurrentPlayer = false,
    this.isActive = true,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: isCurrentPlayer 
            ? player.color.withOpacity(0.3)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCurrentPlayer ? player.color : Colors.grey.shade300,
          width: isCurrentPlayer ? 3 : 1,
        ),
        boxShadow: isCurrentPlayer
            ? [
                BoxShadow(
                  color: player.color.withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Player name and icon
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: player.color,
                child: Icon(
                  player.isAI ? Icons.robot : Icons.person,
                  size: 16,
                  color: _getContrastColor(player.color),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  player.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isCurrentPlayer ? player.color : Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 4),
          
          // Token progress
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(4, (index) {
              bool isFinished = index < tokensFinished;
              return Container(
                margin: const EdgeInsets.all(1),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFinished 
                      ? player.color 
                      : player.color.withOpacity(0.2),
                  border: Border.all(
                    color: player.color,
                    width: 1.5,
                  ),
                ),
                child: isFinished
                    ? Icon(
                        Icons.check,
                        size: 12,
                        color: _getContrastColor(player.color),
                      )
                    : null,
              );
            }),
          ),
          
          // Status indicator
          if (isCurrentPlayer && isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: player.color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Your Turn',
                style: TextStyle(
                  fontSize: 10,
                  color: _getContrastColor(player.color),
                  fontWeight: FontWeight.bold,
                ),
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

/// Compact player panel for side display
class CompactPlayerPanel extends StatelessWidget {
  final Player player;
  final int tokensFinished;
  final bool isCurrentPlayer;
  
  const CompactPlayerPanel({
    Key? key,
    required this.player,
    required this.tokensFinished,
    this.isCurrentPlayer = false,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isCurrentPlayer 
            ? player.color.withOpacity(0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isCurrentPlayer ? player.color : Colors.grey.shade300,
          width: isCurrentPlayer ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Player color indicator
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: player.color,
            ),
            child: Center(
              child: Icon(
                player.isAI ? Icons.robot : Icons.person,
                size: 14,
                color: _getContrastColor(player.color),
              ),
            ),
          ),
          
          const SizedBox(width: 6),
          
          // Name
          Expanded(
            child: Text(
              player.name,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          // Progress dots
          Row(
            children: List.generate(4, (index) {
              return Container(
                margin: const EdgeInsets.all(1),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < tokensFinished 
                      ? player.color 
                      : Colors.grey.shade300,
                ),
              );
            }),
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
