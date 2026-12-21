import 'package:flutter/material.dart';

class WoodPiece {
  double length;
  double width;
  double thickness;

  double x;
  double y;

  // 回転角度（ラジアン）
  double angle;

  WoodPiece({
    required this.length,
    required this.width,
    required this.thickness,
    required Offset position,
    this.angle = 0,
  }) : x = position.dx,
       y = position.dy;
}
