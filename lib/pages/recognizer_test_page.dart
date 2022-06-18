// ignore_for_file: prefer_collection_literals

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:sudoku/constants.dart';
import 'package:sudoku/widgets/charbart_prediction.dart';
import 'package:sudoku/widgets/input_canvas.dart';
import 'package:sudoku/widgets/webview_example.dart';

class RecognizerTestPage extends StatefulWidget {
  const RecognizerTestPage({Key? key}) : super(key: key);

  @override
  State<RecognizerTestPage> createState() => _RecognizerTestPageState();
}

class _RecognizerTestPageState extends State<RecognizerTestPage> {
  List<dynamic> predictions = [];
  Image? computerView;
  final duration = const Duration(seconds: 5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Handwritting recognition test")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const Visibility(
            visible: true,
            child: SizedBox(
              height: 1,
              width: 1,
              child: WebViewExample(),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: Text(
                (computerView == null)
                    ? 'Write a Number to test the performance'
                    : "What the computer sees",
                style: const TextStyle(
                  fontFamily: "IndieFlower",
                  fontSize: 30,
                ),
              ),
            ),
          ),
          if (computerView != null)
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                    width: 3.0,
                    color: Colors
                        .amber //Theme.of(context).colorScheme.inversePrimary,
                    ),
              ),
              child: SizedBox(
                width: Constants.imageSize,
                height: Constants.imageSize,
                child: computerView,
              ),
            )
          else
            InputCanvas(
              context,
              cleanAfter: true,
              waitBeforeDetection: const Duration(seconds: 3),
              decoration: BoxDecoration(
                border: Border.all(
                  width: 3.0,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              guessCallBack:
                  (ByteData? pngBytes, List<dynamic> preds, int topGuess) {
                setState(() {
                  predictions = preds;
                  if (pngBytes != null) {
                    computerView =
                        Image.memory(Uint8List.view(pngBytes.buffer));
                  }
                });

                Timer(duration, () {
                  setState(() {
                    computerView = null;
                    predictions = [];
                  });
                });
              },
            ),
          CharBarPrediction(predictions: predictions),
        ],
      ),
    );
  }
}
