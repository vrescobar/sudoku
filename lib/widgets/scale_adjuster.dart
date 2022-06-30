import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/widgets/overlay_blurred.dart';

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
    return GestureDetector(
      onScaleStart: sudoku.onScaleStart,
      onScaleUpdate: sudoku.scaleUpdateDetails,
      child: child,
    );
  }
}

class ScaleOverlay extends StatelessWidget {
  const ScaleOverlay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScaleAdjuster(
      child: OverlayBlurred(
        child: Center(
          child: Container(
            height: 32 * 4,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(
                Radius.circular(20.0),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: const [
                  Text("Pinch using two fingers to zoom"),
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: Icon(Icons.zoom_in_map),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
