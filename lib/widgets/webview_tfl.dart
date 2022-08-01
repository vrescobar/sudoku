// ignore_for_file: depend_on_referenced_packages
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sudoku/recognizer/recognizer.dart';
import 'package:async/async.dart' show AsyncMemoizer;
import 'package:webview_flutter_plus/webview_flutter_plus.dart';

class WebViewTFLite extends StatefulWidget {
  /*
  Returns a webview on Android and iOS and a container on browser
  */
  final Widget? child;
  const WebViewTFLite({this.child, Key? key}) : super(key: key);
  @override
  State<WebViewTFLite> createState() => _WebViewTFLiteState();
}

class _WebViewTFLiteState extends State<WebViewTFLite> {
  Widget? wv;
  final AsyncMemoizer _memoizer = AsyncMemoizer();

  Widget getWebView(Recognizer rec) {
    // Enable virtual display.
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      if (Platform.isAndroid) {
        WebViewPlus.platform = AndroidWebView();
      } else {
        WebViewPlus.platform = CupertinoWebView();
      }
      return WebViewPlus(
        initialUrl: "",
        onWebViewCreated: (WebViewPlusController controller) async {
          await controller.loadUrl("assets/tflite.html");

          rec.controller = controller;
          if (kDebugMode) {
            print("Javascript engine initialized");
          }
        },
        javascriptMode: JavascriptMode.unrestricted,
        javascriptChannels: {
          JavascriptChannel(
              name: 'Print',
              onMessageReceived: (JavascriptMessage message) {
                if (kDebugMode) {
                  print('JS: ${message.message}');
                }
              })
        },
      );
    } else {
      return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    _memoizer.runOnce(() {
      wv = getWebView(Recognizer.instance);
    });
    return Stack(children: [
      SizedBox(
        height: 1,
        width: 1,
        child: wv ?? Container(),
      ),
      widget.child ?? Container(),
    ]);
  }
}
