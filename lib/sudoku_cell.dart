import 'package:flutter/material.dart';

enum CellState { empty, given, guessed, wrongGuess }

// ignore: must_be_immutable
class SudokuCell extends StatelessWidget {
  final int num;
  final BoxBorder boxBorder;
  final CellState state;
  late Widget cellContent;

  SudokuCell(
      {Key? key,
      required this.num,
      required this.boxBorder,
      this.state = CellState.empty})
      : super(key: key) {
    cellContent = Container();
    if (state == CellState.empty) {
      cellContent = Container();
    } else {
      cellContent = Text(num.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}
