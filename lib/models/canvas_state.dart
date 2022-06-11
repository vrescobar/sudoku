import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sudoku/recognizer.dart';

class CanvasState with ChangeNotifier {
  final Recognizer recognizer = Recognizer();
  List<Offset> points;
  Picture? picture;
  List<dynamic> predictions = [];
  int? guess;

  CanvasState({this.points = const []}) {
    recognizer.loadModel();
    reset();
  }

  reset() {
    points = [];
    predictions = [];
    picture = null;
    guess = null;
    notifyListeners();
  }

  void addPoint(Offset offset) {
    points.add(offset);
    notifyListeners();
  }

  Future<int> endAddingElements() async {
    picture = recognizer.pointsToPicture(points);
    predictions = await recognizer.recognize(picture!);
    predictions.sort(((a, b) =>
        (a["confidence"] as double).compareTo(b["confidence"] as double)));
    guess = predictions.first["index"];
    notifyListeners();
    return predictions.first["index"];
  }
}
