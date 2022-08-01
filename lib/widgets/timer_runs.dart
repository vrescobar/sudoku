import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/models/timer_state.dart';

class TimerRuns extends StatefulWidget {
  const TimerRuns({
    Key? key,
  }) : super(key: key);

  @override
  State<TimerRuns> createState() => _TimerRunsState();
}

class _TimerRunsState extends State<TimerRuns> {
  Timer? timer;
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
    final tc = Provider.of<TimerState>(context, listen: false);

    if (!tc.isPaused) {
      var secondsPassed = tc.secondsPassed + 1;
      tc.secondsPassed = secondsPassed;
      setState(() {
        seconds = secondsPassed % 60;
        minutes = secondsPassed ~/ 60;
        hours = secondsPassed ~/ (60 * 60);
      });
    }
  }

  SudokuState? sudoku;
  @override
  Widget build(BuildContext context) {
    return Text([hours, minutes, seconds]
        .map((e) => e.toString().padLeft(2, '0'))
        .join(':'));
  }
}
