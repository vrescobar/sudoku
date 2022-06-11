import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:sudoku/recognizer.dart';

class CanvasState with ChangeNotifier {
  final Recognizer recognizer = Recognizer();
  List<Offset> points;
  Picture? picture;
  List<dynamic> predictions = [];

  CanvasState({this.points = const []}) {
    recognizer.loadModel();
    reset();
  }

  reset() {
    points = [];
    predictions = [];
    picture = null;
    notifyListeners();
  }

  void addPoint(Offset offset) {
    points.add(offset);
    notifyListeners();
  }

  endAddingElements() async {
    picture = recognizer.pointsToPicture(points);
    predictions = await recognizer.recognize(picture!);
    notifyListeners();
  }
}
