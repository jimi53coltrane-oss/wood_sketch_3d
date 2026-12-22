import 'package:flutter/material.dart';

import '../models/wood_piece.dart';

class ProjectionPage extends StatelessWidget {
  final List<WoodPiece> woods;

  const ProjectionPage({super.key, required this.woods});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wood Sketch 3D')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: _ProjectionPanel(
                  title: '上面図',
                  children: woods
                      .map(
                        (wood) => _TopViewWood(
                          x: wood.x,
                          y: wood.y,
                          length: wood.length,
                          width: wood.width,
                          angle: wood.angle,
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                flex: 1,
                child: Row(
                  children: [
                    Expanded(
                      child: _ProjectionPanel(
                        title: '正面図',
                        children: woods
                            .map(
                              (wood) => _FrontViewWood(
                                x: wood.x,
                                length: wood.length,
                                thickness: wood.thickness,
                                angle: wood.angle,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProjectionPanel(
                        title: '側面図',
                        children: woods
                            .map(
                              (wood) => _SideViewWood(
                                y: wood.y,
                                width: wood.width,
                                thickness: wood.thickness,
                                angle: wood.angle,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectionPanel extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ProjectionPanel({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black12)),
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ClipRect(
              child: CustomPaint(
                painter: _ProjectionGridPainter(),
                child: Stack(children: children),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectionGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    const grid = 25.0;

    for (double x = 0; x <= size.width; x += grid) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += grid) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopViewWood extends StatelessWidget {
  final double x;
  final double y;
  final double length;
  final double width;
  final double angle;

  const _TopViewWood({
    required this.x,
    required this.y,
    required this.length,
    required this.width,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    final isRotated = angle % (3.1415926535) != 0;

    final w = isRotated ? width / 3 : length / 3;
    final h = isRotated ? length / 3 : width / 3;

    return Positioned(
      left: x * 0.8,
      top: y * 0.8,
      child: Container(
        width: w * 0.8,
        height: h * 0.8,
        decoration: BoxDecoration(
          color: const Color(0xffC89B6D),
          border: Border.all(color: Colors.brown),
        ),
      ),
    );
  }
}

class _FrontViewWood extends StatelessWidget {
  final double x;
  final double length;
  final double thickness;
  final double angle;

  const _FrontViewWood({
    required this.x,
    required this.length,
    required this.thickness,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    final isRotated = angle % (3.1415926535) != 0;
    final w = isRotated ? thickness / 3 : length / 3;
    final h = isRotated ? length / 3 : thickness / 3;

    return Positioned(
      left: x * 0.8,
      top: 20,
      child: Container(
        width: w * 0.8,
        height: h * 0.8,
        decoration: BoxDecoration(
          color: const Color(0xffC89B6D),
          border: Border.all(color: Colors.brown),
        ),
      ),
    );
  }
}

class _SideViewWood extends StatelessWidget {
  final double y;
  final double width;
  final double thickness;
  final double angle;

  const _SideViewWood({
    required this.y,
    required this.width,
    required this.thickness,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    final isRotated = angle % (3.1415926535) != 0;
    final w = isRotated ? thickness / 3 : width / 3;
    final h = isRotated ? width / 3 : thickness / 3;

    return Positioned(
      left: y * 0.8,
      top: 20,
      child: Container(
        width: w * 0.8,
        height: h * 0.8,
        decoration: BoxDecoration(
          color: const Color(0xffC89B6D),
          border: Border.all(color: Colors.brown),
        ),
      ),
    );
  }
}
