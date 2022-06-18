import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sudoku/constants.dart';
import 'package:webview_flutter/src/webview.dart';

class Recognizer {
  static final Recognizer _singleton = Recognizer._internal();
  factory Recognizer() {
    return _singleton;
  }
  Recognizer._internal();

  final String modelName = 'assets/converted_mnist_model';
  final String labelsName = 'assets/labels.csv';
  WebViewController? webViewController;

  Future loadModel() async {
    // TODO
  }

  // Future<String> loadJS(String js) async {
  //   // ignore: prefer_function_declarations_over_variables

  //   var a = flutterWebViewPlugin.onStateChanged.listen((viewState) async {
  //     if (viewState.type == WebViewState.finishLoad) {
  //       String reply =
  //           (await flutterWebViewPlugin.evalJavascript(js)) ?? "loaded";
  //       return Future.value(reply);
  //     }
  //     // ignore: void_checks
  //     return Future.value("not loaded");
  //   });
  //   return a.asFuture();
  // }

  dispose() {
    // flutterWebviewPlugin.close();
  }

  Future<List<dynamic>> recognize(Picture picture) async {
    Uint8List bytes = await imageToByteListUint8(picture);
    return (await _predict(bytes)) ?? [];
  }

  Future<List<dynamic>?> _predict(Uint8List bytes) async {
    // print('the model is loaded: ${model.hashCode}');
    // File image; //TODO: recognition
    // String? prediction = await model?.getImagePrediction(image, 224, 224, "assets/labels/labels.csv");
    // return Future.value([prediction ?? ""]);
    String? maybeResult = await webViewController
        ?.runJavascriptReturningResult('window.hello("${bytes.length}");');
    int result = int.tryParse(maybeResult ?? "9") ?? 0;
    var a = {"confidence": 100.0, "predictions": result, "index": result};
    return Future.value([a]);
    // return Tflite.runModelOnBinary(binary: bytes);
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
    return recorder.endRecording();
  }
}
