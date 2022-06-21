import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/pages/recognizer_test_page.dart';
import 'package:sudoku/pages/sudoku_page.dart';

class DifficultyPage extends StatelessWidget {
  static var pageRoute = "/";
  const DifficultyPage({Key? key}) : super(key: key);

  start(context, Difficulty d) {
    Provider.of<SudokuState>(context, listen: false)
        .reinitialize(context, difficulty: d);
    Navigator.of(context).pushNamed(
      SudokuPage.pageRoute,
      arguments: d,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (kDebugMode)
            IconButton(
                onPressed: () =>
                    Navigator.pushNamed(context, RecognizerTestPage.pageRoute),
                icon: const Icon(Icons.settings))
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Select your difficulty'),
            if (kDebugMode)
              TextButton(
                  onPressed: () => start(context, Difficulty.beginner),
                  child: const Text("Debug Easy")),
            TextButton(
                onPressed: () => start(context, Difficulty.easy),
                child: const Text("Easy")),
            TextButton(
                onPressed: () => start(context, Difficulty.medium),
                child: const Text("Medium")),
            TextButton(
                onPressed: () => start(context, Difficulty.difficult),
                child: const Text("Difficult")),
          ],
        ),
      ),
    );
  }
}
