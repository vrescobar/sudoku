import 'dart:ui';

import 'package:flutter/material.dart';

class DrawingPainter extends CustomPainter {
  List<List<Offset>> lines;
  Paint brush;

  DrawingPainter({required this.lines, required this.brush});

  @override
  void paint(Canvas canvas, Size size) {
    for (var line in lines) {
      canvas.drawPoints(PointMode.polygon, line, brush);
    }
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
  // lines.length != oldDelegate.lines.length ||
  // lines.last.length != lines.last.length;
}
