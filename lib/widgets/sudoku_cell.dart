import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/widgets/input_canvas.dart';
import 'package:sudoku/widgets/scratcher.dart';

class SudokuCell extends StatelessWidget {
  final int x, y;
  final BoxBorder boxBorder;
  final SudokuState sudokuBoard;

  const SudokuCell(
      {Key? key,
      required this.x,
      required this.y,
      required this.sudokuBoard,
      required this.boxBorder})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    final CellState cs = sudokuBoard.cellState(x, y);
    const TextStyle givenCellTextStyle =
        TextStyle(fontSize: 20.0, fontWeight: FontWeight.w300);
    final defaultGuessTextStyle = TextStyle(
      fontFamily: "IndieFlower",
      color: Colors.blueGrey.shade500,
      fontSize: 30.0,
    );
    TextStyle wrongCellTextStyle =
        defaultGuessTextStyle.copyWith(color: Colors.red);
    Widget cellContent = Container();

    if (cs.css == DisplayedState.empty) {
      cellContent = Container(
        color: sudokuBoard.hasFocus(x, y) ? Colors.amber.shade50 : null,
        child: InputCanvas(
          context,
          waitBeforeDetection: const Duration(seconds: 1),
          guessCallBack: (_, __, int guess) {
            if (kDebugMode) {
              print('Sudoku ${x + 1}:${y + 1} guess $guess');
            }
            sudokuBoard.guessValue(guess, x, y);
          },
        ),
      );
    } else if (cs.css == DisplayedState.given) {
      cellContent = Text(
        cs.num.toString(),
        style: givenCellTextStyle,
      );
    } else if (cs.css == DisplayedState.guessed) {
      var style = (sudokuBoard.gameLost && cs.guess != cs.num)
          ? wrongCellTextStyle
          : defaultGuessTextStyle;
      cellContent = Container(
        color: sudokuBoard.hasFocus(x, y) ? Colors.amber.shade50 : null,
        child: Scratcher(
          minForRecognition: Constants.minForRecognition,
          onScratchEnd: (_) => sudokuBoard.removeGuess(x, y),
          actionDelay: const Duration(milliseconds: 300),
          cleanAfter: true,
          brush: Paint()
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true
            ..color = Colors.red.shade300
            ..strokeWidth = 2.0,
          child: SizedBox(
            width: Constants.imageSize,
            height: Constants.imageSize,
            child: Center(
              child: Text(
                (cs.guess ?? cs.num).toString(),
                style: style..copyWith(backgroundColor: Colors.transparent),
              ),
            ),
          ),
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
        child: cellContent,
      ),
    );
  }
}
