import 'package:flutter/material.dart';
import 'package:sudoku/sudoku.dart';

// ignore: must_be_immutable
class SudokuPage extends StatefulWidget {
  late DateTime startTime;
  final int difficulty;

  SudokuPage({Key? key, required this.difficulty}) : super(key: key) {
    startTime = DateTime.now();
  }

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  @override
  Widget build(BuildContext context) {
    final elapsedTime = DateTime.now().difference(widget.startTime).toString();
    final String difficulty = widget.difficulty == 0
        ? "easy"
        : widget.difficulty == 1
            ? "medium"
            : "hard";
    return Scaffold(
      appBar: AppBar(
        title: Text('Sudoku $difficulty: $elapsedTime'),
      ),
      body: const Center(
        child: Sudoku(),
      ),
    );
  }
}
