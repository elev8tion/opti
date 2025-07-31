import 'package:flutter/material.dart';

class OptiLogo extends StatelessWidget {
  final double size;
  final Color? color;
  final bool animate;
  
  const OptiLogo({
    super.key,
    this.size = 40,
    this.color,
    this.animate = false,
  });
  
  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? Theme.of(context).primaryColor;
    
    return AnimatedContainer(
      duration: Duration(milliseconds: animate ? 800 : 0),
      width: size * 2.5,
      height: size,
      child: CustomPaint(
        painter: _OptiLogoPainter(
          color: logoColor,
          strokeWidth: size * 0.08,
        ),
      ),
    );
  }
}

class _OptiLogoPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  
  _OptiLogoPainter({
    required this.color,
    required this.strokeWidth,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    
    final letterSpacing = size.width * 0.06;
    final letterWidth = (size.width - letterSpacing * 3) / 4;
    final radius = letterWidth * 0.5;
    
    double currentX = 0;
    
    final center = Offset(currentX + radius, size.height / 2);
    canvas.drawCircle(center, radius, paint);
    
    currentX += letterWidth + letterSpacing;
    
    final pPath = Path();
    pPath.moveTo(currentX, size.height * 0.8);
    pPath.lineTo(currentX, size.height * 0.2);
    pPath.lineTo(currentX + letterWidth * 0.7, size.height * 0.2);
    pPath.cubicTo(
      currentX + letterWidth, size.height * 0.2,
      currentX + letterWidth, size.height * 0.5,
      currentX + letterWidth * 0.7, size.height * 0.5,
    );
    pPath.lineTo(currentX, size.height * 0.5);
    canvas.drawPath(pPath, paint);
    
    currentX += letterWidth + letterSpacing;
    
    final tPath = Path();
    tPath.moveTo(currentX, size.height * 0.2);
    tPath.lineTo(currentX + letterWidth, size.height * 0.2);
    tPath.moveTo(currentX + letterWidth * 0.5, size.height * 0.2);
    tPath.lineTo(currentX + letterWidth * 0.5, size.height * 0.8);
    canvas.drawPath(tPath, paint);
    
    currentX += letterWidth + letterSpacing;
    
    final iPath = Path();
    iPath.moveTo(currentX + letterWidth * 0.5, size.height * 0.35);
    iPath.lineTo(currentX + letterWidth * 0.5, size.height * 0.8);
    canvas.drawPath(iPath, paint);
    
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(currentX + letterWidth * 0.5, size.height * 0.25),
      strokeWidth * 0.6,
      dotPaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}