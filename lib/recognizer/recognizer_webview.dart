import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:sudoku/recognizer/recognizer.dart';
import 'package:webview_flutter_plus/webview_flutter_plus.dart';

RecognizerWebview getInstance() => RecognizerWebview();

class RecognizerWebview extends Recognizer {
  static final RecognizerWebview _singleton = RecognizerWebview._internal();
  factory RecognizerWebview() {
    return _singleton;
  }
  RecognizerWebview._internal();

  @override
  // ignore: overridden_fields
  dynamic controller;

  @override
  Future<List<dynamic>?> predict(Float32List bytes) async {
    if (kDebugMode) {
      print("New prediction sent");
    }

    WebViewPlusController? ctx = controller;
    String? maybeResult = await ctx?.webViewController
        .runJavascriptReturningResult(
            'window.predict("${bytes.toList().toString()}");');

    if (kDebugMode) {
      print("Got a prediction back: $maybeResult");
    }
    int intResult = int.tryParse(maybeResult ?? "0") ?? 0;
    var a = {"confidence": 100.0, "predictions": intResult, "index": intResult};
    return Future.value([a]);
  }
}
