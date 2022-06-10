import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';

class DrawingPainter extends CustomPainter {
  DrawingPainter({required this.offsetPoints});
  List<Offset> offsetPoints;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPoints(PointMode.points, offsetPoints, drawingPaint);
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
}
