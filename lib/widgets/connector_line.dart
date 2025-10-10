// lib/widgets/connector_line.dart
import 'package:flutter/material.dart';

class ConnectorLine extends StatelessWidget {
  final double height;
  final double width;
  final bool isTop; // For L-shaped connectors

  const ConnectorLine({
    super.key,
    required this.height,
    required this.width,
    this.isTop = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: CustomPaint(
        painter: _ConnectorPainter(isTop: isTop),
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final bool isTop;
  _ConnectorPainter({required this.isTop});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber.withOpacity(0.8)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    // Horizontal line from the middle of the left edge
    path.moveTo(0, size.height / 2);
    path.lineTo(size.width, size.height / 2);

    // Vertical line connecting to the next match
    if (isTop) {
      // For the top match in a pair, draw the vertical line downwards
      path.moveTo(size.width, size.height / 2);
      path.lineTo(size.width, size.height);
    } else {
      // For the bottom match in a pair, draw the vertical line upwards
      path.moveTo(size.width, size.height / 2);
      path.lineTo(size.width, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
