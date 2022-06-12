import 'package:flutter/material.dart';
import 'package:sudoku/recognizer.dart';

class CanvasState with ChangeNotifier {
  final Recognizer recognizer = Recognizer();
  List<Offset> points;
  List<dynamic> predictions = [];
  int? guess;

  CanvasState({this.points = const []}) {
    recognizer.loadModel();
    reset();
  }

  reset() {
    points = [];
    predictions = [];
    guess = null;
    notifyListeners();
  }

  void addPoint(Offset offset) {
    points.add(offset);
    notifyListeners();
  }

  Future<int> endAddingElements() async {
    var picture = recognizer.pointsToPicture(points);
    predictions = await recognizer.recognize(picture);
    predictions.sort(((a, b) =>
        (a["confidence"] as double).compareTo(b["confidence"] as double)));
    guess = predictions.first["index"];
    notifyListeners();
    return predictions.first["index"];
  }
}
