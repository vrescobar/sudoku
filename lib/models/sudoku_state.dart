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

  SudokuState();

  int lastFocusX = 0;
  int lastFocusY = 0;
  bool endGame = true;

  bool get gameWon => isComplete && innerState == SudokuInnerState.win;
  bool get gameLost => isComplete && innerState != SudokuInnerState.win;
  bool get paused => innerState == SudokuInnerState.paused;

  set paused(bool isPaused) {
    if (innerState == SudokuInnerState.paused ||
        innerState == SudokuInnerState.started) {
      innerState =
          isPaused ? SudokuInnerState.paused : SudokuInnerState.started;
    }
    notifyListeners();
  }

  bool hasFocus(int x, int y) => lastFocusX == x && lastFocusY == y;
  _setFocus(x, y) {
    lastFocusX = x;
    lastFocusY = y;
  }

  double scaleFactor = 1.0;
  double _baseScaleFactor = 1.0;
  onScaleStart(ScaleStartDetails details) {
    _baseScaleFactor = scaleFactor;
    notifyListeners();
  }

  scaleUpdateDetails(ScaleUpdateDetails details) {
    scaleFactor = _baseScaleFactor * details.scale;
    if (scaleFactor <= 0.2) {
      scaleFactor = 0.5;
    } else if (scaleFactor >= 2) {
      scaleFactor = 2;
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
      _setFocus(x, y);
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

  guessValue(int value, x, y) {
    if (innerState == SudokuInnerState.started &&
        values[x][y].css != DisplayedState.given) {
      _setFocus(x, y);
      values[x][y].addGuess(value);
      _updateComplete();
      notifyListeners();
    }
  }

  _reinitialize({int? difficulty = 0}) {
    innerState = SudokuInnerState.started;
    lastFocusX = 0;
    lastFocusY = 0;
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

  void newGame({required int difficulty}) {
    endGame = false;
    _reinitialize(difficulty: difficulty);
  }
}
