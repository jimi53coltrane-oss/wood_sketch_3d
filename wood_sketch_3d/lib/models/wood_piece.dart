import 'package:flutter/material.dart';

class WoodPiece {
  double length;
  double width;
  double thickness;

  double x;
  double y;
  double z;

  // 回転角度（ラジアン）
  double angle;

  WoodPiece({
    required this.length,
    required this.width,
    required this.thickness,
    required Offset position,
    this.z = 0,
    this.angle = 0,
  }) : x = position.dx,
       y = position.dy;

  WoodPiece copyWith({
    double? length,
    double? width,
    double? thickness,
    Offset? position,
    double? z,
    double? angle,
  }) {
    return WoodPiece(
      length: length ?? this.length,
      width: width ?? this.width,
      thickness: thickness ?? this.thickness,
      position: position ?? Offset(x, y),
      z: z ?? this.z,
      angle: angle ?? this.angle,
    );
  }
}
