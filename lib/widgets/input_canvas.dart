import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/recognizer.dart';
import 'package:sudoku/widgets/scratcher.dart';

class InputCanvas extends StatefulWidget {
  final Decoration? decoration;
  final Duration waitBeforeDetection;
  final bool cleanAfter;
  final Function(ByteData?, List<dynamic>, int)? guessCallBack;
  final BuildContext context;

  const InputCanvas(
    this.context, {
    Key? key,
    this.decoration,
    this.guessCallBack,
    this.cleanAfter = true,
    this.waitBeforeDetection = const Duration(seconds: 2),
  }) : super(key: key);

  @override
  State<InputCanvas> createState() => _InputCanvasState();
}

class _InputCanvasState extends State<InputCanvas> {
  int? guess;
  Timer? timerTakeAction;

  Future<Map<String, dynamic>> checkCanvas(context, lines) async {
    var recognizer = Recognizer();
    var picture = await recognizer.linesToPicture(lines);
    var bg =
        (await picture.toImage(Constants.mnistCanvas, Constants.mnistCanvas));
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
      child: Scratcher(
        onScratchEnd: checkPattern,
        actionDelay: widget.waitBeforeDetection,
        cleanAfter: widget.cleanAfter,
        brush: Paint()
          ..strokeCap = StrokeCap.round
          ..isAntiAlias = true
          ..color = Colors.blueGrey.shade300
          ..strokeWidth = 2.0,
        child: SizedBox(
          width: Constants.imageSize,
          height: Constants.imageSize,
        ),
      ),
    );
  }

  checkPattern(List<List<Offset>> lines) {
    checkCanvas(context, lines).then((predictionsMap) {
      var predictions = predictionsMap["predictions"];
      ByteData? computerImage = predictionsMap["computerImage"];
      var topGuess = predictions.first["index"];
      // prevent number 0
      if (topGuess <= 9 && topGuess >= 1) {
        widget.guessCallBack!(computerImage, predictions, topGuess);
      }
    });
  }
}
