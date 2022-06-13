import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sudoku/widgets/charbart_prediction.dart';
import 'package:sudoku/widgets/input_canvas.dart';

class RecognizerTestPage extends StatefulWidget {
  const RecognizerTestPage({Key? key}) : super(key: key);

  @override
  State<RecognizerTestPage> createState() => _RecognizerTestPageState();
}

class _RecognizerTestPageState extends State<RecognizerTestPage> {
  List<dynamic> predictions = [];
  final duration = const Duration(seconds: 1);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recognizer test")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: const Text('Write a Number to test the performance'),
            ),
          ),
          InputCanvas(
            context,
            waitBeforeDetection: duration,
            decoration: BoxDecoration(
              border: Border.all(
                width: 3.0,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            guessCallBack: (List<dynamic> preds, int topGuess) {
              setState(() {
                predictions = preds;
              });
              Timer(duration, () {
                setState(() {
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
