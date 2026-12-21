import 'package:flutter/material.dart';

import '../models/wood_piece.dart';
import '../dialogs/add_wood_dialog.dart';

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
      appBar: AppBar(title: const Text("Wood Sketch 3D")),
      floatingActionButton: FloatingActionButton(
        onPressed: addWood,
        child: const Icon(Icons.add),
      ),
      body: woods.isEmpty
          ? const Center(
              child: Text(
                "右下の＋ボタンから木材を追加しましょう",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: woods.length,
              itemBuilder: (context, index) {
                final wood = woods[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.square_outlined),
                    title: Text(
                      "${wood.length} × ${wood.width} × ${wood.thickness} mm",
                    ),
                  ),
                );
              },
            ),
    );
  }
}
