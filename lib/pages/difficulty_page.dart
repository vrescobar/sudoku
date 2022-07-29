import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:phlox_animations/phlox_animations.dart';
import 'package:provider/provider.dart';

import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/pages/debug_page.dart';
import 'package:sudoku/pages/sudoku_page.dart';
import 'package:sudoku/widgets/show_version.dart';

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
    var sudoku = Provider.of<SudokuState>(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (kDebugMode)
            IconButton(
                onPressed: () =>
                    Navigator.pushNamed(context, DebugPage.pageRoute),
                icon: const Icon(Icons.settings))
        ],
      ),
      body: ShowVersion(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              const PhloxAnimations(
                fromY: -200,
                toY: 0,
                duration: Duration(seconds: 1),
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: FittedBox(
                    fit: BoxFit.fitWidth,
                    child: Text(
                      "Handrwritten Sudoku",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: "IndieFlower",
                        fontSize: 80,
                      ),
                    ),
                  ),
                ),
              ),
              if (MediaQuery.of(context).size.width < 600)
                PhloxAnimations(
                  fromX: MediaQuery.of(context).size.width + 200,
                  toY: 0,
                  duration: const Duration(seconds: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: FittedBox(
                        fit: BoxFit.fitWidth,
                        child: Text(
                          '⚠️ This game is meant for large screens and requires a Digital Pen ⚠️',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error),
                        )),
                  ),
                ),
              const SizedBox(height: 32),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Select your difficulty'),
                  const SizedBox(height: 32),
                  if (kDebugMode)
                    TextButton(
                        onPressed: () => start(context, Difficulty.debug),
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
                  if (sudoku.extremeVisible)
                    TextButton(
                        onPressed: () => start(context, Difficulty.extreme),
                        child: Text(
                          "💀 Master Logician 💀",
                          style: TextStyle(color: Colors.red.shade900),
                        )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
