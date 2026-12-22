import 'dart:math';

import 'package:flutter/material.dart';

import '../models/wood_piece.dart';

class CubePainter extends CustomPainter {
  final List<WoodPiece> woods;
  final double scale;
  final double rotationX;
  final double rotationY;

  CubePainter({
    required this.woods,
    required this.scale,
    required this.rotationX,
    required this.rotationY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);

    final projected = <_ProjectedWood>[];

    for (final wood in woods) {
      projected.add(_ProjectedWood.fromWood(wood));
    }

    projected.sort((a, b) => a.depth.compareTo(b.depth));

    for (final wood in projected) {
      _drawWood(canvas, wood);
    }

    canvas.restore();
  }

  void _drawWood(Canvas canvas, _ProjectedWood wood) {
    final front = wood.front;
    final top = wood.top;
    final side = wood.side;

    final frontPaint = Paint()..color = const Color(0xffC89B6D);
    final sidePaint = Paint()..color = const Color(0xffB88656);
    final topPaint = Paint()..color = const Color(0xffD9A671);
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.brown;

    final frontPath = Path()..addPolygon(front, true);
    final topPath = Path()..addPolygon(top, true);
    final sidePath = Path()..addPolygon(side, true);

    canvas.drawPath(topPath, topPaint);
    canvas.drawPath(sidePath, sidePaint);
    canvas.drawPath(frontPath, frontPaint);

    canvas.drawPath(topPath, borderPaint);
    canvas.drawPath(sidePath, borderPaint);
    canvas.drawPath(frontPath, borderPaint);

    final center = _average(front);

    final textPainter = TextPainter(
      text: TextSpan(
        text: wood.length.toInt().toString(),
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  Offset _average(List<Offset> points) {
    final sumX = points.fold<double>(0, (sum, p) => sum + p.dx);
    final sumY = points.fold<double>(0, (sum, p) => sum + p.dy);
    return Offset(sumX / points.length, sumY / points.length);
  }

  @override
  bool shouldRepaint(covariant CubePainter oldDelegate) {
    return oldDelegate.scale != scale ||
        oldDelegate.rotationX != rotationX ||
        oldDelegate.rotationY != rotationY ||
        oldDelegate.woods != woods;
  }
}

class _ProjectedWood {
  final List<Offset> front;
  final List<Offset> top;
  final List<Offset> side;
  final double depth;

  _ProjectedWood({
    required this.front,
    required this.top,
    required this.side,
    required this.depth,
  });

  factory _ProjectedWood.fromWood(WoodPiece wood) {
    const depthOffsetX = 26.0;
    const depthOffsetY = -18.0;

    final w = wood.length / 3;
    final h = wood.thickness / 3;
    final d = wood.width / 3;

    final x = wood.x - 250;
    final y = wood.y - 120;

    final front = <Offset>[
      Offset(x, y),
      Offset(x + w, y),
      Offset(x + w, y + h),
      Offset(x, y + h),
    ];

    final top = <Offset>[
      Offset(x, y),
      Offset(x + depthOffsetX, y + depthOffsetY),
      Offset(x + w + depthOffsetX, y + depthOffsetY),
      Offset(x + w, y),
    ];

    final side = <Offset>[
      Offset(x + w, y),
      Offset(x + w + depthOffsetX, y + depthOffsetY),
      Offset(x + w + depthOffsetX, y + h + depthOffsetY),
      Offset(x + w, y + h),
    ];

    return _ProjectedWood(
      front: front,
      top: top,
      side: side,
      depth: wood.y + wood.x,
    );
  }
}
