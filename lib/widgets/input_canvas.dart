import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/models/canvas_state.dart';
import 'package:sudoku/widgets/drawing_painter.dart';

class InputCanvas extends StatefulWidget {
  final Decoration? decoration;
  final Duration? cleanAfer;
  final Function(int)? guessCallBack;
  const InputCanvas({
    Key? key,
    this.decoration,
    this.guessCallBack,
    this.cleanAfer,
  }) : super(key: key);

  @override
  State<InputCanvas> createState() => _InputCanvasState();
}

class _InputCanvasState extends State<InputCanvas> {
  int? guess;

  @override
  Widget build(BuildContext context) {
    var canvas = Provider.of<CanvasState>(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Container(
          decoration: widget.decoration,
          child: Builder(
            builder: (BuildContext context) {
              return GestureDetector(
                onPanUpdate: (details) {
                  RenderBox renderBox =
                      context.findRenderObject()! as RenderBox;
                  final Offset offset =
                      renderBox.globalToLocal(details.globalPosition);
                  canvas.addPoint(offset);
                },
                onPanStart: (details) {
                  RenderBox renderBox =
                      context.findRenderObject()! as RenderBox;
                  final Offset offset =
                      renderBox.globalToLocal(details.globalPosition);
                  canvas.addPoint(offset);
                },
                onPanEnd: (details) async {
                  int guess = await canvas.endAddingElements();
                  Timer(widget.cleanAfer ?? const Duration(milliseconds: 0),
                      () {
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
        )
      ],
    );
  }
}
