import 'package:flutter/material.dart';
import 'package:sudoku/models/recognizer_canvas.dart';
import 'package:sudoku/widgets/charbart_prediction.dart';
import 'package:sudoku/widgets/input_canvas.dart';

class RecognizerTestPage extends StatelessWidget {
  const RecognizerTestPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var canvas = RecognizerCanvas(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Recognizer test")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          canvas.reset();
        },
        tooltip: 'Clean',
        child: const Icon(Icons.delete),
      ),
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
            canvas: canvas,
            decoration: BoxDecoration(
              border: Border.all(
                width: 3.0,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            guessCallBack: null,
            cleanAfer: const Duration(seconds: 2),
          ),
          CharBarPrediction(predictions: canvas.predictions),
        ],
      ),
    );
  }
}
