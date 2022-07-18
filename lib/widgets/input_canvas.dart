import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/recognizer/recognizer.dart';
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

  @override
  void dispose() {
    timerTakeAction?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.decoration,
      child: Scratcher(
        onScratchEnd: checkPattern,
        minForRecognition: Constants.minForRecognition,
        actionDelay: widget.waitBeforeDetection,
        handWrittingAllowed:
            Provider.of<SudokuState>(context).handWrittingAllowed,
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
    Recognizer.instance.checkCanvas(lines).then((predictionsMap) {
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
