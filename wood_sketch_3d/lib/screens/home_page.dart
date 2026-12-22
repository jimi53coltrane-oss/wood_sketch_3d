import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dialogs/add_wood_dialog.dart';
import '../dialogs/cut_wood_dialog.dart';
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

  void rotateSelectedWood() {
    if (selectedIndex == null) return;

    setState(() {
      woods[selectedIndex!].angle += pi / 2;
    });
  }

  void deleteSelectedWood() {
    if (selectedIndex == null) return;

    setState(() {
      woods.removeAt(selectedIndex!);
      selectedIndex = null;
    });
  }

  Future<void> cutSelectedWood() async {
    if (selectedIndex == null) return;

    final wood = woods[selectedIndex!];
    final maxCut = wood.length.toInt();

    if (maxCut < 100) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('短すぎる材料は切断できません。')));
      return;
    }

    final int? cutPosition = await showDialog<int>(
      context: context,
      builder: (context) => CutWoodDialog(maxLength: maxCut),
    );

    if (cutPosition == null) return;
    if (cutPosition <= 0 || cutPosition >= maxCut) return;

    final firstLength = cutPosition.toDouble();
    final secondLength = (maxCut - cutPosition).toDouble();

    if (firstLength < 50 || secondLength < 50) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('切断後は両方とも50mm以上にしてください。')));
      return;
    }

    final baseX = wood.x;
    final baseY = wood.y;
    final width = wood.width;
    final thickness = wood.thickness;
    final angle = wood.angle;

    const gap = 15.0;
    final isHorizontal = wood.length >= wood.width;

    final wood1 = WoodPiece(
      length: firstLength,
      width: width,
      thickness: thickness,
      position: Offset(baseX, baseY),
      angle: angle,
    );

    final offset = isHorizontal
        ? Offset((firstLength / 3) + gap, 0)
        : Offset(0, (firstLength / 3) + gap);

    final wood2 = WoodPiece(
      length: secondLength,
      width: width,
      thickness: thickness,
      position: Offset(baseX + offset.dx, baseY + offset.dy),
      angle: angle,
    );

    setState(() {
      woods.removeAt(selectedIndex!);
      woods.add(wood1);
      woods.add(wood2);
      selectedIndex = woods.length - 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.delete) {
          deleteSelectedWood();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Wood Sketch 3D"),
          actions: [
            IconButton(
              icon: const Icon(Icons.handyman),
              tooltip: "切断",
              onPressed: selectedIndex == null ? null : cutSelectedWood,
            ),
            IconButton(
              icon: const Icon(Icons.rotate_right),
              tooltip: "90°回転",
              onPressed: selectedIndex == null ? null : rotateSelectedWood,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: "削除",
              onPressed: selectedIndex == null ? null : deleteSelectedWood,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: addWood,
          child: const Icon(Icons.add),
        ),
        body: Column(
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
                          selected: index == selectedIndex,
                          leading: Icon(
                            Icons.square_outlined,
                            color: index == selectedIndex
                                ? Colors.blue
                                : Colors.black54,
                          ),
                          title: Text(
                            "${wood.length} × ${wood.width} × ${wood.thickness} mm",
                          ),
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                            });
                          },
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
