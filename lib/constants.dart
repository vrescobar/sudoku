import 'package:flutter/material.dart';

const bool _kIsAntiAlias = true;

class Constants {
  static Color brushBlack = Colors.black;
  static Color brushWhite = Colors.white;
  static double canvasSize = 200.0;
  static double borderSize = 2;

  static double imageSize = 200.0;
  static int mnistImageSize = 28;

  static double strokeWidth = 12.0;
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
