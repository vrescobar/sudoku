import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/widgets/overlay_blurred.dart';
import 'package:sudoku/widgets/scale_adjuster.dart';

import 'package:sudoku/widgets/sudoku.dart';
import 'package:sudoku/models/sudoku_state.dart';

class SudokuPage extends StatefulWidget {
  final Difficulty difficulty;

  static var pageRoute = "/sudoku";

  const SudokuPage(this.difficulty, {Key? key}) : super(key: key);

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  bool isPaused = false;
  bool blurrGame = false;
  bool scaleMode = true;

  Timer? timer;
  int secondsPassed = 0;
  int seconds = 0;
  int minutes = 0;
  int hours = 0;

  @override
  void initState() {
    timer ??= Timer.periodic(const Duration(seconds: 1), (Timer t) {
      handleTick();
    });
    super.initState();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void handleTick() {
    if (!isPaused) {
      setState(() {
        secondsPassed = secondsPassed + 1;
        seconds = secondsPassed % 60;
        minutes = secondsPassed ~/ 60;
        hours = secondsPassed ~/ (60 * 60);
      });
    }
  }

  Future<bool> _onWillPop() async {
    setState(() {
      blurrGame = true;
      isPaused = true;
    });
    var sudoku = Provider.of<SudokuState>(context, listen: false);
    if (sudoku.gameWon) {
      sudoku.endGame = true;
      Navigator.of(context).pop(true);
      return true;
    }
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Are you sure?'),
            content: const Text(
              "Are you sure you want to exit the game?",
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(false);
                  setState(() {
                    blurrGame = false;
                  });
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  sudoku.endGame = true;
                  Navigator.of(context).pop(true);
                },
                child: const Text('Exit'),
              ),
            ],
          ),
        ).whenComplete(() {
          setState(() {
            blurrGame = false;
            isPaused = false;
          });
        })) ??
        false;
  }

  Future<bool> alertPausedGame(SudokuState sudoku) async {
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Center(child: Text("Game Paused")),
            actions: <Widget>[
              Center(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 35,
                      onPressed: () {
                        setState(() {
                          blurrGame = false;
                          isPaused = false;
                          sudoku.paused = false;
                        });
                        Navigator.of(context).pop(false);
                      },
                      icon: const Icon(Icons.play_arrow),
                    ),
                    const Text("Continue?"),
                  ],
                ),
              ),
            ],
          ),
        )) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    String difficulty;
    switch (widget.difficulty) {
      case Difficulty.beginner:
        difficulty = "Debug";
        break;
      case Difficulty.easy:
        difficulty = "Easy";
        break;
      case Difficulty.medium:
        difficulty = "Medium";
        break;
      case Difficulty.difficult:
        difficulty = "Hard";
        break;
    }

    var sudoku = Provider.of<SudokuState>(context);
    var pauseButton = IconButton(
      iconSize: 35,
      onPressed: () {
        if (sudoku.paused) {
          setState(() {
            blurrGame = false;
            isPaused = false;
            sudoku.paused = false;
          });
        } else {
          setState(() {
            blurrGame = true;
            isPaused = true;
            sudoku.paused = true;
          });
          alertPausedGame(sudoku);
        }
      },
      icon: Icon(
        sudoku.paused ? Icons.play_arrow : Icons.pause,
      ),
    );
    if (sudoku.gameWon) {
      setState(() {
        isPaused = true;
      });
    }
    Widget pageTitle = (MediaQuery.of(context).size.width >= 600)
        ? Text('$difficulty game')
        : Container();
    Widget congratulations = FittedBox(
        alignment: AlignmentDirectional.topCenter,
        fit: BoxFit.fitWidth,
        child: Padding(
            padding: const EdgeInsets.all(32),
            child: sudoku.gameWon
                ? Text('Congratulations you won!',
                    style: TextStyle(color: Colors.green.shade700))
                : (sudoku.gameLost)
                    ? const Text('Some values are wrong!',
                        style: TextStyle(color: Colors.red))
                    : Container()));
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              pageTitle,
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() {
                      scaleMode = !scaleMode;
                    }),
                    icon: Stack(children: [
                      const Icon(Icons.zoom_in_sharp),
                      Padding(
                        padding: const EdgeInsets.only(left: 16, top: 10),
                        child: Icon(
                          scaleMode
                              ? Icons.lock_open_outlined
                              : Icons.lock_sharp,
                          size: 16,
                        ),
                      ),
                    ]),
                  ),
                  if (!sudoku.gameWon) pauseButton,
                  Text([hours, minutes, seconds]
                      .map((e) => e.toString().padLeft(2, '0'))
                      .join(':')),
                ],
              ),
            ],
          ),
        ),
        body: ScaleAdjuster(
          scalable: scaleMode,
          child: Container(
            color: Colors.white70,
            child: Stack(
              fit: StackFit.expand,
              children: [
                congratulations,
                Positioned(
                  left: sudoku.left,
                  top: sudoku.top,
                  child: Transform.scale(
                    scale: sudoku.scaleFactor,
                    child: const Sudoku(),
                  ),
                ),
                if (blurrGame) OverlayBlurred(child: Container()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
