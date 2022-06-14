import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:tflite/tflite.dart';

class Recognizer {
  static final Recognizer _singleton = Recognizer._internal();
  factory Recognizer() {
    loadModel();
    return _singleton;
  }
  Recognizer._internal();

  static Future loadModel() async {
    await Tflite.loadModel(
      model: "assets/converted_mnist_model.tflite",
      labels: "assets/labels.txt",
    );
  }

  dispose() {
    Tflite.close();
  }

  Future<List<dynamic>> recognize(Picture picture) async {
    Uint8List bytes = await imageToByteListUint8(picture);
    return (await _predict(bytes)) ?? [];
  }

  Future<List<dynamic>?> _predict(Uint8List bytes) {
    return Tflite.runModelOnBinary(binary: bytes);
  }

  Future<Uint8List> imageToByteListUint8(Picture pic) async {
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

    return resultBytes.buffer.asUint8List();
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

    /*
    // Now let's Center the image
    final recorder2 = PictureRecorder();

    double offsetXY = (Constants.mnistCanvas - Constants.mnistImageSize) *
        rationCanvasToMNISTCanvas;

    var image = await recorder
        .endRecording()
        .toImage(Constants.imageSize.toInt(), Constants.imageSize.toInt());

    final canvas2 = Canvas(
        recorder2,
        Rect.fromPoints(
          Offset.zero,
          Offset(Constants.imageSize, Constants.imageSize),
        ))
      ..scale(rationCanvasToMNISTCanvas)
      ..drawRect(Rect.fromLTWH(0, 0, Constants.imageSize, Constants.imageSize),
          _backgroundPaint);

    canvas2.drawImage(image, Offset(8, 8), _strokePaint);

    return recorder2.endRecording();
    */
    return recorder.endRecording();
  }
}
