/// Board Widget
/// Renders the Ludo board using CustomPainter

import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../game/token.dart';
import '../widgets/token_widget.dart';

class BoardWidget extends StatelessWidget {
  final List<Token>? playerTokens;
  final int? currentPlayerIndex;
  final Function(int tokenIndex)? onTokenTap;
  final Set<int> validMoveTokenIndices;
  
  const BoardWidget({
    Key? key,
    this.playerTokens,
    this.currentPlayerIndex,
    this.onTokenTap,
    this.validMoveTokenIndices = const {},
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.brown.shade800, width: 3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomPaint(
          painter: LudoBoardPainter(),
          child: _buildTokensOverlay(context),
        ),
      ),
    );
  }
  
  Widget _buildTokensOverlay(BuildContext context) {
    if (playerTokens == null || playerTokens!.isEmpty) {
      return const SizedBox();
    }
    
    // Group tokens by position to handle stacking
    Map<String, List<(int, Token)>> tokensByPosition = {};
    
    for (int i = 0; i < playerTokens!.length; i++) {
      var token = playerTokens![i];
      var pos = token.getGridPosition();
      String key = '${pos.$1},${pos.$2}';
      
      if (!tokensByPosition.containsKey(key)) {
        tokensByPosition[key] = [];
      }
      tokensByPosition[key].add((i, token));
    }
    
    return LayoutBuilder(
      builder: (context, constraints) {
        double cellSize = constraints.maxWidth / BoardConfig.gridSize;
        
        return Stack(
          children: tokensByPosition.entries.map((entry) {
            List<(int, Token)> tokensAtPos = entry.value;
            String positionKey = entry.key;
            
            int row = int.parse(positionKey.split(',')[0]);
            int col = int.parse(positionKey.split(',')[1]);
            
            double x = col * cellSize;
            double y = row * cellSize;
            
            // Handle multiple tokens on same square
            if (tokensAtPos.length > 1) {
              return _buildStackedTokens(x, y, cellSize, tokensAtPos);
            } else {
              return _buildSingleToken(x, y, cellSize, tokensAtPos.first);
            }
          }).toList(),
        );
      },
    );
  }
  
  Widget _buildSingleToken(double x, double y, double cellSize, (int, Token) tokenData) {
    int index = tokenData.$1;
    Token token = tokenData.$2;
    
    bool isValidMove = validMoveTokenIndices.contains(index);
    bool isCurrentPlayer = currentPlayerIndex == token.playerId;
    
    return Positioned(
      left: x + cellSize * 0.15,
      top: y + cellSize * 0.15,
      width: cellSize * 0.7,
      height: cellSize * 0.7,
      child: TokenWidget(
        token: token,
        size: cellSize * 0.7,
        canTap: isValidMove && isCurrentPlayer,
        onTap: isValidMove && isCurrentPlayer ? () => onTokenTap?.call(index) : null,
        isValidMove: isValidMove,
      ),
    );
  }
  
  Widget _buildStackedTokens(double x, double y, double cellSize, List<(int, Token)> tokens) {
    return Positioned(
      left: x,
      top: y,
      width: cellSize,
      height: cellSize,
      child: Stack(
        children: tokens.asMap().entries.map((entry) {
          int offsetIndex = entry.key;
          int tokenIndex = entry.value.$1;
          Token token = entry.value.$2;
          
          double offsetX = (offsetIndex % 2) * cellSize * 0.3;
          double offsetY = (offsetIndex ~/ 2) * cellSize * 0.3;
          
          bool isValidMove = validMoveTokenIndices.contains(tokenIndex);
          bool isCurrentPlayer = currentPlayerIndex == token.playerId;
          
          return Positioned(
            left: offsetX + cellSize * 0.1,
            top: offsetY + cellSize * 0.1,
            child: TokenWidget(
              token: token,
              size: cellSize * 0.6,
              canTap: isValidMove && isCurrentPlayer,
              onTap: isValidMove && isCurrentPlayer ? () => onTokenTap?.call(tokenIndex) : null,
              isValidMove: isValidMove,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class LudoBoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double cellSize = size.width / BoardConfig.gridSize;
    
    Paint paint = Paint();
    TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
    
    // Draw background
    paint.color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Draw home bases (4 corners)
    _drawHomeBase(canvas, paint, cellSize, 0, 0, PlayerColor.red, 'Red');
    _drawHomeBase(canvas, paint, cellSize, 11, 0, PlayerColor.green, 'Green');
    _drawHomeBase(canvas, paint, cellSize, 11, 11, PlayerColor.yellow, 'Yellow');
    _drawHomeBase(canvas, paint, cellSize, 0, 11, PlayerColor.blue, 'Blue');
    
    // Draw main path squares
    _drawMainPath(canvas, paint, cellSize);
    
    // Draw home columns
    _drawHomeColumn(canvas, paint, cellSize, 1, 7, PlayerColor.red, true);
    _drawHomeColumn(canvas, paint, cellSize, 7, 1, PlayerColor.green, false);
    _drawHomeColumn(canvas, paint, cellSize, 13, 7, PlayerColor.yellow, true);
    _drawHomeColumn(canvas, paint, cellSize, 7, 13, PlayerColor.blue, false);
    
    // Draw center triangle area
    _drawCenter(canvas, paint, cellSize);
    
    // Draw star markers on safe squares
    _drawStarMarkers(canvas, paint, cellSize);
  }
  
  void _drawHomeBase(Canvas canvas, Paint paint, double cellSize, 
                     int startRow, int startCol, Color color, String label) {
    paint.color = color.withOpacity(0.3);
    Rect baseRect = Rect.fromLTWH(
      startCol * cellSize,
      startRow * cellSize,
      cellSize * 4,
      cellSize * 4,
    );
    canvas.drawRect(baseRect, paint);
    
    // Draw inner circles for tokens
    paint.color = color;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2;
    
    var positions = HomeBasePositions.getForPlayer(
      color == PlayerColor.red ? 0 :
      color == PlayerColor.green ? 1 :
      color == PlayerColor.yellow ? 2 : 3
    );
    
    for (var pos in positions) {
      double cx = (pos.$2 + 0.5) * cellSize;
      double cy = (pos.$1 + 0.5) * cellSize;
      canvas.drawCircle(Offset(cx, cy), cellSize * 0.35, paint);
    }
  }
  
  void _drawMainPath(Canvas canvas, Paint paint, double cellSize) {
    // Draw each path square
    for (int i = 0; i < mainPath.length; i++) {
      var pos = mainPath[i];
      double x = pos.$2 * cellSize;
      double y = pos.$1 * cellSize;
      
      // Determine color based on starting areas
      if (i >= 0 && i < 6) {
        paint.color = PlayerColor.red.withOpacity(0.2);
      } else if (i >= 13 && i < 19) {
        paint.color = PlayerColor.green.withOpacity(0.2);
      } else if (i >= 26 && i < 32) {
        paint.color = PlayerColor.yellow.withOpacity(0.2);
      } else if (i >= 39 && i < 45) {
        paint.color = PlayerColor.blue.withOpacity(0.2);
      } else {
        paint.color = Colors.white;
      }
      
      paint.style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTWH(x, y, cellSize, cellSize), paint);
      
      paint.color = Colors.grey.shade400;
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1;
      canvas.drawRect(Rect.fromLTWH(x, y, cellSize, cellSize), paint);
    }
  }
  
  void _drawHomeColumn(Canvas canvas, Paint paint, double cellSize, 
                       int startRow, int startCol, Color color, bool isHorizontal) {
    paint.color = color.withOpacity(0.3);
    
    for (int i = 0; i < 5; i++) {
      double x, y;
      if (isHorizontal) {
        x = (startCol + i) * cellSize;
        y = startRow * cellSize;
      } else {
        x = startCol * cellSize;
        y = (startRow + i) * cellSize;
      }
      
      canvas.drawRect(Rect.fromLTWH(x, y, cellSize, cellSize), paint);
      
      paint.color = color;
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2;
      canvas.drawRect(Rect.fromLTWH(x, y, cellSize, cellSize), paint);
    }
  }
  
  void _drawCenter(Canvas canvas, Paint paint, double cellSize) {
    // Draw colored triangles
    Path redTriangle = Path();
    redTriangle.moveTo(6 * cellSize, 6 * cellSize);
    redTriangle.lineTo(6 * cellSize, 9 * cellSize);
    redTriangle.lineTo(9 * cellSize, 9 * cellSize);
    paint.color = PlayerColor.red;
    paint.style = PaintingStyle.fill;
    canvas.drawPath(redTriangle, paint);
    
    Path greenTriangle = Path();
    greenTriangle.moveTo(6 * cellSize, 6 * cellSize);
    greenTriangle.lineTo(9 * cellSize, 6 * cellSize);
    greenTriangle.lineTo(9 * cellSize, 9 * cellSize);
    paint.color = PlayerColor.green;
    canvas.drawPath(greenTriangle, paint);
    
    Path yellowTriangle = Path();
    yellowTriangle.moveTo(6 * cellSize, 6 * cellSize);
    yellowTriangle.lineTo(9 * cellSize, 6 * cellSize);
    yellowTriangle.lineTo(6 * cellSize, 9 * cellSize);
    paint.color = PlayerColor.yellow;
    canvas.drawPath(yellowTriangle, paint);
    
    Path blueTriangle = Path();
    blueTriangle.moveTo(9 * cellSize, 6 * cellSize);
    blueTriangle.lineTo(9 * cellSize, 9 * cellSize);
    blueTriangle.lineTo(6 * cellSize, 9 * cellSize);
    paint.color = PlayerColor.blue;
    canvas.drawPath(blueTriangle, paint);
  }
  
  void _drawStarMarkers(Canvas canvas, Paint paint, double cellSize) {
    for (int i in BoardConfig.starSquares) {
      if (i >= mainPath.length) continue;
      
      var pos = mainPath[i];
      double x = (pos.$2 + 0.5) * cellSize;
      double y = (pos.$1 + 0.5) * cellSize;
      
      paint.color = Colors.grey.shade700;
      paint.style = PaintingStyle.fill;
      
      // Draw small star or circle
      canvas.drawCircle(Offset(x, y), cellSize * 0.1, paint);
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
