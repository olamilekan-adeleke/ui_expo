import 'package:flutter/material.dart';

class SimpleProgressBar extends StatelessWidget {
  const SimpleProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          height: 120,
          width: double.infinity,
          child: CustomPaint(
            painter: ArcLinePainter(arcHeight: 80, strokeWidth: 8),
            // painter:
            //     ArcLineWithArcToPointPainter(arcHeight: 80, strokeWidth: 8),
          ),
        ),
      ),
    );
  }
}

class ArcLinePainter extends CustomPainter {
  final double arcHeight; // positive = up, negative = down
  final double strokeWidth;
  final Color color;

  ArcLinePainter({
    this.arcHeight = 30,
    this.strokeWidth = 6,
    this.color = Colors.blue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final centerY = size.height / 2;

    // Arc start/end
    final arcStart = Offset(size.width * 0.25, centerY);
    final arcEnd = Offset(size.width * 0.75, centerY);

    // Two control points for cubic curve
    final control1 = Offset(
      arcStart.dx + (arcEnd.dx - arcStart.dx) / 4,
      centerY - arcHeight,
    );
    final control2 = Offset(
      arcStart.dx + (arcEnd.dx - arcStart.dx) * 3 / 4,
      centerY - arcHeight,
    );

    final path = Path()
      ..moveTo(0, centerY)
      ..lineTo(arcStart.dx, arcStart.dy)
      ..cubicTo(
        control1.dx,
        control1.dy,
        control2.dx,
        control2.dy,
        arcEnd.dx,
        arcEnd.dy,
      )
      ..lineTo(size.width, centerY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ArcLinePainter old) =>
      old.arcHeight != arcHeight ||
      old.strokeWidth != strokeWidth ||
      old.color != color;
}
