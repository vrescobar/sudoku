import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sudoku/recognizer/recognizer.dart';
import 'package:sudoku/widgets/drawing_painter.dart';

class Scratcher extends StatefulWidget {
  final Widget? child;
  final Function(List<List<Offset>>) onScratchEnd;
  final Duration actionDelay;
  final Paint brush;
  final bool cleanAfter;
  final double minForRecognition;

  const Scratcher({
    Key? key,
    this.child,
    required this.onScratchEnd,
    this.actionDelay = const Duration(seconds: 2),
    required this.brush,
    this.cleanAfter = true,
    required this.minForRecognition,
  }) : super(key: key);

  @override
  State<Scratcher> createState() => _ScratcherState();
}

class _ScratcherState extends State<Scratcher> {
  List<Offset> points = [];
  List<List<Offset>> lines = [];
  Timer? timerTakeAction;

  @override
  void dispose() {
    timerTakeAction?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (details) {
        timerTakeAction?.cancel();
        final Offset offset = details.localPosition;
        setState(() {
          points.add(offset);
          lines.add(points);
          points.add(offset);
        });
      },
      onPointerMove: (details) {
        timerTakeAction?.cancel();
        setState(() {
          points.add(details.localPosition);
        });
      },
      onPointerUp: (details) async {
        lines.add(points);
        points = [];
        timerTakeAction?.cancel();
        timerTakeAction = null;
        timerTakeAction = Timer(widget.actionDelay, () {
          var myLines = lines;
          if (!isSmaller(lines, widget.minForRecognition)) {
            widget.onScratchEnd(myLines);
          }
          if (widget.cleanAfter) {
            setState(() {
              lines = [];
              points = [];
            });
          }
        });
      },
      child: ClipRect(
        child: CustomPaint(
          painter: DrawingPainter(
            brush: widget.brush,
            lines: lines,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
