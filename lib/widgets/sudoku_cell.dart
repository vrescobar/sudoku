import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:sudoku/constants.dart';
import 'package:sudoku/models/cell_model.dart';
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

    return _CellContainer(
      boxBorder: boxBorder,
      cellColor: sudoku.hasFocus(x, y) ? Colors.amber.shade50 : null,
      child: Builder(builder: (context) {
        if (cs.css == DisplayedState.empty) {
          return _EmptyCell(
            key: Key('cell $x $y'),
            guessCallBack: (_, __, int guess) {
              if (kDebugMode) {
                print('Sudoku ${x + 1}:${y + 1} guess $guess');
              }
              sudoku.guessValue(guess, x, y);
            },
          );
        } else if (cs.css == DisplayedState.given) {
          return Text(
            cs.num.toString(),
            style: givenCellTextStyle,
          );
        } else {
          if (kDebugMode) {
            assert(cs.css == DisplayedState.guessed);
          }
          var style = cs.shouldDisplayWrong
              ? wrongCellTextStyle
              : defaultGuessTextStyle;
          return _GuessedCell(
            key: Key('cell $x $y'),
            handWrittingAllowed: sudoku.handWrittingAllowed,
            onScratchedEnd: (_) => sudoku.removeGuess(x, y),
            child: Text(
              (cs.guess ?? cs.num).toString(),
              style: style..copyWith(backgroundColor: Colors.transparent),
            ),
          );
        }
      }),
    );
  }
}

class _GuessedCell extends StatelessWidget {
  final dynamic Function(List<List<Offset>>) onScratchedEnd;
  final bool handWrittingAllowed;
  final Widget child;

  const _GuessedCell({
    Key? key,
    required this.onScratchedEnd,
    required this.handWrittingAllowed,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scratcher(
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
    );
  }
}

class _EmptyCell extends StatelessWidget {
  final dynamic Function(ByteData?, List<dynamic>, int) guessCallBack;
  const _EmptyCell({
    Key? key,
    required this.guessCallBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InputCanvas(
      context,
      waitBeforeDetection: const Duration(seconds: 1),
      guessCallBack: guessCallBack,
    );
  }
}

class _CellContainer extends StatelessWidget {
  final Widget child;
  final BoxBorder? boxBorder;
  final Color? cellColor;

  const _CellContainer({
    Key? key,
    required this.child,
    this.boxBorder,
    this.cellColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Constants.imageSize,
      height: Constants.imageSize,
      decoration: BoxDecoration(
        color: cellColor,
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
          child: child,
        ),
      ),
    );
  }
}
