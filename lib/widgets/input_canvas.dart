import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/recognizer.dart';
import 'package:sudoku/widgets/drawing_painter.dart';

class InputCanvas extends StatefulWidget {
  final Decoration? decoration;
  final Duration waitBeforeDetection;
  final bool cleanAfer;
  final Function(ByteData?, List<dynamic>, int)? guessCallBack;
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

  Future<Map<String, dynamic>> checkCanvas(context, lines) async {
    var recognizer = Recognizer();
    var picture = recognizer.linesToPicture(lines);
    var bg = (await picture.toImage(
        Constants.mnistImageSize, Constants.mnistImageSize));
    ByteData? png = await bg.toByteData(format: ImageByteFormat.png);
    List<dynamic> predictions = await recognizer.recognize(picture);
    predictions.sort(((a, b) =>
        (a["confidence"] as double).compareTo(b["confidence"] as double)));
    return {"predictions": predictions, "computerImage": png};
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.decoration,
      child: Listener(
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
      ),
    );
  }

  void beginCheckTheFigure() {
    var futurePredictions = checkCanvas(context, lines);
    timerTakeAction?.cancel();
    timerTakeAction = null;
    timerTakeAction ??= Timer(widget.waitBeforeDetection, () {
      FocusScopeNode currentFocus = FocusScope.of(context);
      if (widget.guessCallBack != null) {
        futurePredictions.then((predictionsMap) {
          var predictions = predictionsMap["predictions"];
          ByteData? computerImage = predictionsMap["computerImage"];
          var topGuess = predictions.first["index"];
          // prevent number 0
          if (topGuess <= 9 && topGuess >= 1) {
            widget.guessCallBack!(computerImage, predictions, topGuess);
          }
        });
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
