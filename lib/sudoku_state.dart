import 'package:flutter/material.dart';

enum DisplayedState { empty, given, guessed, wrongGuess }

class CellState {
  final int num;
  DisplayedState css;
  CellState(this.num, this.css);

  showValue() {
    css = DisplayedState.given;
  }
}

class SudokuState with ChangeNotifier {
  late List<List<CellState>> values;
  SudokuState() {
    reinitialize();
  }

  showValue(x, y) {
    values[x][y].showValue();
    notifyListeners();
  }

  reinitialize() {
    values = [];
    for (int x = 0; x < 9; x++) {
      values.add(<CellState>[]);
      for (var y = 0; y < 9; y++) {
        values[x].add(CellState(x + 1, DisplayedState.empty));
      }
    }
  }
}
