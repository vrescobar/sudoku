import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:phlox_animations/phlox_animations.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/cell_model.dart';

import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/models/timer_state.dart';
import 'package:sudoku/pages/debug_page.dart';
import 'package:sudoku/pages/sudoku_page.dart';
import 'package:sudoku/widgets/show_version.dart';

class DifficultyPage extends StatefulWidget {
  static var pageRoute = "/";
  const DifficultyPage({Key? key}) : super(key: key);

  @override
  State<DifficultyPage> createState() => _DifficultyPageState();
}

start(context, Difficulty d) {
  Provider.of<SudokuState>(context, listen: false)
      .reinitialize(context, difficulty: d);
  Provider.of<TimerState>(context, listen: false).restartTimer();
  Provider.of<TimerState>(context, listen: false).isPaused = false;
  Navigator.of(context).pushNamed(SudokuPage.pageRoute);
}

continueGame(context, SudokuState sudoku) {
  Provider.of<TimerState>(context, listen: false).restoreTimer();
  Provider.of<TimerState>(context, listen: false).isPaused = false;
  Navigator.of(context).pushNamed(SudokuPage.pageRoute);
}

class _DifficultyPageState extends State<DifficultyPage> {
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
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),
                  FutureBuilder<bool>(
                      // first time reload from memory.
                      // Every other build only ask the endGame status
                      future: sudoku.restoreGame(context),
                      builder: (context, asyncPrefs) {
                        if (sudoku.endGame) {
                          return const Text('Select your difficulty');
                        } else {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Select your difficulty or'),
                              TextButton(
                                  onPressed: () =>
                                      continueGame(context, sudoku),
                                  child: const Text("continue last game?")),
                            ],
                          );
                        }
                        // asyncData.data.get("state")
                      }),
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
