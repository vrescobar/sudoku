import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/canvas_state.dart';
import 'package:sudoku/widgets/charbart_prediction.dart';
import 'package:sudoku/widgets/input_canvas.dart';

class RecognizerPage extends StatelessWidget {
  const RecognizerPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var canvas = Provider.of<CanvasState>(context, listen: false);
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
            decoration: BoxDecoration(
              border: Border.all(
                width: 3.0,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            guessPromise: (_) {
              Timer(const Duration(seconds: 3), canvas.reset);
            },
          ),
          const CharBarPrediction(),
        ],
      ),
    );
  }
}
