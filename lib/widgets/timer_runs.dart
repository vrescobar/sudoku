import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/sudoku_state.dart';

class TimerRuns extends StatefulWidget {
  const TimerRuns({
    Key? key,
  }) : super(key: key);

  @override
  State<TimerRuns> createState() => _TimerRunsState();
}

class _TimerRunsState extends State<TimerRuns> {
  Timer? timer;
  int secondsPassed = 0;
  int seconds = 0;
  int minutes = 0;
  int hours = 0;

  @override
  void initState() {
    timer ??= Timer.periodic(const Duration(seconds: 1), (Timer t) {
      handleTick();
    });
    super.initState();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void handleTick() {
    if (!(sudoku?.isPaused ?? true)) {
      setState(() {
        secondsPassed = secondsPassed + 1;
        seconds = secondsPassed % 60;
        minutes = secondsPassed ~/ 60;
        hours = secondsPassed ~/ (60 * 60);
      });
    }
  }

  SudokuState? sudoku;
  @override
  Widget build(BuildContext context) {
    sudoku ??= Provider.of(context);

    return Text([hours, minutes, seconds]
        .map((e) => e.toString().padLeft(2, '0'))
        .join(':'));
  }
}
