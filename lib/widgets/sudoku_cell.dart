import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:sudoku/constants.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/widgets/input_canvas.dart';
import 'package:sudoku/widgets/scratcher.dart';

class SudokuCell extends StatelessWidget {
  final int x, y;
  final BoxBorder boxBorder;

  const SudokuCell(
      {Key? key, required this.x, required this.y, required this.boxBorder})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    final SudokuState sudoku = Provider.of(context);
    Widget cellContent = Container();
    final CellState cs = sudoku.cellState(x, y);
    const TextStyle givenCellTextStyle =
        TextStyle(fontSize: 20.0, fontWeight: FontWeight.w300);
    final defaultGuessTextStyle = TextStyle(
      fontFamily: "IndieFlower",
      color: Colors.blueGrey.shade500,
      fontSize: 30.0,
    );
    TextStyle wrongCellTextStyle =
        defaultGuessTextStyle.copyWith(color: Colors.red);

    if (cs.css == DisplayedState.empty) {
      cellContent = _EmptyCell(
        hasFocus: sudoku.hasFocus(x, y),
        guessCallBack: (_, __, int guess) {
          if (kDebugMode) {
            print('Sudoku ${x + 1}:${y + 1} guess $guess');
          }
          sudoku.guessValue(guess, x, y);
        },
      );
    } else if (cs.css == DisplayedState.given) {
      cellContent = Text(
        cs.num.toString(),
        style: givenCellTextStyle,
      );
    } else if (cs.css == DisplayedState.guessed) {
      var style =
          cs.shouldDisplayWrong ? wrongCellTextStyle : defaultGuessTextStyle;
      cellContent = _GuessedCell(
        hasFocus: sudoku.hasFocus(x, y),
        handWrittingAllowed: sudoku.handWrittingAllowed,
        onScratchedEnd: (_) => sudoku.removeGuess(x, y),
        child: Text(
          (cs.guess ?? cs.num).toString(),
          style: style..copyWith(backgroundColor: Colors.transparent),
        ),
      );
    }

    return Container(
      width: Constants.imageSize,
      height: Constants.imageSize,
      decoration: BoxDecoration(
        border: boxBorder,
        shape: BoxShape.rectangle,
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              // turns: animation,
              opacity: animation,
              // scale: animation,
              child: child,
            );
          },
          child: cellContent,
        ),
      ),
    );
  }
}

class _GuessedCell extends StatelessWidget {
  final bool hasFocus;
  final dynamic Function(List<List<Offset>>) onScratchedEnd;
  final bool handWrittingAllowed;
  final Widget child;

  const _GuessedCell({
    Key? key,
    required this.hasFocus,
    required this.onScratchedEnd,
    required this.handWrittingAllowed,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: hasFocus ? Colors.amber.shade50 : null,
      child: Scratcher(
        minForRecognition: Constants.minForRecognition,
        onScratchEnd: onScratchedEnd,
        actionDelay: Constants.delayBetweenTraces,
        cleanAfter: false,
        handWrittingAllowed: handWrittingAllowed,
        brush: Paint()
          ..strokeCap = StrokeCap.round
          ..isAntiAlias = true
          ..color = Colors.red.shade300
          ..strokeWidth = 2.0,
        child: SizedBox(
          width: Constants.imageSize,
          height: Constants.imageSize,
          child: Center(
            child: child,
          ),
        ),
      ),
    );
  }
}

class _EmptyCell extends StatelessWidget {
  final bool hasFocus;
  final dynamic Function(ByteData?, List<dynamic>, int) guessCallBack;
  const _EmptyCell({
    Key? key,
    required this.hasFocus,
    required this.guessCallBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: hasFocus ? Colors.amber.shade50 : null,
      child: InputCanvas(
        context,
        waitBeforeDetection: const Duration(seconds: 1),
        guessCallBack: guessCallBack,
      ),
    );
  }
}
