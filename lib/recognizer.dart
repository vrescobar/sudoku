import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:tflite/tflite.dart';

final _canvasCullRect = Rect.fromPoints(
  Offset.zero,
  Offset(Constants.imageSize, Constants.imageSize),
);

final _whitePaint = Paint()
  ..strokeCap = StrokeCap.round
  ..color = Colors.white
  ..strokeWidth = Constants.strokeWidth;

final _bgPaint = Paint()..color = Colors.black;

class Recognizer extends ChangeNotifier {
  Recognizer() {
    loadModel();
  }

  Future loadModel() {
    Tflite.close();

    return Tflite.loadModel(
      model: "assets/converted_mnist_model.tflite",
      labels: "assets/labels.txt",
    );
  }

  @override
  dispose() {
    Tflite.close();
    super.dispose();
  }

  Future<Uint8List> previewImage(List<Offset> points) async {
    final picture = pointsToPicture(points);
    final image = await picture.toImage(
        Constants.mnistImageSize, Constants.mnistImageSize);
    var pngBytes = (await image.toByteData(format: ImageByteFormat.png))!;

    return pngBytes.buffer.asUint8List();
  }

  Future<List<dynamic>> recognize(Picture picture) async {
    Uint8List bytes =
        await _imageToByteListUint8(picture, Constants.mnistImageSize);
    return (await _predict(bytes)) ?? [];
  }

  Future<List<dynamic>?> _predict(Uint8List bytes) {
    return Tflite.runModelOnBinary(binary: bytes);
  }

  Future<Uint8List> _imageToByteListUint8(Picture pic, int size) async {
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

  Picture pointsToPicture(List<Offset> points) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder, _canvasCullRect)
      ..scale(Constants.mnistImageSize / Constants.canvasSize);

    canvas.drawRect(
        Rect.fromLTWH(0, 0, Constants.imageSize, Constants.imageSize),
        _bgPaint);

    canvas.drawPoints(PointMode.points, points, _whitePaint);

    return recorder.endRecording();
  }
}
