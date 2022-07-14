import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/widgets/sudoku_cell.dart';
import 'package:sudoku/models/sudoku_state.dart';

class Sudoku extends StatelessWidget {
  const Sudoku({Key? key}) : super(key: key);

  final BorderSide strongBorder =
      const BorderSide(width: 1.0, color: Colors.black);

  @override
  Widget build(BuildContext context) {
    final BorderSide defaultBorder = BorderSide(
        width: Constants.cellThinBorderSize,
        style: BorderStyle.solid,
        color: Colors.black45);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
            width: Constants.cellThickBorderSize, style: BorderStyle.none),
        shape: BoxShape.rectangle,
      ),
      child: Column(
        children: [
          for (var x = 0; x < 9; x++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var y = 0; y < 9; y++) ...[
                  (() {
                    BorderSide? top;
                    BorderSide? left;
                    BorderSide? bottom;
                    BorderSide? right;

                    if (x % 3 == 0) {
                      top = strongBorder;
                    }
                    if (y % 3 == 0) {
                      left = strongBorder;
                    }
                    if (y == 8) {
                      right = strongBorder;
                    }
                    if (x == 8) {
                      bottom = strongBorder;
                    }

                    return SudokuCell(
                      x: x,
                      y: y,
                      sudokuBoard:
                          Provider.of<SudokuState>(context, listen: true),
                      boxBorder: Border(
                        top: top ?? defaultBorder,
                        bottom: bottom ?? defaultBorder,
                        left: left ?? defaultBorder,
                        right: right ?? defaultBorder,
                      ),
                    );
                  })()
                ]
              ],
            )
          ],
        ],
      ),
    );
  }
}
