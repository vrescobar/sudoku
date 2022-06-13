import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sudoku/constants.dart';
import 'package:sudoku/models/recognizer_canvas.dart';
import 'package:sudoku/widgets/drawing_painter.dart';

class InputCanvas extends StatefulWidget {
  final Decoration? decoration;
  final Duration? cleanAfer;
  final Function(int)? guessCallBack;
  final BuildContext context;
  final RecognizerCanvas? canvas;

  const InputCanvas(
    this.context, {
    this.decoration,
    Key? key,
    this.cleanAfer,
    this.guessCallBack,
    this.canvas,
  }) : super(key: key);

  @override
  State<InputCanvas> createState() => _InputCanvasState();
}

class _InputCanvasState extends State<InputCanvas> {
  late final RecognizerCanvas canvas;
  int? guess;

  @override
  Widget build(BuildContext context) {
    canvas = widget.canvas ?? RecognizerCanvas(context);
    return Container(
      decoration: widget.decoration,
      child: Builder(
        builder: (BuildContext context) {
          return GestureDetector(
            onPanUpdate: (details) {
              RenderBox renderBox = context.findRenderObject()! as RenderBox;
              final Offset offset =
                  renderBox.globalToLocal(details.globalPosition);
              canvas.addPoint(offset);
            },
            onPanStart: (details) {
              RenderBox renderBox = context.findRenderObject()! as RenderBox;
              final Offset offset =
                  renderBox.globalToLocal(details.globalPosition);
              canvas.addPoint(offset);
            },
            onPanEnd: (details) async {
              int guess = await canvas.endAddingElements();
              Timer(widget.cleanAfer ?? const Duration(milliseconds: 0), () {
                canvas.reset();
                if (widget.guessCallBack != null) {
                  widget.guessCallBack!(guess);
                }
              });
            },
            child: ClipRect(
              child: CustomPaint(
                size: Size(Constants.canvasSize, Constants.canvasSize),
                painter: DrawingPainter(
                  offsetPoints: canvas.points,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
