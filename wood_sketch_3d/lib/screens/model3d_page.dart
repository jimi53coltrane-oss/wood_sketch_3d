import 'package:flutter/material.dart';

import '../models/wood_piece.dart';
import '../widgets/cube_painter.dart';

class Model3dPage extends StatefulWidget {
  final List<WoodPiece> woods;

  const Model3dPage({super.key, required this.woods});

  @override
  State<Model3dPage> createState() => _Model3dPageState();
}

class _Model3dPageState extends State<Model3dPage> {
  double _scale = 1.0;
  double _rotationX = 0.6;
  double _rotationY = -0.6;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wood Sketch 3D')),
      body: GestureDetector(
        onScaleUpdate: (details) {
          setState(() {
            _scale = (_scale * details.scale).clamp(0.5, 4.0);
            _rotationX += details.focalPointDelta.dy * 0.01;
            _rotationY += details.focalPointDelta.dx * 0.01;
          });
        },
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          boundaryMargin: const EdgeInsets.all(500),
          child: SizedBox.expand(
            child: CustomPaint(
              painter: CubePainter(
                woods: widget.woods,
                scale: _scale,
                rotationX: _rotationX,
                rotationY: _rotationY,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}
