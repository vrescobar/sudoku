import 'package:flutter/material.dart';

const double ratioDivisor = 4.0;

class Constants {
  static Color brushBlack = Colors.black;
  static Color brushWhite = Colors.white;
  static double borderSize = 2;

  static double imageSize = 200.0 / ratioDivisor;
  static double strokeWidth = 6.0 / ratioDivisor;
  static int mnistImageSize = 20;
  static int mnistCanvas = 28;
  static double minForRecognition = mnistCanvas * 0.35;
  static double cellThinBorderSize = 0.2;
  static double cellThickBorderSize = 2.0;

  static double sudokuSideLength = 454;
  static Duration delayBetweenTraces = const Duration(milliseconds: 200);
}
