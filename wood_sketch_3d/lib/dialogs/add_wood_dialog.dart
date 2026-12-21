import 'package:flutter/material.dart';

import '../models/wood_piece.dart';

class AddWoodDialog extends StatefulWidget {
  const AddWoodDialog({super.key});

  @override
  State<AddWoodDialog> createState() => _AddWoodDialogState();
}

class _AddWoodDialogState extends State<AddWoodDialog> {
  final lengthController = TextEditingController();
  final widthController = TextEditingController();
  final thicknessController = TextEditingController();

  @override
  void dispose() {
    lengthController.dispose();
    widthController.dispose();
    thicknessController.dispose();
    super.dispose();
  }

  void addWood() {
    final double? length = double.tryParse(lengthController.text);
    final double? width = double.tryParse(widthController.text);
    final double? thickness = double.tryParse(thicknessController.text);

    if (length == null || width == null || thickness == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("すべて数値で入力してください。")));
      return;
    }

    Navigator.pop(
      context,
      WoodPiece(
        length: length,
        width: width,
        thickness: thickness,
        position: const Offset(100, 100),
      ),
    );
  } // ← addWood() を閉じる

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("木材を追加"),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: lengthController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "長さ (mm)"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widthController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "幅 (mm)"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: thicknessController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "厚さ (mm)"),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text("キャンセル"),
        ),
        FilledButton(onPressed: addWood, child: const Text("追加")),
      ],
    );
  }
}
