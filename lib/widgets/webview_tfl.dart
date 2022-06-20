import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sudoku/recognizer.dart';
import 'package:webview_flutter_plus/webview_flutter_plus.dart';

class WebViewTFLite extends StatefulWidget {
  final Widget child;
  const WebViewTFLite({Key? key, required this.child}) : super(key: key);

  @override
  State<WebViewTFLite> createState() => _WebViewTFLiteState();
}

class _WebViewTFLiteState extends State<WebViewTFLite> {
  final Recognizer rec = Recognizer();

  Widget? webWidget;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // Enable virtual display.
    if (Platform.isAndroid || Platform.isIOS) {
      if (Platform.isAndroid) {
        WebViewPlus.platform = AndroidWebView();
      } else {
        WebViewPlus.platform = CupertinoWebView();
      }
      webWidget ??= WebViewPlus(
        initialUrl: "",
        onWebViewCreated: (WebViewPlusController controller) async {
          await controller.loadUrl("assets/tflite.html");
          // await controller.loadFlutterAsset("assets/tf.min.js");
          // await controller.loadFlutterAsset("assets/tflite-loader.js");

          rec.webViewPlusController = controller;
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Visibility(
          visible: true,
          child: SizedBox(
            height: 1,
            width: 1,
            child: webWidget,
          ),
        ),
        widget.child,
      ],
    );
  }
}
