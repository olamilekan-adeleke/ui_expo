import 'package:flutter/material.dart';

class SliderView extends StatelessWidget {
  const SliderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CustomPaint(
          size: const Size(300, 80),
          painter: DiscriteSliderPainter(
            division: 20,
            value: 10,
            color: Colors.teal,
          ),
        ),
      ),
    );
  }
}

class DiscriteSliderPainter extends CustomPainter {
  final int division;
  final double value;
  final Color color;

  const DiscriteSliderPainter({
    this.division = 20,
    this.value = 10,
    this.color = Colors.teal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final miniLineHeight = size.height * (1 - 0.14);
    final mediumHeight = size.height * (1 - 0.2);
    final selectedLineHeight = size.height * (1 - 0.3);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = color;

    final paint2 = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.red.shade200;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, selectedLineHeight),
      paint2,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      paint2..color = Colors.black12,
    );

    final centerY = (size.height) / 2;
    final maxLineLength = selectedLineHeight;

    for (var i = 0; i < division; i++) {
      final x = (i + 0.5) * size.width / division;
      bool isMedium = i % (division / 5) == 0;

      double lineLength;
      if (i == value) {
        lineLength = miniLineHeight; //maxLineLength;
      } else if (isMedium) {
        lineLength = mediumHeight;
      } else {
        lineLength = miniLineHeight;
      }

      final startY = centerY - (lineLength / 2);
      final endY = centerY + (lineLength / 2);

      canvas.drawLine(Offset(x, startY), Offset(x, endY), paint);
    }
  }

  @override
  bool shouldRepaint(DiscriteSliderPainter oldDelegate) => false;

  @override
  bool shouldRebuildSemantics(DiscriteSliderPainter oldDelegate) => false;
}
