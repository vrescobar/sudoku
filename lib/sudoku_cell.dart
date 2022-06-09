import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/sudoku_state.dart';

class SudokuCell extends StatelessWidget {
  final int x, y;
  final BoxBorder boxBorder;

  const SudokuCell(
      {Key? key, required this.x, required this.y, required this.boxBorder})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CellState cs =
        Provider.of<SudokuState>(context, listen: true).values[x][y];
    Widget cellContent = Container();

    if (cs.css == DisplayedState.empty) {
      cellContent = Container();
    } else if (cs.css == DisplayedState.given) {
      cellContent = Text(cs.num.toString());
    }

    return GestureDetector(
      onTap: () =>
          Provider.of<SudokuState>(context, listen: false).showValue(x, y),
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
