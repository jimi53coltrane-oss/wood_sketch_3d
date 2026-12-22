import 'package:flutter/material.dart';

enum CutDirection { length, width }

class CutWoodResult {
  final CutDirection direction;
  final double position;

  CutWoodResult({required this.direction, required this.position});
}

class CutWoodDialog extends StatefulWidget {
  final int maxLength;
  final int maxWidth;

  const CutWoodDialog({
    super.key,
    required this.maxLength,
    required this.maxWidth,
  });

  @override
  State<CutWoodDialog> createState() => _CutWoodDialogState();
}

class _CutWoodDialogState extends State<CutWoodDialog> {
  late final TextEditingController _controller;
  CutDirection _direction = CutDirection.length;

  static const double minPiece = 10;

  @override
  void initState() {
    super.initState();
    final initial = _direction == CutDirection.length
        ? (widget.maxLength / 2).round()
        : (widget.maxWidth / 2).round();

    _controller = TextEditingController(text: initial.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _cut() {
    final value = double.tryParse(_controller.text.trim());
    if (value == null) return;

    final maxValue = _direction == CutDirection.length
        ? widget.maxLength.toDouble()
        : widget.maxWidth.toDouble();

    if (value < minPiece || value > maxValue - minPiece) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('切断後は両方とも10mm以上にしてください。')));
      return;
    }

    Navigator.pop(
      context,
      CutWoodResult(direction: _direction, position: value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxValue = _direction == CutDirection.length
        ? widget.maxLength
        : widget.maxWidth;

    return AlertDialog(
      title: const Text('木材を切断'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('切断方向'),
          RadioListTile<CutDirection>(
            title: const Text('長さ方向'),
            value: CutDirection.length,
            groupValue: _direction,
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _direction = value;
                _controller.text = (widget.maxLength / 2).round().toString();
              });
            },
          ),
          RadioListTile<CutDirection>(
            title: const Text('幅方向'),
            value: CutDirection.width,
            groupValue: _direction,
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _direction = value;
                _controller.text = (widget.maxWidth / 2).round().toString();
              });
            },
          ),
          const SizedBox(height: 12),
          Text('0 〜 $maxValue mm の範囲で入力してください'),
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
