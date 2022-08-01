import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/cell_model.dart';

import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/models/timer_state.dart';
import 'package:sudoku/widgets/lockable_button.dart';
import 'package:sudoku/widgets/overlay_blurred.dart';
import 'package:sudoku/widgets/scale_adjuster.dart';
import 'package:sudoku/widgets/sudoku.dart';
import 'package:phlox_animations/phlox_animations.dart';
import 'package:sudoku/widgets/timer_runs.dart';

class SudokuPage extends StatefulWidget {
  static var pageRoute = "/sudoku";

  const SudokuPage({Key? key}) : super(key: key);

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  bool confettiPlaying = false;

  ConfettiController? _confettiController;

  Size? oldSize;
  Object? oldOrientation;

  @override
  void initState() {
    _confettiController?.addListener(() {
      confettiPlaying =
          _confettiController?.state == ConfettiControllerState.playing;
    });
    super.initState();
  }

  @override
  void dispose() {
    _confettiController?.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    var sudoku = Provider.of<SudokuState>(context, listen: false);
    if (sudoku.gameWon) {
      Provider.of<TimerState>(context, listen: false).isPaused = true;
      sudoku.endGame = true;
      Navigator.of(context).pop(true);
      return true;
    }
    final tc = Provider.of<TimerState>(context, listen: false);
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
                  tc.isPaused = false;
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
                child: const Text('Exit'),
              ),
            ],
          ),
        ).whenComplete(() {
          tc.isPaused = false;
        })) ??
        false;
  }

  Future<bool> alertPausedGame() async {
    // clicking out is still pause
    final tc = Provider.of<TimerState>(context, listen: false);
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
                        tc.isPaused = false;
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
        true;
  }

  @override
  Widget build(BuildContext context) {
    final sudoku = Provider.of<SudokuState>(context, listen: true);
    final tc = Provider.of<TimerState>(context, listen: false);

    String difficulty;
    int amountConfetti;
    Duration confettiDuration;
    sudoku.onWin = _confettiController?.play;

    switch (sudoku.gameDifficulty) {
      case Difficulty.debug:
        difficulty = "Debug";
        amountConfetti = 20;
        confettiDuration = const Duration(seconds: 1);
        break;
      case Difficulty.easy:
        difficulty = "Easy";
        amountConfetti = 20;
        confettiDuration = const Duration(seconds: 1);
        break;
      case Difficulty.medium:
        difficulty = "Medium";
        amountConfetti = 40;
        confettiDuration = const Duration(seconds: 2);
        break;
      case Difficulty.difficult:
        difficulty = "Hard";
        amountConfetti = 80;
        confettiDuration = const Duration(seconds: 4);
        break;
      case Difficulty.extreme:
        difficulty = "Master Logician";
        amountConfetti = 3 * 80;
        confettiDuration = const Duration(seconds: 10);
        break;
    }
    _confettiController ??= ConfettiController(duration: confettiDuration);

    final handTouchAllowed = LockableButton(
      activeCondition: sudoku.handWrittingAllowed,
      action: () => sudoku.handWrittingAllowed = !sudoku.handWrittingAllowed,
      functionIcon: Icons.touch_app_outlined,
    );
    // final zoomLock = LockableButton(
    //   action: () => sudoku.scaleMode = !sudoku.scaleMode,
    //   functionIcon: Icons.zoom_in_sharp,
    //   activeCondition: sudoku.scaleMode,
    // );

    var pauseButton = IconButton(
      iconSize: 35,
      onPressed: () async {
        if (tc.isPaused) {
          tc.isPaused = false;
        } else {
          tc.isPaused = true;
          tc.isPaused = await alertPausedGame();
        }
      },
      icon: Icon(
        tc.isPaused ? Icons.play_arrow : Icons.pause,
      ),
    );

    Widget congratulations = FittedBox(
        alignment: AlignmentDirectional.topCenter,
        fit: BoxFit.fitWidth,
        child: sudoku.gameWon
            ? PhloxAnimations(
                fromY: -200,
                toY: 0,
                duration: const Duration(seconds: 2),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Congratulations you won!',
                      style: TextStyle(color: Colors.green.shade700)),
                ),
              )
            : (sudoku.gameLost)
                ? PhloxAnimations(
                    fromY: -200,
                    toY: 0,
                    duration: const Duration(seconds: 1),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('Some values are wrong!',
                          style: TextStyle(color: Colors.red.withAlpha(200))),
                    ),
                  )
                : Container());

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (MediaQuery.of(context).size.width >= 600)
                Text('$difficulty game'),
              Row(
                children: [
                  handTouchAllowed,
                  // zoomLock,
                  if (!sudoku.gameWon) pauseButton,
                  const TimerRuns(
                    key: GlobalObjectKey("sudoku_timer"),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: OrientationBuilder(
          builder: (BuildContext context, Orientation newOrientation) {
            return ScaleAdjuster(
              scalable: sudoku.scaleMode,
              child: Container(
                color: Colors.white70,
                child: Builder(builder: (BuildContext context) {
                  oldSize ??= MediaQuery.of(context).size;
                  oldOrientation ??= newOrientation;

                  var size = MediaQuery.of(context).size;
                  var orientation = newOrientation;

                  if (!(size == oldSize && orientation == oldOrientation)) {
                    oldSize = size;
                    oldOrientation = orientation;
                    sudoku.resize(context);
                  }
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        left: sudoku.left,
                        top: sudoku.top,
                        child: Transform.scale(
                          scale: sudoku.scaleFactor,
                          child: const Sudoku(),
                        ),
                      ),
                      if (Provider.of<TimerState>(context, listen: true)
                              .isPaused &&
                          !sudoku.gameWon)
                        OverlayBlurred(child: Container()),
                      congratulations,
                      if (sudoku.gameWon)
                        Center(
                          child: ConfettiWidget(
                            confettiController: _confettiController!,
                            blastDirection: -pi / 2, // radial value - LEFT
                            numberOfParticles: amountConfetti,
                            // particleDrag: 0.05, // apply drag to the confetti
                            emissionFrequency: 0.01, // how often it should emit
                            gravity: 0.05, // gravity - or fall speed
                          ),
                        )
                    ],
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }
}
