import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:sudoku/models/recognizer_canvas.dart';

class CharBarPrediction extends StatelessWidget {
  static Color barBackgroundColor = Colors.transparent;
  static double kChartBarWidth = 22;
  final List<dynamic> predictions;

  const CharBarPrediction({
    Key? key,
    required this.predictions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
            barGroups: buildBarChartInfo(predictions, context: context),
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
