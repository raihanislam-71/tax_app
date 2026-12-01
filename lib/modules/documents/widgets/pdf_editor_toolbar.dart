import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class PdfEditorToolbar extends StatelessWidget {
  const PdfEditorToolbar({
    super.key,
    required this.activeTool,
    required this.palette,
    required this.selectedColor,
    required this.opacity,
    required this.strokeWidth,
    required this.onColorSelect,
    required this.onOpacityChanged,
    required this.onWidthChanged,
    required this.onToolTap,
  });

  final String activeTool;
  final List<Color> palette;
  final Color selectedColor;
  final double opacity;
  final double strokeWidth;
  final ValueChanged<Color> onColorSelect;
  final ValueChanged<double> onOpacityChanged;
  final ValueChanged<double> onWidthChanged;
  final ValueChanged<String> onToolTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (activeTool == 'Highlight')
          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final c in palette)
                      GestureDetector(
                        onTap: () => onColorSelect(c),
                        child: Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selectedColor == c ? AppColors.ink : AppColors.border,
                              width: selectedColor == c ? 2.5 : 1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Row(
                  children: [
                    const Text('Shade', style: TextStyle(fontSize: 11, color: AppColors.grey)),
                    Expanded(
                      child: Slider(
                        value: opacity,
                        min: 0.15,
                        max: 0.75,
                        activeColor: selectedColor,
                        onChanged: onOpacityChanged,
                      ),
                    ),
                    const Text('Size', style: TextStyle(fontSize: 11, color: AppColors.grey)),
                    Expanded(
                      child: Slider(
                        value: strokeWidth,
                        min: 6.0,
                        max: 28.0,
                        activeColor: AppColors.ink,
                        onChanged: onWidthChanged,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        Container(
          margin: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _toolItem(Icons.text_fields, 'Text', activeTool == 'Text'),
              _toolItem(Icons.highlight, 'Highlight', activeTool == 'Highlight'),
              _toolItem(Icons.edit_outlined, 'Sign', activeTool == 'Sign'),
              _toolItem(Icons.refresh, 'Undo', false),
              _toolItem(Icons.share_outlined, 'Share', false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolItem(IconData icon, String label, bool active) => InkWell(
        onTap: () => onToolTap(label),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: active ? AppColors.cyan : const Color(0xFFF3F6F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: active ? AppColors.white : AppColors.ink),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColors.cyan : AppColors.grey,
              ),
            ),
          ],
        ),
      );
}
