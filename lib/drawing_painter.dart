import 'dart:ui';

import 'package:flutter/material.dart';

const double kCanvasSize = 200.0;
const double kStrokeWidth = 12.0;
const Color kBlackBrushColor = Colors.black;
const bool kIsAntiAlias = true;

final Paint drawingPaint = Paint()
  ..strokeCap = StrokeCap.square
  ..isAntiAlias = kIsAntiAlias
  ..color = kBlackBrushColor
  ..strokeWidth = kStrokeWidth;

class DrawingPainter extends CustomPainter {
  DrawingPainter({required this.offsetPoints});
  List<Offset> offsetPoints;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPoints(PointMode.points, offsetPoints, drawingPaint);

    // if (offsetPoints[i] != Offset.zero &&
    //     offsetPoints[i + 1] != Offset.zero) {
    //   canvas.drawLine(offsetPoints[i], offsetPoints[i + 1], drawingPaint);
    // }
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
}
