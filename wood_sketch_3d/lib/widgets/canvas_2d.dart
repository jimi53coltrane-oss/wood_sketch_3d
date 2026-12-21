import 'package:flutter/material.dart';

import '../models/wood_piece.dart';

class Canvas2D extends StatefulWidget {
  final List<WoodPiece> woods;

  const Canvas2D({super.key, required this.woods});

  @override
  State<Canvas2D> createState() => _Canvas2DState();
}

class _Canvas2DState extends State<Canvas2D> {
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        for (int i = widget.woods.length - 1; i >= 0; i--) {
          final wood = widget.woods[i];

          if (details.localPosition.dx >= wood.x &&
              details.localPosition.dx <= wood.x + wood.length / 2 &&
              details.localPosition.dy >= wood.y &&
              details.localPosition.dy <= wood.y + wood.width / 2) {
            selectedIndex = i;
            break;
          }
        }
      },
      onPanUpdate: (details) {
        if (selectedIndex == null) return;

        setState(() {
          widget.woods[selectedIndex!].x += details.delta.dx;
          widget.woods[selectedIndex!].y += details.delta.dy;
        });
      },
      onPanEnd: (_) {
        selectedIndex = null;
      },
      child: CustomPaint(
        painter: WoodPainter(widget.woods),
        child: Container(),
      ),
    );
  }
}

class WoodPainter extends CustomPainter {
  final List<WoodPiece> woods;

  WoodPainter(this.woods);

  @override
  void paint(Canvas canvas, Size size) {
    final woodPaint = Paint()..color = Colors.brown.shade300;

    final axisPaint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(size.width / 2, 20),
      Offset(size.width / 2, size.height - 20),
      axisPaint,
    );

    for (final wood in woods) {
      canvas.drawRect(
        Rect.fromLTWH(wood.x, wood.y, wood.length / 2, wood.width / 2),
        woodPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
