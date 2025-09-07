import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'silder_render_object.dart';

class SliderView extends StatefulWidget {
  const SliderView({super.key});

  @override
  State<SliderView> createState() => _SliderViewState();
}

class _SliderViewState extends State<SliderView> {
  double value = 40;
  final count = 80;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.black,
      body: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              // color: Colors.red,
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.85,
                width: MediaQuery.of(context).size.width * 0.5,
                child: DiscriteSliderWidget(
                  tickCount: count,
                  color: Colors.white,
                  value: value.round(),
                  division: 5,
                  textStyle: ui.TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    height: 1.1,
                    color: Color(0xff413A82),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class DiscriteSliderWidget extends LeafRenderObjectWidget {
  DiscriteSliderWidget({
    super.key,
    this.tickCount = 40,
    this.division = 5,
    this.value = 0,
    this.color = Colors.teal,
    ui.TextStyle? textStyle,
    this.onChanged,
  }) : textStyle = textStyle ??
            ui.TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 10,
              height: 1.25,
            );

  final int tickCount;
  final int division;
  final int value;
  final Color color;
  final ui.TextStyle textStyle;
  final ValueChanged<double>? onChanged;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return DiscriteSliderObject(
      tickCount: tickCount,
      division: division,
      value: value,
      color: color,
      textStyle: textStyle,
      onChanged: onChanged,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant DiscriteSliderObject renderObject,
  ) {
    renderObject
      ..setTickCount = tickCount
      ..setDivision = division
      ..setValue = value
      ..setColor = color
      ..setTextStyle = textStyle
      ..setOnChanged = onChanged;
  }
}

// VERSION ONE: Done

// class DiscriteSliderPainter extends CustomPainter {
//   final int tickCount;
//   final int division;
//   final int value;
//   final Color color;
//   late final ui.TextStyle textStyle;
//
//   DiscriteSliderPainter({
//     this.tickCount = 40,
//     this.division = 5,
//     this.value = 0,
//     this.color = Colors.teal,
//     ui.TextStyle? textStyle,
//   }) {
//     this.textStyle = textStyle ??
//         ui.TextStyle(
//           color: Colors.white,
//           fontWeight: FontWeight.w700,
//           fontSize: 10,
//           height: 1.25,
//         );
//   }
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final sampleLabel = _getParagraph('1', size);
//     final vSpacing = sampleLabel.height;
//
//     final miniLineHeight = size.height * (1 - 0.2);
//     final mediumHeight = size.height * (1 - 0.3);
//     final selectedLineHeight = size.height * (1 - 0.5);
//
//     final paint = Paint()
//       ..strokeWidth = 2.5
//       ..color = color;
//
//     canvas.drawRect(
//       Rect.fromLTWH(0, 0, size.width, size.height),
//       Paint()
//         ..style = PaintingStyle.fill
//         ..color = Colors.white10,
//     );
//
//     final double tickBaseLine = size.height - vSpacing;
//     for (var i = 0; i < tickCount + 1; i++) {
//       final x = i * size.width / tickCount;
//       bool isMedium = i % division == 0;
//
//       double startY = miniLineHeight;
//       if (isMedium) {
//         startY = mediumHeight;
//       }
//
//       if (i == value) startY = selectedLineHeight;
//
//       canvas.drawLine(
//         Offset(x, startY) + Offset(0, -vSpacing),
//         Offset(x, tickBaseLine),
//         paint..color = i <= value ? Colors.blue : color,
//       );
//
//       if (isMedium) {
//         final label = _getParagraph('$i', size);
//         final labelOffset = Offset(
//           x - label.maxIntrinsicWidth / 2,
//           tickBaseLine + 2,
//         );
//         canvas.drawParagraph(label, labelOffset);
//       }
//     }
//   }
//
//   ui.Paragraph _getParagraph(String text, Size size) {
//     final label = ui.ParagraphBuilder(ui.ParagraphStyle())
//       ..pushStyle(textStyle)
//       ..addText(text)
//       ..pop();
//
//     return label.build()..layout(ui.ParagraphConstraints(width: size.width));
//   }
//
//   @override
//   bool shouldRepaint(DiscriteSliderPainter oldDelegate) {
//     return tickCount != oldDelegate.tickCount ||
//         division != oldDelegate.division ||
//         value != oldDelegate.value ||
//         color != oldDelegate.color;
//   }
// }
