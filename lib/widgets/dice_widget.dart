/// Dice Widget
/// Animated dice display with roll functionality

import 'package:flutter/material.dart';
import '../game/dice.dart';

class DiceWidget extends StatelessWidget {
  final int value;
  final bool isRolling;
  final bool isEnabled;
  final VoidCallback? onRoll;
  final Color playerColor;
  
  const DiceWidget({
    Key? key,
    required this.value,
    this.isRolling = false,
    this.isEnabled = true,
    this.onRoll,
    this.playerColor = Colors.purple,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled && !isRolling ? onRoll : null,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: isRolling 
              ? playerColor.withOpacity(0.7)
              : isEnabled 
                  ? playerColor 
                  : Colors.grey.shade400,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            if (isEnabled && !isRolling)
              BoxShadow(
                color: playerColor.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              offset: const Offset(0, 4),
              blurRadius: 8,
            ),
          ],
        ),
        child: Center(
          child: isRolling
              ? _buildRollingAnimation()
              : _buildDiceFace(value),
        ),
      ),
    );
  }
  
  Widget _buildRollingAnimation() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value * 6.28 * 3, // 3 full rotations
          child: _buildDiceFace((value * 6).toInt() % 6 + 1),
        );
      },
    );
  }
  
  Widget _buildDiceFace(int value) {
    // Map value to dot positions
    List<Offset> dots = _getDotPositions(value);
    
    return SizedBox(
      width: 60,
      height: 60,
      child: CustomPaint(
        painter: DiceFacePainter(dots),
      ),
    );
  }
  
  List<Offset> _getDotPositions(int value) {
    switch (value) {
      case 1:
        return [const Offset(30, 30)];
      case 2:
        return [const Offset(15, 15), const Offset(45, 45)];
      case 3:
        return [const Offset(15, 15), const Offset(30, 30), const Offset(45, 45)];
      case 4:
        return [
          const Offset(15, 15), const Offset(45, 15),
          const Offset(15, 45), const Offset(45, 45)
        ];
      case 5:
        return [
          const Offset(15, 15), const Offset(45, 15),
          const Offset(30, 30),
          const Offset(15, 45), const Offset(45, 45)
        ];
      case 6:
        return [
          const Offset(15, 15), const Offset(45, 15),
          const Offset(15, 30), const Offset(45, 30),
          const Offset(15, 45), const Offset(45, 45)
        ];
      default:
        return [];
    }
  }
}

class DiceFacePainter extends CustomPainter {
  final List<Offset> dots;
  
  DiceFacePainter(this.dots);
  
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    for (var dot in dots) {
      canvas.drawCircle(dot, 6, paint);
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
