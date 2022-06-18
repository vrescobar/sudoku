import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sudoku/recognizer.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewExample extends StatefulWidget {
  const WebViewExample({Key? key}) : super(key: key);

  @override
  State<WebViewExample> createState() => _WebViewExampleState();
}

class _WebViewExampleState extends State<WebViewExample> {
  final Recognizer rec = Recognizer();

  @override
  void initState() {
    super.initState();
    // Enable virtual display.
    if (Platform.isAndroid) {
      WebView.platform = AndroidWebView();
    } else {
      WebView.platform = CupertinoWebView();
    }
  }

  @override
  Widget build(BuildContext context) {
    return WebView(
      initialUrl: "about:blank",
      onWebViewCreated: (WebViewController controller) async {
        await controller.loadFlutterAsset("assets/tflite.html");
        rec.webViewController = controller;
        print("initialized");
      },
      javascriptMode: JavascriptMode.unrestricted,
      javascriptChannels: {
        JavascriptChannel(
            name: 'Print',
            onMessageReceived: (JavascriptMessage message) {
              //This is where you receive message from
              //javascript code and handle in Flutter/Dart
              //like here, the message is just being printed
              //in Run/LogCat window of android studio
              // print('message object: $message');
              // print(message.message);
            })
      },
    );
  }
}
