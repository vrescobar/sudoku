import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/sudoku_state.dart';

class ScaleAdjuster extends StatelessWidget {
  final Widget child;

  const ScaleAdjuster({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sudoku = Provider.of<SudokuState>(context, listen: false);
    return GestureDetector(
      onScaleStart: sudoku.onScaleStart,
      onScaleUpdate: sudoku.scaleUpdateDetails,
      child: child,
    );
  }
}
