/// Token Widget
/// Renders an individual Ludo token with animations

import 'package:flutter/material.dart';
import '../game/token.dart';

class TokenWidget extends StatelessWidget {
  final Token token;
  final double size;
  final bool canTap;
  final VoidCallback? onTap;
  final bool isValidMove;
  
  const TokenWidget({
    Key? key,
    required this.token,
    required this.size,
    this.canTap = false,
    this.onTap,
    this.isValidMove = false,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: canTap ? onTap : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: token.playerColor,
          border: Border.all(
            color: isValidMove ? Colors.white : Colors.black54,
            width: isValidMove ? 3 : 2,
          ),
          boxShadow: [
            if (isValidMove)
              BoxShadow(
                color: Colors.yellow.withOpacity(0.8),
                blurRadius: 10,
                spreadRadius: 3,
              ),
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              offset: const Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Token number/icon
              Text(
                '${token.id + 1}',
                style: TextStyle(
                  color: _getContrastColor(token.playerColor),
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // State indicator
              if (token.state == TokenState.finished)
                Icon(
                  Icons.check_circle,
                  size: size * 0.3,
                  color: Colors.white,
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  Color _getContrastColor(Color color) {
    // Return white or black based on background brightness
    double luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
