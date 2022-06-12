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

enum SudokuInnerState { started, paused, win }

class SudokuState with ChangeNotifier {
  late List<List<CellState>> values;
  SudokuInnerState innerState = SudokuInnerState.started;

  int? currentSelectedX;
  int? currentSelectedY;

  SudokuState() {
    reinitialize(difficulty: 0);
  }

  bool get gameOver => isComplete && innerState == SudokuInnerState.win;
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
    if (innerState == SudokuInnerState.started &&
        values[x][y].css != DisplayedState.given) {
      values[x][y].css = DisplayedState.empty;
      values[x][y].guess = null;
      notifyListeners();
    }
  }

  bool get isComplete {
    return values.fold(
        true,
        (bool colPrevValue, rows) =>
            colPrevValue &&
            rows.fold(
                true,
                (bool rowPrevValue, element) =>
                    rowPrevValue && element.css != DisplayedState.empty));
  }

  void _updateComplete() {
    bool won = values.fold(
        true,
        (bool colPrevValue, rows) =>
            colPrevValue &&
            rows.fold(
                true,
                (bool rowPrevValue, element) =>
                    rowPrevValue &&
                    (element.guess == element.num ||
                        element.css == DisplayedState.given)));
    if (won) {
      innerState = SudokuInnerState.win;
    }
  }

  bool isCellSelected(int x, int y) {
    return currentSelectedX == x && currentSelectedY == y;
  }

  selectCell(int x, int y) {
    if (innerState == SudokuInnerState.started &&
        values[x][y].css != DisplayedState.given) {
      currentSelectedX = x;
      currentSelectedY = y;
    } else {
      currentSelectedX = null;
      currentSelectedY = null;
    }
    notifyListeners();
  }

  guessValue(int value, x, y) {
    if (innerState == SudokuInnerState.started &&
        values[x][y].css != DisplayedState.given) {
      values[x][y].addGuess(value);
      _updateComplete();
      notifyListeners();
    }
  }

  reinitialize({int? difficulty = 0}) {
    innerState = SudokuInnerState.started;
    values = [];
    for (int x = 0; x < 9; x++) {
      values.add(<CellState>[]);
      for (var y = 0; y < 9; y++) {
        values[x].add(CellState(x + 1, DisplayedState.given));
      }
    }
    for (int x = 0; x < 9; x++) {
      var y = 4;
      values[x][y].css = DisplayedState.empty;
    }
  }
}
