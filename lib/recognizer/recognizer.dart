import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';

import "recognizer_webview.dart" if (dart.library.js) "recognizer_js.dart";

abstract class Recognizer {
  static late Recognizer _instance;

  static Recognizer get instance {
    _instance = getInstance();
    return _instance;
  }

  Future<List<dynamic>?> predict(Float32List bytes) {
    return Future.value([]);
  }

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

    for (var line in lines) {
      canvas.drawPoints(PointMode.lines, line, _strokePaint);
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
