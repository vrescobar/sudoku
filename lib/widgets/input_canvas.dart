import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sudoku/constants.dart';
import 'package:sudoku/recognizer.dart';
import 'package:sudoku/widgets/drawing_painter.dart';

class InputCanvas extends StatefulWidget {
  final Decoration? decoration;
  final Duration waitBeforeDetection;
  final bool cleanAfer;
  final Function(List<dynamic>, int)? guessCallBack;
  final BuildContext context;

  const InputCanvas(
    this.context, {
    Key? key,
    this.decoration,
    this.guessCallBack,
    this.cleanAfer = true,
    this.waitBeforeDetection = const Duration(milliseconds: 2),
  }) : super(key: key);

  @override
  State<InputCanvas> createState() => _InputCanvasState();
}

class _InputCanvasState extends State<InputCanvas> {
  int? guess;
  List<List<Offset>> lines = [];
  List<Offset> points = [];
  Timer? timerTakeAction;

  Future<List<dynamic>> checkCanvas(context, lines) async {
    var recognizer = Recognizer();
    var picture = recognizer.linesToPicture(lines);
    List<dynamic> predictions = await recognizer.recognize(picture);
    predictions.sort(((a, b) =>
        (a["confidence"] as double).compareTo(b["confidence"] as double)));
    return predictions;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.decoration,
      child: Builder(
        builder: (BuildContext context) {
          return GestureDetector(
            onPanStart: (details) {
              timerTakeAction?.cancel();
              RenderBox renderBox = context.findRenderObject()! as RenderBox;
              final Offset offset =
                  renderBox.globalToLocal(details.globalPosition);
              setState(() {
                points.add(offset);
                lines.add(points);
                points.add(offset);
              });
            },
            onPanUpdate: (details) {
              timerTakeAction?.cancel();
              RenderBox renderBox = context.findRenderObject()! as RenderBox;
              final Offset offset =
                  renderBox.globalToLocal(details.globalPosition);
              setState(() {
                points.add(offset);
              });
              // beginCheckTheFigure();
            },
            onPanEnd: (details) async {
              lines.add(points);
              points = [];
              beginCheckTheFigure();
            },
            child: ClipRect(
              child: CustomPaint(
                size: Size(Constants.canvasSize, Constants.canvasSize),
                painter: DrawingPainter(
                  lines: lines,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void beginCheckTheFigure() async {
    var predictions = await checkCanvas(context, lines);
    var topGuess = predictions.first["index"];
    timerTakeAction?.cancel();
    timerTakeAction = null;
    timerTakeAction ??= Timer(widget.waitBeforeDetection, () {
      FocusScopeNode currentFocus = FocusScope.of(context);
      if (widget.guessCallBack != null) {
        widget.guessCallBack!(predictions, topGuess);
      }
      if (!currentFocus.hasPrimaryFocus) {
        currentFocus.unfocus();
      }

      if (widget.cleanAfer) {
        setState(() {
          lines = [];
          points = [];
        });
      }
    });
  }
}
