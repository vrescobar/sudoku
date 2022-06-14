import 'dart:async';
import 'dart:typed_data';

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
  Image? computerView;
  final duration = const Duration(seconds: 3);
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
          if (computerView != null)
            Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    width: 3.0,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                child: computerView)
          else
            InputCanvas(
              context,
              cleanAfer: true,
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
