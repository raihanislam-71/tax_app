import 'package:flutter/material.dart';

class HighlightStroke {
  HighlightStroke({
    required this.points,
    required this.color,
    required this.opacity,
    required this.strokeWidth,
  });

  final List<Offset> points;
  final Color color;
  final double opacity;
  final double strokeWidth;

  HighlightStroke clone() => HighlightStroke(
        points: List<Offset>.from(points),
        color: color,
        opacity: opacity,
        strokeWidth: strokeWidth,
      );

  Map<String, dynamic> toJson() => {
        'points': points.map((p) => {'dx': p.dx, 'dy': p.dy}).toList(),
        'color': color.toARGB32(),
        'opacity': opacity,
        'strokeWidth': strokeWidth,
      };

  factory HighlightStroke.fromJson(Map<String, dynamic> json) {
    final pts = (json['points'] as List? ?? [])
        .whereType<Map>()
        .map((m) => Offset(
              (m['dx'] as num?)?.toDouble() ?? 0,
              (m['dy'] as num?)?.toDouble() ?? 0,
            ))
        .toList();
    return HighlightStroke(
      points: pts,
      color: Color((json['color'] as num?)?.toInt() ?? 0xFFFFEB3B),
      opacity: (json['opacity'] as num?)?.toDouble() ?? 0.38,
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 14.0,
    );
  }
}

class FormLineItem {
  const FormLineItem({
    required this.label,
    required this.value,
    this.isHeaderField = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isHeaderField;
  final Color? valueColor;

  FormLineItem copyWith({String? label, String? value}) => FormLineItem(
        label: label ?? this.label,
        value: value ?? this.value,
        isHeaderField: isHeaderField,
        valueColor: valueColor,
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
        'isHeaderField': isHeaderField,
        if (valueColor != null) 'valueColor': valueColor!.toARGB32(),
      };

  factory FormLineItem.fromJson(Map<String, dynamic> json) => FormLineItem(
        label: (json['label'] ?? '').toString(),
        value: (json['value'] ?? '').toString(),
        isHeaderField: json['isHeaderField'] == true,
        valueColor: json['valueColor'] != null
            ? Color((json['valueColor'] as num).toInt())
            : null,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FormLineItem &&
          label == other.label &&
          value == other.value &&
          isHeaderField == other.isHeaderField;

  @override
  int get hashCode => Object.hash(label, value, isHeaderField);
}

class EditableFormData {
  EditableFormData({
    required this.title,
    required this.year,
    required this.subtitle,
    required this.lines,
    List<HighlightStroke>? highlightStrokes,
    List<List<Offset>>? signatureStrokes,
    this.textSignature = 'John Doe',
  })  : highlightStrokes = highlightStrokes ?? [],
        signatureStrokes = signatureStrokes ?? [];

  String title;
  String year;
  String subtitle;
  List<FormLineItem> lines;
  List<HighlightStroke> highlightStrokes;
  List<List<Offset>> signatureStrokes;
  String textSignature;

  EditableFormData clone() => EditableFormData(
        title: title,
        year: year,
        subtitle: subtitle,
        lines: List<FormLineItem>.from(lines),
        highlightStrokes: highlightStrokes.map((s) => s.clone()).toList(),
        signatureStrokes: signatureStrokes
            .map((stroke) => List<Offset>.from(stroke))
            .toList(),
        textSignature: textSignature,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'year': year,
        'subtitle': subtitle,
        'lines': lines.map((l) => l.toJson()).toList(),
        'highlightStrokes': highlightStrokes.map((s) => s.toJson()).toList(),
        'signatureStrokes': signatureStrokes
            .map((stroke) =>
                stroke.map((p) => {'dx': p.dx, 'dy': p.dy}).toList())
            .toList(),
        'textSignature': textSignature,
      };

  factory EditableFormData.fromJson(Map<String, dynamic> json) {
    final lines = (json['lines'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(FormLineItem.fromJson)
        .toList();
    final highlights = (json['highlightStrokes'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(HighlightStroke.fromJson)
        .toList();
    final sigs = (json['signatureStrokes'] as List? ?? [])
        .whereType<List>()
        .map((stroke) => stroke
            .whereType<Map>()
            .map((m) => Offset(
                  (m['dx'] as num?)?.toDouble() ?? 0,
                  (m['dy'] as num?)?.toDouble() ?? 0,
                ))
            .toList())
        .toList();
    return EditableFormData(
      title: (json['title'] ?? 'Form 1040').toString(),
      year: (json['year'] ?? '2026').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      lines: lines,
      highlightStrokes: highlights,
      signatureStrokes: sigs,
      textSignature: (json['textSignature'] ?? 'John Doe').toString(),
    );
  }

  factory EditableFormData.forTitle(String title) {
    return EditableFormData(
      title: title,
      year: '2026',
      subtitle: 'U.S. Individual Income Tax Return',
      lines: const [
        FormLineItem(label: 'YOUR FIRST NAME', value: 'JOHN D.', isHeaderField: true),
        FormLineItem(label: 'HOME ADDRESS', value: '742 EVERGREEN TERRACE, APT 4B', isHeaderField: true),
        FormLineItem(label: '1a  Wages, tips (W-2, box 1)', value: '\$64,850.00'),
        FormLineItem(label: '2b  Taxable interest', value: '\$142.30'),
        FormLineItem(label: '9   Total income', value: '\$64,992.30', valueColor: Color(0xFF168DB3)),
        FormLineItem(label: '12  Standard deduction', value: '\$14,600.00'),
        FormLineItem(label: '15  Taxable income', value: '\$50,392.30'),
        FormLineItem(label: '34  Refund overpaid', value: '\$1,240.00', valueColor: Color(0xFF2E9E6B)),
      ],
    );
  }
}
