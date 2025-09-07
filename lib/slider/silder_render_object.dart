// ignore_for_file: prefer_initializing_formals

import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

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

    _recognizer = VerticalDragGestureRecognizer()
      ..onStart = _onDragStart
      ..onUpdate = _onDragUpdate
      ..onCancel = _handleDragCancel
      ..onEnd = ((_) => _handleDragCancel());
  }

  late final VerticalDragGestureRecognizer _recognizer;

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
    final val = details.localPosition.dy / size.height;
    _onRangeChanged(val.clamp(0, 1.0));
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final val = details.localPosition.dy / size.height;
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
    if (event is PointerDownEvent) _recognizer.addPointer(event);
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

    final useableHeight = size.height;
    final useableWidth = size.width;
    final double circleRadius = 20;

    var colors =
        // [Color(0xFFf7797d), Color(0xFFfbd786), Color(0xFFc6ffdd)]
        [Color(0xffF8979B), Color(0xFF6A78F6), Color(0xffF8979B)]
            .reversed
            .toList();

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
      stops: [0.0, 0.6, 1],
    );
    final gradientBounds = Rect.fromLTWH(
      offset.dx,
      offset.dy,
      useableWidth / 2,
      useableHeight,
    );

    final paint = Paint()
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawRect(
      Rect.fromLTWH(offset.dx, offset.dy, useableWidth, useableHeight),
      Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.transparent,
    );

    final double xBaseLine = useableWidth - (circleRadius * 1.7) - 5;

    final double verticalCenter = useableHeight / 2;
    final double totalHeight = useableHeight * 0.98;
    final double spacing = totalHeight / tickCount;

    // draw gradient background
    canvas.drawRect(
      Rect.fromLTWH(offset.dx, offset.dy, xBaseLine + 8, useableHeight),
      Paint()
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.inner, 500)
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors.map((color) => color.withValues(alpha: 0.3)).toList(),
          stops: [0.0, 0.6, 1.0],
        ).createShader(gradientBounds),
    );

    // Draw draggable circle
    final selectedY = verticalCenter + (value - tickCount / 2) * spacing;
    final circlePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Color(0xff413A82);

    Offset circleOffset = Offset(useableWidth - circleRadius, selectedY);
    if (circleOffset.dy <= circleRadius) {
      circleOffset = Offset(circleOffset.dx, circleOffset.dy + circleRadius);
    } else if (circleOffset.dy >= useableHeight - circleRadius) {
      circleOffset = Offset(circleOffset.dx, circleOffset.dy - circleRadius);
    }

    // Create path for the curved line that follows tick offsets
    final curvePath = Path();

    List<Offset> curvePoints = [];

    // Draw each individual ticks
    for (var i = 0; i < tickCount + 1; i++) {
      double y = verticalCenter + (i - tickCount / 2) * spacing;

      final isDivisionTick = i % division == 0;
      final tickLength = 20 + (isDivisionTick ? 20 : 0);

      Offset p1 = offset + Offset(xBaseLine, y);
      Offset p2 = offset + Offset(xBaseLine - tickLength, y);

      final distance = p1.dy - (offset.dy + circleOffset.dy);

      final maxDistance = 30.0;
      if (distance.abs() <= maxDistance) {
        final offsetAmount = 20 * (1 - (distance.abs() / maxDistance));
        p1 = p1 + Offset(-offsetAmount, 0);
        p2 = p2 + Offset(-offsetAmount, 0);
      }

      curvePoints.add(p1);
      canvas.drawLine(p1, p2, paint);

      if (isDivisionTick) {
        final label = _getParagraph('$i%', size);
        final labelOffset = offset +
            Offset(
              useableWidth * 0.1,
              y - label.height / 2,
            );
        canvas.drawParagraph(label, labelOffset);
      }
    }

    // Draw the curved line
    if (curvePoints.isEmpty) return;
    final paddingFromTicks = 10;
    final Offset firstPoint = curvePoints.first;
    curvePath.moveTo(firstPoint.dx + paddingFromTicks, firstPoint.dy);

    final curveLinePaint = Paint()
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(gradientBounds);

    Offset? peakPoint;

    for (var i = 0; i < curvePoints.length - 1; i++) {
      if (firstPoint.dx != curvePoints[i].dx) {
        peakPoint ??= curvePoints[i];
        if (curvePoints[i].dx < peakPoint.dx) peakPoint = curvePoints[i];
        // keep skipping till we find the exit all non-level points
        continue;
      }

      if (peakPoint != null) {
        curvePath.quadraticBezierTo(
          peakPoint.dx - 20 + paddingFromTicks,
          peakPoint.dy,
          curvePoints[i - 1].dx + paddingFromTicks,
          curvePoints[i - 1].dy,
        );
        peakPoint = null;
      } else {
        curvePath.lineTo(
          curvePoints[i + 1].dx + paddingFromTicks,
          curvePoints[i + 1].dy,
        );
      }
    }

    final fillPath = Path();
    final lastPoint = curvePoints.last;

    fillPath.moveTo(firstPoint.dx + paddingFromTicks, offset.dy);
    fillPath.lineTo(lastPoint.dx + paddingFromTicks, offset.dy);
    fillPath.lineTo(lastPoint.dx + paddingFromTicks, lastPoint.dy);

    for (var i = curvePoints.length - 1; i >= 0; i--) {
      fillPath.lineTo(curvePoints[i].dx + paddingFromTicks, curvePoints[i].dy);
    }

    fillPath.close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white,
    );

    canvas.drawPath(curvePath, curveLinePaint);

    canvas.drawCircle(offset + circleOffset, circleRadius, circlePaint);
  }

  ui.Paragraph _getParagraph(String text, Size size) {
    final label = ui.ParagraphBuilder(ui.ParagraphStyle())
      ..pushStyle(textStyle)
      ..addText(text)
      ..pop();

    return label.build()..layout(ui.ParagraphConstraints(width: size.width));
  }
}
