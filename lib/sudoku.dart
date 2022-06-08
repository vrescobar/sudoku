import 'package:flutter/material.dart';
import 'package:sudoku/sudoku_cell.dart';

class Sudoku extends StatefulWidget {
  const Sudoku({Key? key}) : super(key: key);

  @override
  State<Sudoku> createState() => _SudokuState();
}

class _SudokuState extends State<Sudoku> {
  BorderSide defaultBorder = const BorderSide(
      width: 0.2, style: BorderStyle.solid, color: Colors.black45);
  BorderSide strongBorder = const BorderSide(width: 1.0, color: Colors.black);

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
          for (var x = 1; x < 10; x++) ...[
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var y = 1; y < 10; y++) ...[
                    (() {
                      BorderSide? top;
                      BorderSide? left;
                      BorderSide? bottom;
                      BorderSide? right;

                      if (x == 1 || x == 4 || x == 7) {
                        top = strongBorder;
                      }
                      if (y == 1 || y == 4 || y == 7) {
                        left = strongBorder;
                      }
                      if (y == 9) {
                        right = strongBorder;
                      }
                      if (x == 9) {
                        bottom = strongBorder;
                      }

                      return SudokuCell(
                        num: x,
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
