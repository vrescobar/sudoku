import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sudoku/constants.dart';
import 'package:sudoku/widgets/drawing_painter.dart';

class Scratcher extends StatefulWidget {
  final Widget? child;
  final Function(List<List<Offset>>) onScratchEnd;
  final Duration actionDelay;
  final Paint? brush;
  final bool cleanAfter;

  const Scratcher({
    Key? key,
    this.child,
    required this.onScratchEnd,
    this.actionDelay = const Duration(seconds: 2),
    this.brush,
    this.cleanAfter = true,
  }) : super(key: key);

  @override
  State<Scratcher> createState() => _ScratcherState();
}

class _ScratcherState extends State<Scratcher> {
  List<Offset> points = [];
  List<List<Offset>> lines = [];
  Timer? timerTakeAction;
  @override
  Widget build(BuildContext context) {
    final Paint brush = widget.brush ?? Paint()
      ..strokeCap = StrokeCap.square
      ..isAntiAlias = true
      ..color = Constants.brushBlack
      ..strokeWidth = Constants.strokeWidth;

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
        _handleCallback();
      },
      child: ClipRect(
        child: CustomPaint(
          painter: DrawingPainter(
            brush: brush,
            lines: lines,
          ),
          child: widget.child,
        ),
      ),
    );
  }

  void _handleCallback() {
    timerTakeAction?.cancel();
    timerTakeAction = null;
    timerTakeAction ??= Timer(widget.actionDelay, () {
      var focus = FocusScope.of(context);
      if (focus.hasPrimaryFocus) {
        focus.unfocus();
      }
      var myLines = lines;
      widget.onScratchEnd(myLines);
      if (widget.cleanAfter) {
        setState(() {
          lines = [];
          points = [];
        });
      }
    });
  }
}
