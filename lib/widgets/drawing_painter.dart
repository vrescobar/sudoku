import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';

class DrawingPainter extends CustomPainter {
  List<List<Offset>> lines;
  DrawingPainter({required this.lines});

  @override
  void paint(Canvas canvas, Size size) {
    for (var line in lines) {
      canvas.drawPoints(PointMode.lines, line, drawingPaint);
    }
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
  // lines.length != oldDelegate.lines.length ||
  // lines.last.length != lines.last.length;

}
