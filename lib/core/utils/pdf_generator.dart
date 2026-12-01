import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../modules/documents/models/editable_form_data.dart';

const String _dataMarker = '%TAXRELIEF_DATA:';

/// Extracts embedded [EditableFormData] from PDF bytes if present.
EditableFormData? extractFormDataFromPdf(Uint8List bytes) {
  try {
    final text = latin1.decode(bytes, allowInvalid: true);
    final idx = text.lastIndexOf(_dataMarker);
    if (idx == -1) return null;
    final start = idx + _dataMarker.length;
    final end = text.indexOf('\n', start);
    final encoded = (end == -1 ? text.substring(start) : text.substring(start, end)).trim();
    if (encoded.isEmpty) return null;
    final jsonStr = utf8.decode(base64Decode(encoded));
    final map = jsonDecode(jsonStr);
    if (map is Map<String, dynamic>) return EditableFormData.fromJson(map);
  } catch (_) {}
  return null;
}

/// Generates a single-page A4 PDF (595x842 pt) matching [A4FormSheet].
Uint8List buildPdfBytes(EditableFormData data) {
  const double w = 595;
  const double h = 842;
  const double pad = 36;
  final s = StringBuffer();

  void setFill(Color c) => s.writeln(
      '${c.r.toStringAsFixed(3)} ${c.g.toStringAsFixed(3)} ${c.b.toStringAsFixed(3)} rg');
  void setStroke(Color c) => s.writeln(
      '${c.r.toStringAsFixed(3)} ${c.g.toStringAsFixed(3)} ${c.b.toStringAsFixed(3)} RG');

  void drawText(String text, double x, double y,
      {String font = '/F1', double size = 11, Color color = const Color(0xFF0A2540)}) {
    setFill(color);
    s.writeln('BT $font ${size.toStringAsFixed(1)} Tf ${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} Td (${_escapePdf(text)}) Tj ET');
  }

  void drawRightText(String text, double rightX, double y,
      {String font = '/F1', double size = 11, Color color = const Color(0xFF0A2540)}) {
    final estWidth = _measureText(text, size, bold: font == '/F2');
    drawText(text, (rightX - estWidth).clamp(pad, rightX), y, font: font, size: size, color: color);
  }

  void drawDivider(double y) {
    setStroke(const Color(0xFFE5ECF2));
    s.writeln('0.8 w ${pad.toStringAsFixed(1)} ${y.toStringAsFixed(1)} m ${(w - pad).toStringAsFixed(1)} ${y.toStringAsFixed(1)} l S');
  }

  // Header: Title & Year + Subtitle (keep font sizes unchanged, match A4FormSheet vertical %)
  double y = h - 54;
  drawText(data.title, pad, y, font: '/F2', size: 20);
  drawRightText(data.year, w - pad, y, font: '/F2', size: 16);
  y -= 24;
  drawText(data.subtitle, pad, y, size: 12);
  y -= 20;
  drawDivider(y);
  y -= 22;

  // Form lines
  bool drewSecondDivider = false;
  for (int i = 0; i < data.lines.length; i++) {
    final line = data.lines[i];
    if (i == 2 && !drewSecondDivider) {
      drewSecondDivider = true;
      drawDivider(y + 8);
      y -= 20;
    }
    if (y < 120) break;
    if (line.isHeaderField) {
      drawText(line.label, pad, y, size: 10, color: const Color(0xFF6B7C93));
      y -= 18;
      drawText(line.value, pad, y, font: '/F2', size: 13.5);
      y -= 28;
    } else {
      drawText(line.label, pad, y, size: 12.5, color: const Color(0xFF6B7C93));
      drawRightText(
        line.value,
        w - pad,
        y,
        font: '/F2',
        size: 13,
        color: line.valueColor ?? const Color(0xFF0A2540),
      );
      y -= 27.5;
    }
  }

  // Signature area (bottom-right)
  const double sigRight = w - pad;
  const double sigBaseY = 44;
  if (data.signatureStrokes.isNotEmpty) {
    const double boxW = 240;
    const double boxH = 76;
    const double boxX = sigRight - boxW;
    const double boxY = sigBaseY + 14;
    double maxX = 0;
    for (final stroke in data.signatureStrokes) {
      for (final p in stroke) {
        if (p.dx > maxX) maxX = p.dx;
      }
    }
    final double shiftX = maxX > 0 ? (1.0 - maxX) * boxW : 0;
    setStroke(const Color(0xFF0A2540));
    s.writeln('1 J 1 j 2.6 w');
    for (final stroke in data.signatureStrokes) {
      if (stroke.length < 2) continue;
      final fx = boxX + stroke.first.dx * boxW + shiftX;
      final fy = boxY + (1.0 - stroke.first.dy) * boxH;
      s.write('${fx.toStringAsFixed(1)} ${fy.toStringAsFixed(1)} m ');
      for (int i = 1; i < stroke.length; i++) {
        final px = boxX + stroke[i].dx * boxW + shiftX;
        final py = boxY + (1.0 - stroke[i].dy) * boxH;
        s.write('${px.toStringAsFixed(1)} ${py.toStringAsFixed(1)} l ');
      }
      s.writeln('S');
    }
  } else {
    drawRightText(data.textSignature, sigRight, sigBaseY + 20,
        font: '/F3', size: 17, color: const Color(0xFF2AACC3));
  }
  drawRightText('Signature', sigRight, sigBaseY, size: 11, color: const Color(0xFF6B7C93));

  // Highlight strokes overlay (normalized 0..1 across page)
  if (data.highlightStrokes.isNotEmpty) {
    s.writeln('q /GS1 gs 1 J 1 j');
    for (final hs in data.highlightStrokes) {
      if (hs.points.isEmpty) continue;
      setStroke(hs.color);
      s.writeln('${(hs.strokeWidth * 1.4).toStringAsFixed(1)} w');
      final fx = hs.points.first.dx * w;
      final fy = (1.0 - hs.points.first.dy) * h;
      s.write('${fx.toStringAsFixed(1)} ${fy.toStringAsFixed(1)} m ');
      for (int i = 1; i < hs.points.length; i++) {
        final px = hs.points[i].dx * w;
        final py = (1.0 - hs.points[i].dy) * h;
        s.write('${px.toStringAsFixed(1)} ${py.toStringAsFixed(1)} l ');
      }
      s.writeln('S');
    }
    s.writeln('Q');
  }

  final stream = s.toString();
  final streamBytes = latin1.encode(stream);
  final objects = <String>[
    '1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n',
    '2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n',
    '3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R /F2 6 0 R /F3 7 0 R >> /ExtGState << /GS1 << /CA 0.38 /ca 0.38 >> >> >> >> endobj\n',
    '4 0 obj << /Length ${streamBytes.length} >>\nstream\n$stream\nendstream endobj\n',
    '5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n',
    '6 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >> endobj\n',
    '7 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Times-Italic >> endobj\n',
  ];

  final out = BytesBuilder()..add(latin1.encode('%PDF-1.4\n'));
  final offsets = <int>[0];
  for (final obj in objects) {
    offsets.add(out.length);
    out.add(latin1.encode(obj));
  }
  final xrefOffset = out.length;
  out.add(latin1.encode('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n'));
  for (int i = 1; i < offsets.length; i++) {
    out.add(latin1.encode('${offsets[i].toString().padLeft(10, '0')} 00000 n \n'));
  }
  final encodedData = base64Encode(utf8.encode(jsonEncode(data.toJson())));
  out.add(latin1.encode(
      'trailer << /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xrefOffset\n$_dataMarker$encodedData\n%%EOF'));
  return out.toBytes();
}

double _measureText(String text, double size, {bool bold = false}) {
  double total = 0;
  for (final code in text.codeUnits) {
    final ch = String.fromCharCode(code);
    if (ch == '.' || ch == ',' || ch == ' ') {
      total += 0.28;
    } else if (ch == 'i' || ch == 'l' || ch == 'I' || ch == '1') {
      total += bold ? 0.36 : 0.32;
    } else if (ch == 'W' || ch == 'M' || ch == 'm' || ch == 'w') {
      total += 0.78;
    } else if (code >= 65 && code <= 90) {
      total += 0.66;
    } else {
      total += bold ? 0.56 : 0.53;
    }
  }
  return total * size;
}

String _escapePdf(String input) => input
    .replaceAll('\\', '\\\\')
    .replaceAll('(', '\\(')
    .replaceAll(')', '\\)')
    .replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
