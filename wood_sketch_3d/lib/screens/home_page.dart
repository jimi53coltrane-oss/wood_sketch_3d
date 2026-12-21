import 'dart:math';

import 'package:flutter/material.dart';

import '../dialogs/add_wood_dialog.dart';
import '../models/wood_piece.dart';
import '../widgets/canvas_2d.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<WoodPiece> woods = [];

  Future<void> addWood() async {
    final WoodPiece? wood = await showDialog<WoodPiece>(
      context: context,
      builder: (context) => const AddWoodDialog(),
    );

    if (wood != null) {
      setState(() {
        woods.add(wood);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Wood Sketch 3D"),
        actions: [
          IconButton(
            icon: const Icon(Icons.rotate_right),
            onPressed: () {
              if (woods.isEmpty) return;

              setState(() {
                woods.last.angle += pi / 2;
              });
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addWood,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Expanded(flex: 2, child: Canvas2D(woods: woods)),
          const Divider(),
          Expanded(
            flex: 3,
            child: woods.isEmpty
                ? const Center(child: Text("右下の＋ボタンから木材を追加しましょう"))
                : ListView.builder(
                    itemCount: woods.length,
                    itemBuilder: (context, index) {
                      final wood = woods[index];

                      return ListTile(
                        leading: const Icon(Icons.square_outlined),
                        title: Text(
                          "${wood.length} × ${wood.width} × ${wood.thickness} mm",
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
