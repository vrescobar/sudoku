import 'package:flutter/material.dart';

const bool _kIsAntiAlias = true;
const double ratioDivisor = 4.0;

class Constants {
  static Color brushBlack = Colors.black;
  static Color brushWhite = Colors.white;
  static double canvasSize = 200.0 / ratioDivisor;
  static double borderSize = 2;

  static double imageSize = 200.0 / ratioDivisor;
  static int mnistImageSize = 28;

  static double strokeWidth = 12.0 / ratioDivisor;
}

final Paint kDrawingPaint = Paint()
  ..strokeCap = StrokeCap.square
  ..isAntiAlias = _kIsAntiAlias
  ..color = Constants.brushBlack
  ..strokeWidth = Constants.strokeWidth;

final Paint kWhitePaint = Paint()
  ..strokeCap = StrokeCap.square
  ..isAntiAlias = _kIsAntiAlias
  ..color = Constants.brushWhite
  ..strokeWidth = Constants.strokeWidth;

final Paint drawingPaint = Paint()
  ..strokeCap = StrokeCap.square
  ..isAntiAlias = _kIsAntiAlias
  ..color = Constants.brushBlack
  ..strokeWidth = Constants.strokeWidth;
