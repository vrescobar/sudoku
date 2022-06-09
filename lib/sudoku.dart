import 'package:flutter/material.dart';
import 'package:sudoku/sudoku_cell.dart';

class Sudoku extends StatelessWidget {
  const Sudoku({Key? key}) : super(key: key);

  final BorderSide defaultBorder = const BorderSide(
      width: 0.2, style: BorderStyle.solid, color: Colors.black45);
  final BorderSide strongBorder =
      const BorderSide(width: 1.0, color: Colors.black);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 2.0, style: BorderStyle.none),
        shape: BoxShape.rectangle,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var x = 0; x < 9; x++) ...[
            Center(
              child: Row(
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
              ),
            )
          ],
        ],
      ),
    );
  }
}
