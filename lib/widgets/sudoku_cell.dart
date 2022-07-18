import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/widgets/input_canvas.dart';
import 'package:sudoku/widgets/scratcher.dart';

class SudokuCell extends StatefulWidget {
  final int x, y;
  final BoxBorder boxBorder;
  final SudokuState sudoku;

  const SudokuCell(
      {Key? key,
      required this.x,
      required this.y,
      required this.sudoku,
      required this.boxBorder})
      : super(key: key);

  @override
  State<SudokuCell> createState() => _SudokuCellState();
}

class _SudokuCellState extends State<SudokuCell> {
  Widget cellContent = Container();

  @override
  Widget build(BuildContext context) {
    final CellState cs = widget.sudoku.cellState(widget.x, widget.y);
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
      setState(() {
        cellContent = Container(
          key: const ValueKey(1),
          color: widget.sudoku.hasFocus(widget.x, widget.y)
              ? Colors.amber.shade50
              : null,
          child: InputCanvas(
            context,
            waitBeforeDetection: const Duration(seconds: 1),
            guessCallBack: (_, __, int guess) {
              if (kDebugMode) {
                print('Sudoku ${widget.x + 1}:${widget.y + 1} guess $guess');
              }
              widget.sudoku.guessValue(guess, widget.x, widget.y);
            },
          ),
        );
      });
    } else if (cs.css == DisplayedState.given) {
      cellContent = Text(
        cs.num.toString(),
        style: givenCellTextStyle,
      );
    } else if (cs.css == DisplayedState.guessed) {
      var style =
          cs.shouldDisplayWrong ? wrongCellTextStyle : defaultGuessTextStyle;
      setState(() {
        cellContent = Container(
          key: const ValueKey(2),
          color: widget.sudoku.hasFocus(widget.x, widget.y)
              ? Colors.amber.shade50
              : null,
          child: Scratcher(
            minForRecognition: Constants.minForRecognition,
            onScratchEnd: (_) => widget.sudoku.removeGuess(widget.x, widget.y),
            actionDelay: Constants.delayBetweenTraces,
            cleanAfter: false,
            handWrittingAllowed: widget.sudoku.handWrittingAllowed,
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
      });
    }

    return Container(
      width: Constants.imageSize,
      height: Constants.imageSize,
      decoration: BoxDecoration(
        border: widget.boxBorder,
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
