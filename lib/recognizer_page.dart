import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sudoku/drawing_painter.dart';

class RecognizerPage extends StatefulWidget {
  const RecognizerPage({Key? key}) : super(key: key);

  @override
  State<RecognizerPage> createState() => _RecognizerPageState();
}

const Color kBarColor = Colors.blue;
const Color kBarBackgroundColor = Colors.transparent;
const double kChartBarWidth = 22;

BarChartGroupData _makeGroupData(int x, double y) {
  return BarChartGroupData(x: x, barRods: [
    BarChartRodData(
      toY: y,
      color: kBarColor,
      width: kChartBarWidth,
      // isRound: true,
      backDrawRodData: BackgroundBarChartRodData(
        show: true,
        toY: 1,
        color: kBarBackgroundColor,
      ),
    ),
  ]);
}

class _RecognizerPageState extends State<RecognizerPage> {
  List<Offset> points = [];
  List<BarChartGroupData> chartItems = [];
  AppBrain brain = AppBrain();
  void _buildBarChartInfo({List recognitions = const []}) {
    // Reset the list
    chartItems = [];

    // Create as many barGroups as outputs our prediction has
    for (var i = 0; i < 10; i++) {
      var barGroup = _makeGroupData(i, 0);
      chartItems.add(barGroup);
    }

    // For each one of our predictions, attach the probability
    // to the right index
    for (var recognition in recognitions) {
      final idx = recognition["index"];
      if (0 <= idx && idx <= 9) {
        final confidence = recognition["confidence"];
        chartItems[idx] = _makeGroupData(idx, confidence);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    brain.loadModel();
    _buildBarChartInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recognizer test")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            points = [];
          });
          _buildBarChartInfo();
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
                  onPanEnd: (details) async {
                    var predictions = await brain.processCanvasPoints(points);
                    setState(() {
                      _buildBarChartInfo(recognitions: predictions);
                    });
                  },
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

                    // bottomTitles: AxisTitles(
                    //     showTitles: true,
                    // textStyle: TextStyle(
                    //     color: Colors.black,
                    //     fontWeight: FontWeight.bold,
                    //     fontSize: 14),
                    //     margin: 6,
                    //     getTitles: (double value) {
                    //       return value.toInt().toString();
                    //     }),
                    // leftTitles: SideTitles(
                    //   showTitles: false,
                    // ),
                  ),
                  borderData: FlBorderData(
                    show: false,
                  ),
                  barGroups: chartItems,
                  // read about it in the below section
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
