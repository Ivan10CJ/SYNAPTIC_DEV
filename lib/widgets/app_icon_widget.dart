import 'package:flutter/material.dart';

class AppIconWidget extends StatelessWidget {
  final double size;
  
  const AppIconWidget({Key? key, this.size = 100.0}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF20B2AA), // Teal color
        borderRadius: BorderRadius.circular(size * 0.2),
      ),
      child: Stack(
        children: [
          // Person silhouette
          Positioned(
            left: size * 0.1,
            top: size * 0.2,
            child: Container(
              width: size * 0.3,
              height: size * 0.6,
              child: CustomPaint(
                painter: PersonPainter(),
              ),
            ),
          ),
          // Clipboard with checkmark
          Positioned(
            right: size * 0.1,
            top: size * 0.15,
            child: Container(
              width: size * 0.4,
              height: size * 0.7,
              child: CustomPaint(
                painter: ClipboardPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PersonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    // Head
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.2),
      size.width * 0.15,
      paint,
    );
    
    // Body
    final path = Path();
    path.moveTo(size.width * 0.3, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.3, size.height * 0.6,
      size.width * 0.3, size.height * 0.8,
    );
    path.quadraticBezierTo(
      size.width * 0.3, size.height * 0.9,
      size.width * 0.5, size.height * 0.9,
    );
    path.quadraticBezierTo(
      size.width * 0.7, size.height * 0.9,
      size.width * 0.7, size.height * 0.8,
    );
    path.quadraticBezierTo(
      size.width * 0.7, size.height * 0.6,
      size.width * 0.7, size.height * 0.4,
    );
    path.quadraticBezierTo(
      size.width * 0.7, size.height * 0.3,
      size.width * 0.5, size.height * 0.3,
    );
    path.quadraticBezierTo(
      size.width * 0.3, size.height * 0.3,
      size.width * 0.3, size.height * 0.4,
    );
    
    canvas.drawPath(path, paint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ClipboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02;
    
    // Clipboard board
    final boardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.1,
        size.height * 0.1,
        size.width * 0.8,
        size.height * 0.8,
      ),
      Radius.circular(size.width * 0.05),
    );
    canvas.drawRRect(boardRect, strokePaint);
    
    // Clipboard top
    final topRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.3,
        size.height * 0.05,
        size.width * 0.4,
        size.height * 0.15,
      ),
      Radius.circular(size.width * 0.03),
    );
    canvas.drawRRect(topRect, strokePaint);
    
    // Paper
    final paperRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.15,
        size.height * 0.2,
        size.width * 0.7,
        size.height * 0.6,
      ),
      Radius.circular(size.width * 0.03),
    );
    canvas.drawRRect(paperRect, paint);
    
    // Checkmark
    final checkPath = Path();
    checkPath.moveTo(size.width * 0.3, size.height * 0.5);
    checkPath.lineTo(size.width * 0.45, size.height * 0.65);
    checkPath.lineTo(size.width * 0.7, size.height * 0.4);
    
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    
    canvas.drawPath(checkPath, checkPaint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

