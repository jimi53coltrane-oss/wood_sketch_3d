import 'dart:math';
import 'package:flutter/material.dart';

import '../models/wood_piece.dart';

const double gridSize = 25;
const double canvasSize = 3000;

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
  bool movingWood = false;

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

  void _snapToGrid(WoodPiece wood) {
    wood.x = (wood.x / gridSize).round() * gridSize;
    wood.y = (wood.y / gridSize).round() * gridSize;
  }

  void _snapToOtherWoods(WoodPiece wood) {
    const snapDistance = 12.0;

    final woodRect = Rect.fromLTWH(
      wood.x,
      wood.y,
      wood.length / 3,
      wood.width / 3,
    );

    for (final other in widget.woods) {
      if (identical(other, wood)) continue;

      final otherRect = Rect.fromLTWH(
        other.x,
        other.y,
        other.length / 3,
        other.width / 3,
      );

      final alignLeft = (woodRect.left - otherRect.right).abs() < snapDistance;
      final alignRight =
          (woodRect.right - otherRect.left).abs() < snapDistance;
      final alignTop = (woodRect.top - otherRect.bottom).abs() < snapDistance;
      final alignBottom =
          (woodRect.bottom - otherRect.top).abs() < snapDistance;

      final horizontalOverlap =
          woodRect.bottom > otherRect.top && woodRect.top < otherRect.bottom;
      final verticalOverlap =
          woodRect.right > otherRect.left && woodRect.left < otherRect.right;

      if (alignLeft && horizontalOverlap) {
        wood.x = otherRect.right;
      } else if (alignRight && horizontalOverlap) {
        wood.x = otherRect.left - woodRect.width;
      } else if (alignTop && verticalOverlap) {
        wood.y = otherRect.bottom;
      } else if (alignBottom && verticalOverlap) {
        wood.y = otherRect.top - woodRect.height;
      }
    }
  }

  void _startMoveIfHit(Offset localPosition) {
    final index = _findWood(localPosition);
    widget.onSelected(index);
    movingWood = index != null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) {
        _startMoveIfHit(details.localPosition);
      },
      onPanStart: (details) {
        _startMoveIfHit(details.localPosition);
      },
      onPanUpdate: (details) {
        final index = widget.selectedIndex;
        if (index == null) return;

        setState(() {
          widget.woods[index].x += details.delta.dx;
          widget.woods[index].y += details.delta.dy;
        });
      },
      onPanEnd: (_) {
        final index = widget.selectedIndex;
        if (index == null) {
          movingWood = false;
          setState(() {});
          return;
        }

        final wood = widget.woods[index];

        setState(() {
          _snapToGrid(wood);
          _snapToOtherWoods(wood);
        });

        movingWood = false;
        setState(() {});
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
                final selected = index == widget.selectedIndex;

                return Positioned(
                  left: wood.x,
                  top: wood.y,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      widget.onSelected(index);
                      setState(() {});
                    },
                    onPanStart: (_) {
                      widget.onSelected(index);
                      movingWood = true;
                      setState(() {});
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
                      setState(() {});
                    },
                    child: Transform.rotate(
                      angle: wood.angle,
                      alignment: Alignment.center,
                      child: Container(
                        width: wood.length / 3,
                        height: wood.width / 3,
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
