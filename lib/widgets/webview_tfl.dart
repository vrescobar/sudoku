import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';

import 'package:sudoku/recognizer.dart';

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
  void initState() {
    super.initState();

    // Enable virtual display.
    if (Platform.isAndroid || Platform.isIOS) {
      print("Platform is Android or iOS");
      // if (Platform.isAndroid) {
      //   WebView.platform = AndroidWebView();
      // } else {
      //   WebView.platform = CupertinoWebView();
      // }
      // webWidget ??= WebView(
      //   initialUrl: "about:blank",
      //   onWebViewCreated: (WebViewController controller) async {
      //     await controller.loadFlutterAsset("assets/tflite.html");
      //     rec.webViewController = controller;
      //     if (kDebugMode) {
      //       print("Javascript engine initialized");
      //     }
      //   },
      //   javascriptMode: JavascriptMode.unrestricted,
      //   javascriptChannels: {
      //     JavascriptChannel(
      //         name: 'Print',
      //         onMessageReceived: (JavascriptMessage message) {
      //           //This is where you receive message from
      //           //javascript code and handle in Flutter/Dart
      //           //like here, the message is just being printed
      //           //in Run/LogCat window of android studio
      //           // print('message object: $message');
      //           print(message.message);
      //         })
      //   },
      // );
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
