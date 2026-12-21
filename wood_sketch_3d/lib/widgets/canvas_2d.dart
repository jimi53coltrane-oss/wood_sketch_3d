import 'dart:math';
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
  static const double canvasSize = 3000;
  static const double snapDistance = 12;

  bool movingWood = false;

  int? _findWood(Offset point) {
    for (int i = widget.woods.length - 1; i >= 0; i--) {
      final wood = widget.woods[i];
      final rect = _woodRect(wood);

      if (rect.contains(point)) {
        return i;
      }
    }
    return null;
  }

  Rect _woodRect(WoodPiece wood) {
    final width = wood.length / 3;
    final height = wood.width / 3;
    return Rect.fromLTWH(wood.x, wood.y, width, height);
  }

  void _snapToGrid(WoodPiece wood) {
    wood.x = (wood.x / gridSize).round() * gridSize;
    wood.y = (wood.y / gridSize).round() * gridSize;
  }

  void _snapToOtherWoods(WoodPiece wood) {
    final woodRect = _woodRect(wood);

    for (final other in widget.woods) {
      if (identical(other, wood)) continue;

      final otherRect = _woodRect(other);

      final dxLeft = (woodRect.left - otherRect.right).abs();
      final dxRight = (woodRect.right - otherRect.left).abs();
      final dyTop = (woodRect.top - otherRect.bottom).abs();
      final dyBottom = (woodRect.bottom - otherRect.top).abs();

      if (dxLeft < snapDistance && _verticalOverlap(woodRect, otherRect)) {
        wood.x = otherRect.right;
      } else if (dxRight < snapDistance && _verticalOverlap(woodRect, otherRect)) {
        wood.x = otherRect.left - woodRect.width;
      } else if (dyTop < snapDistance && _horizontalOverlap(woodRect, otherRect)) {
        wood.y = otherRect.bottom;
      } else if (dyBottom < snapDistance && _horizontalOverlap(woodRect, otherRect)) {
        wood.y = otherRect.top - woodRect.height;
      }
    }
  }

  bool _verticalOverlap(Rect a, Rect b) {
    return a.bottom > b.top && a.top < b.bottom;
  }

  bool _horizontalOverlap(Rect a, Rect b) {
    return a.right > b.left && a.left < b.right;
  }

  void _selectAndMaybeStartMove(Offset localPosition) {
    final index = _findWood(localPosition);
    widget.onSelected(index);
    movingWood = index != null;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) {
        _selectAndMaybeStartMove(details.localPosition);
      },
      onPanStart: (details) {
        _selectAndMaybeStartMove(details.localPosition);
      },
      onPanUpdate: (details) {
        final index = widget.selectedIndex;
        if (index == null) return;

        final wood = widget.woods[index];

        setState(() {
          wood.x += details.delta.dx;
          wood.y += details.delta.dy;
        });
      },
      onPanEnd: (_) {
        final index = widget.selectedIndex;
        if (index == null) {
          movingWood = false;
          if (mounted) setState(() {});
          return;
        }

        final wood = widget.woods[index];

        setState(() {
          _snapToGrid(wood);
          _snapToOtherWoods(wood);
        });

        movingWood = false;
        if (mounted) setState(() {});
      },
      child: InteractiveViewer(
        panEnabled: !movingWood,
        minScale: 0.5,
        maxScale: 4.0,
        boundaryMargin: const EdgeInsets.all(1000),
        child: SizedBox(
          width: canvasSize,
          height: canvasSize,
          child: Stack(
            children: [
              CustomPaint(
                size: const Size(canvasSize, canvasSize),
                painter: GridPainter(),
              ),
              ...List.generate(widget.woods.length, (index) {
                final wood = widget.woods[index];
                final width = wood.length / 3;
                final height = wood.width / 3;
                final selected = index == widget.selectedIndex;

                return Positioned(
                  left: wood.x,
                  top: wood.y,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      widget.onSelected(index);
                      if (mounted) setState(() {});
                    },
                    onPanStart: (_) {
                      widget.onSelected(index);
                      movingWood = true;
                      if (mounted) setState(() {});
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        wood.x += details.delta.dx;
                        wood.y += details.delta.dy;
                      });
                    },
                    onPanEnd: (_) {
                      setState(() {
                        _snapToGrid(wood);
                        _snapToOtherWoods(wood);
                      });
                      movingWood = false;
                      if (mounted) setState(() {});
                    },
                    child: Transform.rotate(
                      angle: wood.angle,
                      alignment: Alignment.center,
                      child: Container(
                        width: width,
                        height: height,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xffC89B6D),
                          border: Border.all(
                            color: selected ? Colors.blue : Colors.brown,
                            width: selected ? 3 : 1,
                          ),
                        ),
                        child: Text(
                          wood.length.toInt().toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}