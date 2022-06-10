import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sudoku/sudoku.dart';

class SudokuPage extends StatefulWidget {
  final int difficulty;

  const SudokuPage({Key? key, required this.difficulty}) : super(key: key);

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  final duration = const Duration(seconds: 1);
  bool isPaused = true;
  int secondsPassed = 0;
  Timer? timer;
  int seconds = 0;
  int minutes = 0;
  int hours = 0;

  @override
  void initState() {
    timer ??= Timer.periodic(duration, (Timer t) {
      handleTick();
    });
    super.initState();
  }

  void handleTick() {
    if (isPaused) {
      setState(() {
        secondsPassed = secondsPassed + 1;
        seconds = secondsPassed % 60;
        minutes = secondsPassed ~/ 60;
        hours = secondsPassed ~/ (60 * 60);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String difficulty = widget.difficulty == 0
        ? "easy"
        : widget.difficulty == 1
            ? "medium"
            : "hard";
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Sudoku $difficulty'),
            Text([hours, minutes, seconds]
                .map((e) => e.toString().padLeft(2, '0'))
                .join(':')),
          ],
        ),
      ),
      body: const Center(
        child: Sudoku(),
      ),
    );
  }
}
