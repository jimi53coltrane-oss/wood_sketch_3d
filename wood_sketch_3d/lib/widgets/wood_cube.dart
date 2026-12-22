import 'package:flutter/material.dart' hide Material;
import 'package:flutter_cube/flutter_cube.dart';

import '../models/wood_piece.dart';

class WoodCube extends StatelessWidget {
  final WoodPiece wood;
  final Color color;

  const WoodCube({
    super.key,
    required this.wood,
    this.color = const Color(0xffC89B6D),
  });

  @override
  Widget build(BuildContext context) {
    final width = wood.length / 100.0;
    final height = wood.thickness / 100.0;
    final depth = wood.width / 100.0;

    return Cube(
      onSceneCreated: (Scene scene) {
        final obj = Object(
          scale: Vector3(width, height, depth),
          position: Vector3(0, 0, 0),
          fileName: '',
        )..materials.add(Material(color: color));

        scene.world.add(obj);
        scene.camera.zoom = 10;
      },
    );
  }
}
