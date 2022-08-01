import 'dart:convert';

enum DisplayedState { empty, given, guessed }

DisplayedState deserializeDisplayedState(int i) => DisplayedState.values[i];
int serializeDisplayedState(DisplayedState ds) =>
    DisplayedState.values.indexOf(ds);

enum Difficulty { debug, easy, medium, difficult, extreme }

Difficulty difficultyDeserialize(int code) => Difficulty.values[code];

int difficultySerialize(Difficulty gameDifficulty) =>
    Difficulty.values.indexOf(gameDifficulty);

enum SudokuInnerState { started, paused, win }

SudokuInnerState deserializeInnerState(int i) => SudokuInnerState.values[i];

int serializeInnerState(SudokuInnerState innerState) =>
    SudokuInnerState.values.indexOf(innerState);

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

  Map<String, dynamic> toMap() {
    return {
      'num': num,
      'css': serializeDisplayedState(css),
      'shouldDisplayWrong': shouldDisplayWrong,
      'guess': guess,
    };
  }

  factory CellState.fromMap(Map<String, dynamic> map) {
    var cs = CellState(
        map['num']?.toInt() ?? 0, deserializeDisplayedState(map['css']!));
    cs.shouldDisplayWrong = map['shouldDisplayWrong'] ?? false;
    cs.guess = map['guess']?.toInt();
    return cs;
  }

  String toJson() => json.encode(toMap());

  factory CellState.fromJson(String source) =>
      CellState.fromMap(json.decode(source));
}
