import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/sudoku_state.dart';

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
    final CellState cs =
        Provider.of<SudokuState>(context, listen: true).values[x][y];
    Widget cellContent = Container();

    if (cs.css == DisplayedState.empty) {
      cellContent = Container();
    } else if (cs.css == DisplayedState.given) {
      cellContent = Text(
        cs.num.toString(),
        style: const TextStyle(
          fontSize: 14.0,
          fontWeight: FontWeight.bold,
        ),
      );
    } else if (cs.css == DisplayedState.guessed) {
      var style = !(sudokuBoard.gameOver)
          ? const TextStyle(color: Colors.black54)
          : (cs.correctGuess)
              ? const TextStyle(fontStyle: FontStyle.italic)
              : const TextStyle(color: Colors.red, fontStyle: FontStyle.italic);
      cellContent = Text((cs.guess ?? cs.num).toString(), style: style);
    }

    return GestureDetector(
      onTap: () => Provider.of<SudokuState>(context, listen: false).guessValue(
          Provider.of<SudokuState>(context, listen: false).values[x][y].num,
          x,
          y),
      child: Container(
        decoration: BoxDecoration(
          border: boxBorder,
          shape: BoxShape.rectangle,
        ),
        child: SizedBox(
          width: 50,
          height: 50,
          child: Center(
            child: cellContent,
          ),
        ),
      ),
    );
  }
}
