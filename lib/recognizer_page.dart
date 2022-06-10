import 'package:flutter/material.dart';
import 'package:sudoku/drawing_painter.dart';

class RecognizerPage extends StatefulWidget {
  const RecognizerPage({Key? key}) : super(key: key);

  @override
  State<RecognizerPage> createState() => _RecognizerPageState();
}

class _RecognizerPageState extends State<RecognizerPage> {
  List<Offset> points = [];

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
              // color: Colors.red,
              alignment: Alignment.center,
              child: const Text('Header'),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                width: 3.0,
                color: Colors.blue,
              ),
            ),
            child: Builder(
              builder: (BuildContext context) {
                return GestureDetector(
                  onPanUpdate: (details) {
                    RenderBox renderBox =
                        context.findRenderObject()! as RenderBox;
                    final Offset offset =
                        renderBox.globalToLocal(details.globalPosition);
                    setState(() {
                      points.add(offset);
                    });
                  },
                  onPanStart: (details) {
                    RenderBox renderBox =
                        context.findRenderObject()! as RenderBox;
                    final Offset offset =
                        renderBox.globalToLocal(details.globalPosition);

                    setState(() {
                      points.add(offset);
                    });
                  },
                  // onPanEnd: (details) {
                  //   setState(() {
                  //     points.add(Offset.zero);
                  //   });
                  // },
                  child: ClipRect(
                    child: CustomPaint(
                      size: const Size(kCanvasSize, kCanvasSize),
                      painter: DrawingPainter(
                        offsetPoints: points,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              // color: Colors.blue,
              alignment: Alignment.center,
              child: const Text('Footer'),
            ),
          ),
        ],
      ),
    );
  }
}
