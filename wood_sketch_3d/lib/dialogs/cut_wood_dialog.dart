import 'package:flutter/material.dart';

class CutWoodDialog extends StatefulWidget {
  final int maxLength;

  const CutWoodDialog({super.key, required this.maxLength});

  @override
  State<CutWoodDialog> createState() => _CutWoodDialogState();
}

class _CutWoodDialogState extends State<CutWoodDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: (widget.maxLength ~/ 2).toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _cut() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null) return;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('木材を切断'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('0 〜 ${widget.maxLength} mm の範囲で入力してください'),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '切断位置(mm)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        ElevatedButton(onPressed: _cut, child: const Text('切断')),
      ],
    );
  }
}
