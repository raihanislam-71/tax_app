import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/editable_form_data.dart';

class A4FormSheet extends StatelessWidget {
  const A4FormSheet({
    super.key,
    required this.data,
    this.isTextEditable = false,
    this.isHighlightMode = false,
    this.titleController,
    this.yearController,
    this.subtitleController,
    this.labelControllers,
    this.valueControllers,
    this.onFieldChanged,
    this.onHighlightStart,
    this.onHighlightUpdate,
    this.onSignatureTap,
  });

  final EditableFormData data;
  final bool isTextEditable;
  final bool isHighlightMode;
  final TextEditingController? titleController;
  final TextEditingController? yearController;
  final TextEditingController? subtitleController;
  final List<TextEditingController>? labelControllers;
  final List<TextEditingController>? valueControllers;
  final VoidCallback? onFieldChanged;
  final ValueChanged<Offset>? onHighlightStart;
  final ValueChanged<Offset>? onHighlightUpdate;
  final VoidCallback? onSignatureTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1 / 1.414,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          Offset normalize(Offset pos) => Offset(
                (pos.dx / size.width).clamp(0.0, 1.0),
                (pos.dy / size.height).clamp(0.0, 1.0),
              );

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [BoxShadow(color: Color(0x140A2540), blurRadius: 16, offset: Offset(0, 6))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: _inlineText(data.title, titleController, const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.ink))),
                            const SizedBox(width: 8),
                            SizedBox(width: 52, child: _inlineText(data.year, yearController, const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink), align: TextAlign.right)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        _inlineText(data.subtitle, subtitleController, const TextStyle(fontSize: 10.5, color: AppColors.ink)),
                        const Divider(height: 18, color: AppColors.border),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0; i < data.lines.length; i++) ...[
                                  if (i == 2) const Divider(height: 18, color: AppColors.border),
                                  _buildLine(i, data.lines[i]),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: onSignatureTap,
                            borderRadius: BorderRadius.circular(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (data.signatureStrokes.isNotEmpty)
                                  SizedBox(
                                    width: 160,
                                    height: 50,
                                    child: CustomPaint(painter: SignatureStrokesPainter(data.signatureStrokes, alignRight: true)),
                                  )
                                else
                                  Text(data.textSignature, style: const TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, fontSize: 14, color: AppColors.cyan)),
                                const Text('Signature', style: TextStyle(fontSize: 9.5, color: AppColors.grey)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: HighlightStrokesPainter(data.highlightStrokes)))),
                  if (isHighlightMode)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onPanStart: (d) => onHighlightStart?.call(normalize(d.localPosition)),
                        onPanUpdate: (d) => onHighlightUpdate?.call(normalize(d.localPosition)),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _inlineText(String text, TextEditingController? ctrl, TextStyle style, {TextAlign align = TextAlign.left}) {
    if (isTextEditable && ctrl != null) {
      return TextField(
        controller: ctrl,
        textAlign: align,
        maxLines: null,
        onChanged: (_) => onFieldChanged?.call(),
        decoration: const InputDecoration.collapsed(hintText: ''),
        style: style,
      );
    }
    return Text(text, textAlign: align, style: style);
  }

  Widget _buildLine(int i, FormLineItem item) {
    final lCtrl = labelControllers != null && i < labelControllers!.length ? labelControllers![i] : null;
    final vCtrl = valueControllers != null && i < valueControllers!.length ? valueControllers![i] : null;
    if (item.isHeaderField) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _inlineText(item.label, lCtrl, const TextStyle(fontSize: 8.5, color: AppColors.grey)),
            _inlineText(item.value, vCtrl, const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: _inlineText(item.label, lCtrl, const TextStyle(fontSize: 10.5, color: AppColors.grey))),
          const SizedBox(width: 8),
          SizedBox(
            width: 96,
            child: _inlineText(item.value, vCtrl, TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: item.valueColor ?? AppColors.ink), align: TextAlign.right),
          ),
        ],
      ),
    );
  }
}

class HighlightStrokesPainter extends CustomPainter {
  const HighlightStrokesPainter(this.strokes);
  final List<HighlightStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      if (s.points.isEmpty) continue;
      final paint = Paint()
        ..color = s.color.withValues(alpha: s.opacity)
        ..strokeWidth = s.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(s.points.first.dx * size.width, s.points.first.dy * size.height);
      for (int i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].dx * size.width, s.points[i].dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant HighlightStrokesPainter oldDelegate) => true;
}

class SignatureStrokesPainter extends CustomPainter {
  const SignatureStrokesPainter(this.strokes, {this.color = AppColors.ink, this.alignRight = false});
  final List<List<Offset>> strokes;
  final Color color;
  final bool alignRight;

  @override
  void paint(Canvas canvas, Size size) {
    double shiftX = 0;
    if (alignRight) {
      double maxX = 0;
      for (final s in strokes) {
        for (final p in s) {
          maxX = math.max(maxX, p.dx);
        }
      }
      if (maxX > 0) shiftX = (1.0 - maxX) * size.width;
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx * size.width + shiftX, stroke.first.dy * size.height);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx * size.width + shiftX, stroke[i].dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SignatureStrokesPainter oldDelegate) => true;
}
