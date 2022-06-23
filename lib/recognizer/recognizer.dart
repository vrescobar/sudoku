import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';

import "recognizer_webview.dart" if (dart.library.js) "recognizer_js.dart";

abstract class Recognizer {
  static late Recognizer _instance;

  static Recognizer get instance {
    _instance = getInstance();
    return _instance;
  }

  Future<List<dynamic>?> predict(Float32List bytes);

  dynamic controller;

  Future<List<dynamic>> recognize(Picture picture) async {
    Float32List bytes = await imageToByteListUint8(picture);
    return (await predict(bytes)) ?? [];
  }

  Future<Float32List> imageToByteListUint8(Picture pic) async {
    var size = Constants.mnistCanvas;
    final img = await pic.toImage(size, size);
    final imgBytes = await img.toByteData();
    final resultBytes = Float32List(size * size);
    final buffer = Float32List.view(resultBytes.buffer);

    int index = 0;

    for (int i = 0; i < imgBytes!.lengthInBytes; i += 4) {
      final r = imgBytes.getUint8(i);
      final g = imgBytes.getUint8(i + 1);
      final b = imgBytes.getUint8(i + 2);
      buffer[index++] = (r + g + b) / 3.0 / 255.0;
    }

    return resultBytes.buffer.asFloat32List();
  }

  final _canvasRecreation =
      Rect.fromLTWH(0, 0, Constants.imageSize, Constants.imageSize);

  final _strokePaint = Paint()
    ..strokeCap = StrokeCap.round
    ..color = Colors.white
    ..strokeWidth = Constants.strokeWidth;

  final _backgroundPaint = Paint()..color = Colors.black;

  Future<Picture> linesToPicture(List<List<Offset>> lines) async {
    final recorder = PictureRecorder();
    var rationCanvasToMNISTCanvas = Constants.mnistCanvas / Constants.imageSize;
    final canvas = Canvas(recorder, _canvasRecreation)
      ..scale(rationCanvasToMNISTCanvas);

    // Black Rectangle
    canvas.drawRect(
        Rect.fromLTWH(0, 0, Constants.imageSize, Constants.imageSize),
        _backgroundPaint);

    var r = centeredRect(lines);
    canvas.drawRect(r, _strokePaint..color = Colors.red);
    var r2 = r.deflate(2);
    canvas.drawRect(r2, _strokePaint..color = Colors.black);

    for (var line in lines) {
      canvas.drawPoints(
          PointMode.lines, line, _strokePaint..color = Colors.white);
    }
    return recorder.endRecording();
  }

  checkCanvas(List<List<Offset>> lines) async {
    var picture = await linesToPicture(lines);
    var bg =
        (await picture.toImage(Constants.mnistCanvas, Constants.mnistCanvas));
    ByteData? png = await bg.toByteData(format: ImageByteFormat.png);
    List<dynamic> predictions = await recognize(picture);
    predictions.sort(((a, b) =>
        (a["confidence"] as double).compareTo(b["confidence"] as double)));
    return {"predictions": predictions, "computerImage": png};
  }
}

bool isSmaller(List<List<Offset>> lines, double minSide) {
  Size minimalSquare = Rect.fromLTWH(0, 0, minSide, minSide).size;
  Size givenRect = minimalRect(lines).size;

  if (kDebugMode) {
    if (minimalSquare > givenRect) {
      print("skipped because the Rect is too small");
    }
  }
  return minimalSquare >= givenRect;
}

Rect minimalRect(List<List<Offset>> lines) {
  List<Offset> points = lines
      .fold([], (previousValue, element) => previousValue..addAll(element));

  double leftMost = points
      .reduce((value, element) => (value.dx < element.dx) ? value : element)
      .dx;
  double rightMost = points
      .reduce((value, element) => (value.dx > element.dx) ? value : element)
      .dx;
  double topMost = points
      .reduce((value, element) => (value.dy < element.dy) ? value : element)
      .dy;
  double bottomMost = points
      .reduce((value, element) => (value.dy > element.dy) ? value : element)
      .dy;

  var off = const Offset(1, 1);
  return Rect.fromPoints(
    Offset(leftMost, topMost) - off,
    Offset(rightMost, bottomMost) + off,
  );
}

Rect centeredRect(List<List<Offset>> lines) {
  var mr = minimalRect(lines);
  var begin = -Offset(mr.left, mr.top);
  var recenter = Offset((Constants.imageSize - mr.width) / 2,
      (Constants.imageSize - mr.height) / 2);
  var newMR = mr.shift(begin + recenter);
  return newMR;
}

List<List<Offset>> centeredLines(List<List<Offset>> lines) {
  List<Offset> points = lines
      .fold([], (previousValue, element) => previousValue..addAll(element));

  double leftMost = points
      .reduce((value, element) => (value.dx < element.dx) ? value : element)
      .dx;
  double topMost = points
      .reduce((value, element) => (value.dy < element.dy) ? value : element)
      .dy;

  var mr = minimalRect(lines);
  final double beginWidth = (Constants.mnistCanvas - mr.width) / 2;
  final double beginHeight = (Constants.mnistCanvas - mr.height) / 2;
  final offsetCorrection =
      -Offset(leftMost, topMost) + Offset(beginWidth, beginHeight);

  List<List<Offset>> centeredLines = [];
  for (var line in lines) {
    List<Offset> newLine = [];
    for (Offset point in line) {
      var newPoint = point - offsetCorrection;
      newLine.add(newPoint);
    }
    centeredLines.add(line);
  }

  return centeredLines;
}
