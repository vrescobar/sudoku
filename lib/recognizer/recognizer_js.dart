import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:sudoku/recognizer/recognizer.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:js' as js;

RecognizerJS getInstance() => RecognizerJS();

class RecognizerJS extends Recognizer {
  static final RecognizerJS _singleton = RecognizerJS._internal();
  factory RecognizerJS() {
    return _singleton;
  }
  RecognizerJS._internal();

  @override
  Future<List<dynamic>?> predict(Float32List bytes) async {
    if (kDebugMode) {
      print("New prediction sent");
    }
    String? maybeResult =
        js.context.callMethod('predict', [bytes.toList().toString()]);

    if (kDebugMode) {
      print("Got a prediction back: $maybeResult");
    }
    int intResult = int.tryParse(maybeResult ?? "0") ?? 0;
    var a = {"confidence": 100.0, "predictions": intResult, "index": intResult};
    return Future.value([a]);
  }
}
