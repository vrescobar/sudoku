import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku_solver_generator/sudoku_solver_generator.dart';

enum DisplayedState { empty, given, guessed }

enum Difficulty { debug, easy, medium, difficult, extreme }

enum SudokuInnerState { started, paused, win }

class CellState {
  final int num;
  DisplayedState css;
  bool shouldDisplayWrong = false;

  int? guess;
  CellState(this.num, this.css);

  showValue() {
    css = DisplayedState.given;
  }

  void addGuess(int value) {
    shouldDisplayWrong = false;
    css = DisplayedState.guessed;
    guess = value;
  }

  bool get correctGuess {
    return guess == num;
  }
}

class SudokuState with ChangeNotifier {
  late List<List<CellState>> _values;
  SudokuInnerState innerState = SudokuInnerState.started;

  void Function()? onWin;

  bool get handWrittingAllowed {
    return _handWrittingAllowed;
  }

  set handWrittingAllowed(val) {
    _handWrittingAllowed = val;
    notifyListeners();
  }

  SudokuState();

  Difficulty? gameDifficulty;
  bool didMakeAnyErrors = false;
  bool extremeVisible = false;
  int lastFocusX = 10;
  int lastFocusY = 10;
  bool endGame = true;
  bool _scaleMode = false;
  bool _handWrittingAllowed = false;
  bool _isPaused = false;

  set scaleMode(bool val) {
    _scaleMode = val;
    notifyListeners();
  }

  bool get isPaused => _isPaused;
  set isPaused(val) {
    _isPaused = val;
    notifyListeners();
  }

  bool get scaleMode => _scaleMode;
  bool get gameWon {
    var won = isComplete && innerState == SudokuInnerState.win;
    if (won) {
      _isPaused = true;
    }
    return won;
  }

  bool get gameLost {
    var lost = isComplete && innerState != SudokuInnerState.win;
    if (lost) didMakeAnyErrors = true;
    return lost;
  }

  bool get paused => innerState == SudokuInnerState.paused;

  List<List<int>> get values {
    List<List<int>> vals = [];
    for (int x = 0; x < 9; x++) {
      vals.add(List<int>.generate(
          9, (y) => _values[x][y].guess ?? _values[x][y].num));
    }
    return vals;
  }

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
  double left = 0.0;
  double top = 0.0;

  onScaleStart(ScaleStartDetails details) {
    _baseScaleFactor = scaleFactor;
    notifyListeners();
  }

  scaleUpdateDetails(ScaleUpdateDetails details) {
    left = left + details.focalPointDelta.dx;
    top = top + details.focalPointDelta.dy;
    scaleFactor = _baseScaleFactor * details.scale;
    if (scaleFactor <= 0.2) {
      scaleFactor = 0.3;
    } else if (scaleFactor >= 4) {
      scaleFactor = 4;
    }
    notifyListeners();
  }

  showValue(x, y) {
    _values[x][y].showValue();
    notifyListeners();
  }

  removeGuess(x, y) {
    if (innerState == SudokuInnerState.started &&
        _values[x][y].css != DisplayedState.given) {
      _setFocus(x, y);
      _values[x][y].shouldDisplayWrong = false;
      _values[x][y].css = DisplayedState.empty;
      _values[x][y].guess = null;
      notifyListeners();
    }
  }

  bool get isComplete {
    var comp = _values.fold(
        true,
        (bool colPrevValue, rows) =>
            colPrevValue &&
            rows.fold(
                true,
                (bool rowPrevValue, element) =>
                    rowPrevValue && element.css != DisplayedState.empty));
    if (comp) {
      for (var rows in _values) {
        for (var cell in rows) {
          if (!cell.correctGuess) {
            cell.shouldDisplayWrong = true;
          }
        }
      }
    }
    return comp;
  }

  void _updateComplete() {
    bool won = _values.fold(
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
      if (gameDifficulty == Difficulty.difficult && !didMakeAnyErrors) {
        extremeVisible = true;
      }
      if (onWin != null) onWin!();
    }
  }

  guessValue(int value, x, y) {
    if (innerState == SudokuInnerState.started &&
        _values[x][y].css != DisplayedState.given) {
      _setFocus(x, y);
      _values[x][y].addGuess(value);
      _updateComplete();
      notifyListeners();
    }
  }

  reinitialize(context, {required Difficulty difficulty}) {
    _isPaused = false;
    innerState = SudokuInnerState.started;
    gameDifficulty = difficulty;
    lastFocusX = 10;
    lastFocusY = 10;
    didMakeAnyErrors = false;
    _values = [];
    List<List<int>> sudoku;
    onWin = null;
    resize(context);

    switch (difficulty) {
      case Difficulty.debug:
        sudoku =
            SudokuGenerator(emptySquares: 3, uniqueSolution: true).newSudoku;
        break;
      case Difficulty.easy:
        sudoku =
            SudokuGenerator(emptySquares: 27, uniqueSolution: true).newSudoku;
        break;
      case Difficulty.medium:
        sudoku =
            SudokuGenerator(emptySquares: 36, uniqueSolution: true).newSudoku;
        break;
      case Difficulty.difficult:
        sudoku =
            SudokuGenerator(emptySquares: 54, uniqueSolution: true).newSudoku;
        break;
      case Difficulty.extreme:
        sudoku = SudokuGenerator(emptySquares: 81 - 17, uniqueSolution: false)
            .newSudoku;
        break;
    }

    var solutions = SudokuSolver.solve(sudoku);
    if (kDebugMode) {
      print("Difficulty selected: $difficulty");
      SudokuUtilities.printSudoku(sudoku);
    }
    for (int x = 0; x < 9; x++) {
      _values.add(<CellState>[]);
      for (var y = 0; y < 9; y++) {
        int value = sudoku[x][y];
        var state = DisplayedState.given;
        if (value == 0) {
          value = solutions[x][y];
          state = DisplayedState.empty;
        }
        _values[x].add(CellState(value, state));
      }
    }
  }

  CellState cellState(int x, int y) {
    return _values[x][y];
  }

  void resize(context) {
    var size = MediaQuery.of(context).size;
    var padding = MediaQuery.of(context).padding;
    var wishedSized = (size.width < 600)
        ? Constants.sudokuSideLength * 1.02
        : Constants.sudokuSideLength * 1.4;

    // the extreme Screens
    if (size.width > 1800) {
      wishedSized = Constants.sudokuSideLength * 2;
    }
    var safeHeight = size.height -
        padding.top -
        padding.bottom -
        AppBar().preferredSize.height;
    var safeWidth = size.width - padding.left - padding.right;

    if (safeWidth <= safeHeight) {
      scaleFactor = safeWidth / wishedSized;
    } else {
      scaleFactor = safeHeight / wishedSized;
    }
    left = (safeWidth - Constants.sudokuSideLength) / 2;
    top = (safeHeight - Constants.sudokuSideLength) / 2;
  }
}
