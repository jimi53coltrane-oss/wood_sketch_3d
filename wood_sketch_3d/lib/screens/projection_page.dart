import 'package:flutter/material.dart';

import '../models/wood_piece.dart';

class ProjectionPage extends StatefulWidget {
  final List<WoodPiece> woods;

  const ProjectionPage({super.key, required this.woods});

  @override
  State<ProjectionPage> createState() => _ProjectionPageState();
}

class _ProjectionPageState extends State<ProjectionPage> {
  int _frontFaceIndex = 0; // 0: length, 1: width, 2: thickness

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wood Sketch 3D'),
        actions: [
          PopupMenuButton<int>(
            tooltip: '正面の面を切り替え',
            onSelected: (value) {
              setState(() {
                _frontFaceIndex = value;
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 0, child: Text('正面：長さ')),
              PopupMenuItem(value: 1, child: Text('正面：幅')),
              PopupMenuItem(value: 2, child: Text('正面：厚み')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: _ProjectionPanel(
                  title: '上面図',
                  child: Stack(
                    children: widget.woods.map((wood) {
                      return _TopViewWood(wood: wood);
                    }).toList(),
                  ),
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
                        child: Stack(
                          children: widget.woods.map((wood) {
                            return _FrontViewWood(
                              wood: wood,
                              frontFaceIndex: _frontFaceIndex,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProjectionPanel(
                        title: '側面図',
                        child: Stack(
                          children: widget.woods.map((wood) {
                            return _SideViewWood(
                              wood: wood,
                              frontFaceIndex: _frontFaceIndex,
                            );
                          }).toList(),
                        ),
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
  final Widget child;

  const _ProjectionPanel({required this.title, required this.child});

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
                child: child,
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
  final WoodPiece wood;

  const _TopViewWood({required this.wood});

  @override
  Widget build(BuildContext context) {
    final isRotated = wood.angle % 3.1415926535 != 0;
    final w = isRotated ? wood.width / 3 : wood.length / 3;
    final h = isRotated ? wood.length / 3 : wood.width / 3;

    return Positioned(
      left: wood.x * 0.8,
      top: wood.y * 0.8,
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
  final WoodPiece wood;
  final int frontFaceIndex;

  const _FrontViewWood({required this.wood, required this.frontFaceIndex});

  @override
  Widget build(BuildContext context) {
    final frontSize = _frontSize(wood);
    final depthSize = _depthSize(wood);

    return Positioned(
      left: wood.x * 0.8,
      top: wood.y * 0.8,
      child: Container(
        width: (frontSize / 3) * 0.8,
        height: (depthSize / 3) * 0.8,
        decoration: BoxDecoration(
          color: const Color(0xffC89B6D),
          border: Border.all(color: Colors.brown),
        ),
      ),
    );
  }

  double _frontSize(WoodPiece wood) {
    switch (frontFaceIndex) {
      case 1:
        return wood.width;
      case 2:
        return wood.thickness;
      case 0:
      default:
        return wood.length;
    }
  }

  double _depthSize(WoodPiece wood) {
    switch (frontFaceIndex) {
      case 1:
        return wood.thickness;
      case 2:
        return wood.length;
      case 0:
      default:
        return wood.thickness;
    }
  }
}

class _SideViewWood extends StatelessWidget {
  final WoodPiece wood;
  final int frontFaceIndex;

  const _SideViewWood({required this.wood, required this.frontFaceIndex});

  @override
  Widget build(BuildContext context) {
    final sideSize = _sideSize(wood);
    final depthSize = _depthSize(wood);

    return Positioned(
      left: wood.y * 0.8,
      top: wood.x * 0.8,
      child: Container(
        width: (sideSize / 3) * 0.8,
        height: (depthSize / 3) * 0.8,
        decoration: BoxDecoration(
          color: const Color(0xffC89B6D),
          border: Border.all(color: Colors.brown),
        ),
      ),
    );
  }

  double _sideSize(WoodPiece wood) {
    switch (frontFaceIndex) {
      case 1:
        return wood.length;
      case 2:
        return wood.width;
      case 0:
      default:
        return wood.width;
    }
  }

  double _depthSize(WoodPiece wood) {
    switch (frontFaceIndex) {
      case 1:
        return wood.thickness;
      case 2:
        return wood.length;
      case 0:
      default:
        return wood.thickness;
    }
  }
}
