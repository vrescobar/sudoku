import 'package:flutter/material.dart';

enum DisplayedState { empty, given, guessed }

class CellState {
  final int num;
  DisplayedState css;

  int? guess;
  CellState(this.num, this.css);

  showValue() {
    css = DisplayedState.given;
  }

  void addGuess(int value) {
    css = DisplayedState.guessed;
    guess = value;
  }

  bool get correctGuess {
    return guess == num;
  }
}

enum SudokuInnerState { started, paused, over }

class SudokuState with ChangeNotifier {
  late List<List<CellState>> values;
  SudokuInnerState innerState = SudokuInnerState.started;

  SudokuState() {
    reinitialize();
  }

  set gameOver(bool isOver) {
    innerState = SudokuInnerState.over;
    notifyListeners();
  }

  bool get gameOver => innerState == SudokuInnerState.paused;

  bool get paused => innerState == SudokuInnerState.paused;

  set paused(bool isPaused) {
    if (innerState == SudokuInnerState.paused ||
        innerState == SudokuInnerState.started) {
      innerState =
          isPaused ? SudokuInnerState.paused : SudokuInnerState.started;
    }
    notifyListeners();
  }

  showValue(x, y) {
    values[x][y].showValue();
    notifyListeners();
  }

  removeGuess(x, y) {
    //TODO: do not apply to given values
    if (innerState == SudokuInnerState.started &&
        values[x][y].css != DisplayedState.given) {
      values[x][y].css = DisplayedState.empty;
      values[x][y].guess = null;
      notifyListeners();
    }
  }

  guessValue(int value, x, y) {
    //TODO: do not apply to given values
    if (innerState == SudokuInnerState.started &&
        values[x][y].css != DisplayedState.given) {
      values[x][y].addGuess(value);
      notifyListeners();
    }
  }

  reinitialize() {
    innerState = SudokuInnerState.started;

    values = [];
    for (int x = 0; x < 9; x++) {
      values.add(<CellState>[]);
      for (var y = 0; y < 9; y++) {
        values[x].add(CellState(x + 1, DisplayedState.given));
      }
    }
  }
}
