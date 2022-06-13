import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/recognizer.dart';

class RecognizerCanvas {
  late Recognizer recognizer;
  List<Offset> points;
  List<dynamic> predictions = [];
  int? guess;

  RecognizerCanvas(BuildContext context, {this.points = const []}) {
    recognizer = Provider.of<Recognizer>(context, listen: false);
    reset();
  }

  reset() {
    points = [];
    predictions = [];
    guess = null;
  }

  void addPoint(Offset offset) {
    points.add(offset);
  }

  Future<int> endAddingElements() async {
    var picture = recognizer.pointsToPicture(points);
    predictions = await recognizer.recognize(picture);
    predictions.sort(((a, b) =>
        (a["confidence"] as double).compareTo(b["confidence"] as double)));
    guess = predictions.first["index"];
    return predictions.first["index"];
  }
}
