// ignore_for_file: prefer_initializing_formals

import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

class SliderView extends StatefulWidget {
  const SliderView({super.key});

  @override
  State<SliderView> createState() => _SliderViewState();
}

class _SliderViewState extends State<SliderView> {
  double value = 0;
  final count = 50;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(),
          SizedBox(
            height: 60,
            width: 360,
            child: DiscriteSliderWidget(
              tickCount: count,
              color: Colors.white,
              value: value.round(),
              division: 5,
            ),
          ),
        ],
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

final class DiscriteSliderObject extends RenderBox {
  DiscriteSliderObject({
    required int tickCount,
    required int division,
    required int value,
    required Color color,
    required ui.TextStyle textStyle,
    ValueChanged<double>? onChanged,
  })  : tickCount = tickCount,
        division = division,
        value = value,
        color = color,
        textStyle = textStyle,
        onChanged = onChanged {
    assert(tickCount > 0, 'tickCount must be greater than 0');
    assert(division >= 5, 'division must be greater than or equal to 5');
    assert(
      value >= 0 && value < tickCount,
      'value must be between 0 and tickCount - 1',
    );

    _recognizer = HorizontalDragGestureRecognizer()
      ..onStart = _onDragStart
      ..onUpdate = _onDragUpdate
      ..onCancel = _handleDragCancel
      ..onEnd = ((_) => _handleDragCancel());
  }

  late final HorizontalDragGestureRecognizer _recognizer;

  late int tickCount;
  set setTickCount(int value) {
    tickCount = value;
    markNeedsPaint();
  }

  late int division;
  set setDivision(int value) {
    division = value;
    markNeedsPaint();
  }

  late int value;
  set setValue(int value) {
    this.value = value;
    markNeedsPaint();
  }

  late Color color;
  set setColor(Color value) {
    color = value;
    markNeedsPaint();
  }

  late ui.TextStyle textStyle;
  set setTextStyle(ui.TextStyle value) {
    textStyle = value;
    markNeedsPaint();
  }

  late ValueChanged<double>? onChanged;
  set setOnChanged(ValueChanged<double>? value) {
    onChanged = value;
    markNeedsPaint();
  }

  void _onDragStart(DragStartDetails details) {
    final val = details.localPosition.dx / size.width;
    _onRangeChanged(val.clamp(0, 1.0));
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final val = details.localPosition.dx / size.width;
    _onRangeChanged(val.clamp(0, 1.0));
  }

  void _handleDragCancel() {}

  void _onRangeChanged(double value) {
    assert(value >= 0 && value <= 1);

    setValue = (value * tickCount).round();
    HapticFeedback.selectionClick();
    onChanged?.call(value);
    markNeedsPaint();
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    assert(debugHandleEvent(event, entry));

    if (event is PointerDownEvent) {
      _recognizer.addPointer(event);
    }
  }

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  bool get sizedByParent => true;

  @override
  ui.Size computeDryLayout(covariant BoxConstraints constraints) {
    return constraints.biggest;
  }

  @override
  void paint(PaintingContext context, ui.Offset offset) {
    final canvas = context.canvas;

    final sampleLabel = _getParagraph('1', size);
    final vSpacing = sampleLabel.height;

    final miniLineHeight = size.height * (1 - 0.2);
    final mediumHeight = size.height * (1 - 0.3);
    final selectedLineHeight = size.height * (1 - 0.5);

    final paint = Paint()
      ..strokeWidth = 2.5
      ..color = color;

    canvas.drawRect(
        Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height),
        Paint()..style = PaintingStyle.fill
        // ..color = Colors.white10,
        );

    final double tickBaseLine = size.height - vSpacing;
    for (var i = 0; i < tickCount + 1; i++) {
      final x = i * size.width / tickCount;
      bool isMedium = i % division == 0;

      double startY = miniLineHeight;
      if (isMedium) {
        startY = mediumHeight;
      }

      if (i == value) startY = selectedLineHeight;

      canvas.drawLine(
        offset + Offset(x, startY) + Offset(0, -vSpacing),
        offset + Offset(x, tickBaseLine),
        paint..color = i <= value ? Colors.blue : color,
      );

      if (isMedium) {
        final label = _getParagraph('$i', size);
        final labelOffset =
            offset + Offset(x - label.maxIntrinsicWidth / 2, tickBaseLine + 2);
        canvas.drawParagraph(label, labelOffset);
      }
    }
  }

  ui.Paragraph _getParagraph(String text, Size size) {
    final label = ui.ParagraphBuilder(ui.ParagraphStyle())
      ..pushStyle(textStyle)
      ..addText(text)
      ..pop();

    return label.build()..layout(ui.ParagraphConstraints(width: size.width));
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
