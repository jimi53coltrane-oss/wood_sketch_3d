import 'package:flutter/material.dart';

import '../models/wood_piece.dart';

const double gridSize = 25;

class Canvas2D extends StatefulWidget {
  final List<WoodPiece> woods;
  final int? selectedIndex;
  final ValueChanged<int?> onSelected;

  const Canvas2D({
    super.key,
    required this.woods,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  State<Canvas2D> createState() => _Canvas2DState();
}

class _Canvas2DState extends State<Canvas2D> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        widget.onSelected(_findWood(details.localPosition));
      },

      onPanStart: (details) {
        widget.onSelected(_findWood(details.localPosition));
      },

      onPanUpdate: (details) {
        if (widget.selectedIndex == null) return;

        setState(() {
          widget.woods[widget.selectedIndex!].x += details.delta.dx;
          widget.woods[widget.selectedIndex!].y += details.delta.dy;
        });
      },

      onPanEnd: (_) {
        if (widget.selectedIndex == null) return;

        final wood = widget.woods[widget.selectedIndex!];

        setState(() {
          wood.x = (wood.x / gridSize).round() * gridSize;
          wood.y = (wood.y / gridSize).round() * gridSize;
        });
      },

      child: InteractiveViewer(
  minScale: 0.5,
  maxScale: 4.0,
  boundaryMargin: const EdgeInsets.all(1000),
  child: Container(
    color: Colors.grey.shade100,
    child: CustomPaint(
      painter: WoodPainter(
        woods: widget.woods,
        selectedIndex: widget.selectedIndex,
      ),
      child: const SizedBox.expand(),
    ),
  ),
),
          

    );
  }

  int? _findWood(Offset point) {
    for (int i = widget.woods.length - 1; i >= 0; i--) {
      final wood = widget.woods[i];

      final rect = Rect.fromLTWH(
        wood.x,
        wood.y,
        wood.length / 3,
        wood.width / 3,
      );

      if (rect.contains(point)) {
        return i;
      }
    }

    return null;
  }
}

class WoodPainter extends CustomPainter {
  final List<WoodPiece> woods;
  final int? selectedIndex;

  WoodPainter({required this.woods, required this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);

    for (int i = 0; i < woods.length; i++) {
      final wood = woods[i];

      final width = wood.length / 3;
      final height = wood.width / 3;

      canvas.save();

      // 木材の中心へ移動
      canvas.translate(wood.x + width / 2, wood.y + height / 2);

      // 回転
      canvas.rotate(wood.angle);

      // 中心基準の四角形
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: width,
        height: height,
      );

      final fillPaint = Paint()..color = const Color(0xffC89B6D);

      canvas.drawRect(rect, fillPaint);

      final borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (i == selectedIndex) ? 3 : 1
        ..color = (i == selectedIndex) ? Colors.blue : Colors.brown;

      canvas.drawRect(rect, borderPaint);
      final textPainter = TextPainter(
        text: TextSpan(
          text: "${wood.length.toInt()}",
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );

      canvas.restore();
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    const grid = gridSize;

    for (double x = 0; x < size.width; x += grid) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += grid) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant WoodPainter oldDelegate) {
    return true;
  }
}
