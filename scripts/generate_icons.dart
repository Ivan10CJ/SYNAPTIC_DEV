import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

void main() async {
  // This script generates app icons from the SVG
  print('Generating app icons...');
  
  // Android icon sizes
  final androidSizes = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
  };
  
  // iOS icon sizes
  final iosSizes = {
    'Icon-App-20x20@1x.png': 20,
    'Icon-App-20x20@2x.png': 40,
    'Icon-App-20x20@3x.png': 60,
    'Icon-App-29x29@1x.png': 29,
    'Icon-App-29x29@2x.png': 58,
    'Icon-App-29x29@3x.png': 87,
    'Icon-App-40x40@1x.png': 40,
    'Icon-App-40x40@2x.png': 80,
    'Icon-App-40x40@3x.png': 120,
    'Icon-App-60x60@2x.png': 120,
    'Icon-App-60x60@3x.png': 180,
    'Icon-App-76x76@1x.png': 76,
    'Icon-App-76x76@2x.png': 152,
    'Icon-App-83.5x83.5@2x.png': 167,
    'Icon-App-1024x1024@1x.png': 1024,
  };
  
  // Web icon sizes
  final webSizes = {
    'Icon-192.png': 192,
    'Icon-512.png': 512,
    'Icon-maskable-192.png': 192,
    'Icon-maskable-512.png': 512,
  };
  
  print('Note: This script requires manual implementation of the icon generation.');
  print('Please replace the existing icon files with your new design.');
  print('The new icon should feature:');
  print('- Teal/turquoise background');
  print('- White person silhouette on the left');
  print('- White clipboard with checkmark on the right');
}

// Widget to create the app icon
class AppIconWidget extends StatelessWidget {
  final double size;
  
  const AppIconWidget({Key? key, required this.size}) : super(key: key);
  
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

