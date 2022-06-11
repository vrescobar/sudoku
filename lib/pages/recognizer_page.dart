import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/constants.dart';
import 'package:sudoku/models/canvas_state.dart';
import 'package:sudoku/widgets/drawing_painter.dart';

class RecognizerPage extends StatelessWidget {
  const RecognizerPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var canvas = Provider.of<CanvasState>(context);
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
              // color: Colors.red,
              alignment: Alignment.center,
              child: const Text('Write a Number to test the performance'),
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
                    canvas.addPoint(offset);
                  },
                  onPanStart: (details) {
                    RenderBox renderBox =
                        context.findRenderObject()! as RenderBox;
                    final Offset offset =
                        renderBox.globalToLocal(details.globalPosition);
                    canvas.addPoint(offset);
                  },
                  onPanEnd: (details) {
                    canvas.endAddingElements();
                  },
                  child: ClipRect(
                    child: CustomPaint(
                      size: Size(Constants.canvasSize, Constants.canvasSize),
                      painter: DrawingPainter(
                        offsetPoints: canvas.points,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const CharBarPrediction(),
        ],
      ),
    );
  }
}

class CharBarPrediction extends StatelessWidget {
  const CharBarPrediction({Key? key}) : super(key: key);
  static Color barBackgroundColor = Colors.transparent;
  static double kChartBarWidth = 22;

  @override
  Widget build(BuildContext context) {
    var canvas = Provider.of<CanvasState>(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
        child: BarChart(
          swapAnimationDuration: const Duration(milliseconds: 250),
          swapAnimationCurve: Curves.linear,
          BarChartData(
            titlesData: FlTitlesData(
              show: true,
              topTitles: AxisTitles(
                  axisNameSize: 24,
                  axisNameWidget: const Text("Recognized number")),
              rightTitles: AxisTitles(),
              leftTitles: AxisTitles(),
            ),
            borderData: FlBorderData(
              show: false,
            ),
            barGroups: buildBarChartInfo(canvas.predictions, context: context),
            // read about it in the below section
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> buildBarChartInfo(List<dynamic> recognitions,
      {required BuildContext context}) {
    List<dynamic> recs =
        List.generate(10, (index) => {"index": index, "confidence": 0.0});

    if (recognitions.isNotEmpty) {
      for (dynamic rec in recognitions) {
        var idx = rec["index"];
        recs[idx]["confidence"] = rec["confidence"];
      }
    }

    // For each one of our predictions, attach the probability
    // to the right index
    return recs.map((recognition) {
      final idx = recognition["index"] as int;
      final confidence = recognition["confidence"] as double;

      return BarChartGroupData(
        x: idx,
        barRods: [
          BarChartRodData(
            toY: confidence,
            color: Theme.of(context).colorScheme.primary,
            width: kChartBarWidth,
            backDrawRodData: BackgroundBarChartRodData(
              toY: 1,
              show: true,
              color: barBackgroundColor,
            ),
          ),
        ],
      );
    }).toList();
  }
}
