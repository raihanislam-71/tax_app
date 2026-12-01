import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import 'a4_form_sheet.dart';

class SignaturePadDialog extends StatefulWidget {
  const SignaturePadDialog({super.key, required this.initialStrokes});

  final List<List<Offset>> initialStrokes;

  @override
  State<SignaturePadDialog> createState() => _SignaturePadDialogState();
}

class _SignaturePadDialogState extends State<SignaturePadDialog> {
  late List<List<Offset>> _strokes;
  Size _canvasSize = const Size(280, 160);

  @override
  void initState() {
    super.initState();
    _strokes = widget.initialStrokes.map((s) => List<Offset>.from(s)).toList();
  }

  Offset _normalize(Offset local) {
    final dx = (local.dx / _canvasSize.width).clamp(0.0, 1.0);
    final dy = (local.dy / _canvasSize.height).clamp(0.0, 1.0);
    return Offset(dx, dy);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Draw Your Signature',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink),
            ),
            const SizedBox(height: 4),
            const Text(
              'Sign inside the box below using your finger or mouse.',
              style: TextStyle(fontSize: 12, color: AppColors.grey),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                _canvasSize = Size(constraints.maxWidth, 160);
                return Container(
                  width: double.infinity,
                  height: 160,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  child: GestureDetector(
                    onPanStart: (d) => setState(() => _strokes.add([_normalize(d.localPosition)])),
                    onPanUpdate: (d) {
                      if (_strokes.isEmpty) return;
                      setState(() => _strokes.last.add(_normalize(d.localPosition)));
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CustomPaint(
                        painter: SignatureStrokesPainter(_strokes),
                        size: _canvasSize,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() => _strokes.clear()),
                  child: const Text('Clear', style: TextStyle(color: AppColors.error)),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => Get.back(result: _strokes),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                  child: const Text('Add Signature'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
