import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

  int? selectedIndex;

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

      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.delete) {
            if (selectedIndex != null) {
              setState(() {
                woods.removeAt(selectedIndex!);
                selectedIndex = null;
              });
            }
            return KeyEventResult.handled;
          }

          return KeyEventResult.ignored;
        },

        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Canvas2D(
                woods: woods,
                selectedIndex: selectedIndex,
                onSelected: (index) {
                  setState(() {
                    selectedIndex = index;
                  });
                },
              ),
            ),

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
                          selected: selectedIndex == index,

                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                            });
                          },

                          leading: Icon(
                            Icons.square_outlined,
                            color: selectedIndex == index
                                ? Colors.blue
                                : Colors.black54,
                          ),

                          title: Text(
                            "${wood.length} × ${wood.width} × ${wood.thickness} mm",
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
