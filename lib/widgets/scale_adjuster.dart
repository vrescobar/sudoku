import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/sudoku_state.dart';

class ScaleAdjuster extends StatelessWidget {
  final Widget child;
  final bool scalable;

  const ScaleAdjuster({
    Key? key,
    required this.child,
    this.scalable = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!scalable) {
      return child;
    }
    final sudoku = Provider.of<SudokuState>(context, listen: false);

    return RawGestureDetector(gestures: {
      ScaleGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<ScaleGestureRecognizer>(
        () =>
            ScaleGestureRecognizer(supportedDevices: {PointerDeviceKind.touch})
              ..onStart = sudoku.onScaleStart
              ..onUpdate = sudoku.scaleUpdateDetails,
        (instance) {},
      ),
    }, child: child);
  }
}
