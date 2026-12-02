import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/pdf_downloader.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../routes/app_routes.dart';
import '../controllers/documents_controller.dart';
import '../models/editable_form_data.dart';
import '../widgets/a4_form_sheet.dart';
import '../widgets/pdf_editor_toolbar.dart';
import '../widgets/signature_pad_dialog.dart';

typedef _TextSnapshot = ({String title, String year, String subtitle, List<FormLineItem> lines});

class PdfEditorView extends StatefulWidget {
  const PdfEditorView({super.key});

  @override
  State<PdfEditorView> createState() => _PdfEditorViewState();
}

class _PdfEditorViewState extends State<PdfEditorView> {
  static const List<Color> _highlightPalette = [
    Color(0xFFFFEB3B), Color(0xFF4DD0E1), Color(0xFF81C784), Color(0xFFF48FB1), Color(0xFFFFB74D),
  ];

  late EditableFormData _formData;
  late _TextSnapshot _committedText;
  late TextEditingController _titleCtrl;
  late TextEditingController _yearCtrl;
  late TextEditingController _subtitleCtrl;
  late List<TextEditingController> _labelCtrls;
  late List<TextEditingController> _valueCtrls;

  final List<_TextSnapshot> _textHistory = [];
  final List<List<HighlightStroke>> _highlightHistory = [];
  final List<List<List<Offset>>> _signHistory = [];

  Timer? _textDebounce;
  bool _hasPendingTextEdit = false;
  bool _isSavingCopy = false;
  String? _docId;
  String _docCategory = 'other';
  String _activeTool = 'Text';
  Color _selectedColor = _highlightPalette.first;
  double _highlightOpacity = 0.38;
  double _highlightWidth = 14.0;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is Map) {
      _activeTool = arg['tool'] as String? ?? 'Text';
      _docId = arg['docId'] as String?;
      _docCategory = arg['category'] as String? ?? 'other';
      _formData = arg['formData'] is EditableFormData
          ? (arg['formData'] as EditableFormData).clone()
          : EditableFormData.forTitle(arg['title'] as String? ?? 'Form 1040');
    } else {
      _formData = EditableFormData.forTitle('Form 1040');
    }
    _committedText = _captureText();
    _titleCtrl = TextEditingController(text: _formData.title);
    _yearCtrl = TextEditingController(text: _formData.year);
    _subtitleCtrl = TextEditingController(text: _formData.subtitle);
    _labelCtrls = _formData.lines.map((l) => TextEditingController(text: l.label)).toList();
    _valueCtrls = _formData.lines.map((l) => TextEditingController(text: l.value)).toList();
    if (_activeTool == 'Sign') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openSignaturePad());
    }
  }

  @override
  void dispose() {
    _textDebounce?.cancel();
    _titleCtrl.dispose();
    _yearCtrl.dispose();
    _subtitleCtrl.dispose();
    for (final c in _labelCtrls) { c.dispose(); }
    for (final c in _valueCtrls) { c.dispose(); }
    super.dispose();
  }

  _TextSnapshot _captureText() => (
        title: _formData.title,
        year: _formData.year,
        subtitle: _formData.subtitle,
        lines: List<FormLineItem>.from(_formData.lines),
      );

  void _syncTextToModel() {
    _formData.title = _titleCtrl.text;
    _formData.year = _yearCtrl.text;
    _formData.subtitle = _subtitleCtrl.text;
    for (int i = 0; i < _formData.lines.length; i++) {
      _formData.lines[i] = _formData.lines[i].copyWith(label: _labelCtrls[i].text, value: _valueCtrls[i].text);
    }
  }

  void _applyTextToControllers() {
    _titleCtrl.text = _formData.title;
    _yearCtrl.text = _formData.year;
    _subtitleCtrl.text = _formData.subtitle;
    for (int i = 0; i < _formData.lines.length; i++) {
      _labelCtrls[i].text = _formData.lines[i].label;
      _valueCtrls[i].text = _formData.lines[i].value;
    }
  }

  void _onFieldChanged() {
    _hasPendingTextEdit = true;
    _textDebounce?.cancel();
    _textDebounce = Timer(const Duration(milliseconds: 450), _commitPendingText);
  }

  void _commitPendingText() {
    _textDebounce?.cancel();
    if (!_hasPendingTextEdit) {
      _syncTextToModel();
      return;
    }
    _hasPendingTextEdit = false;
    _textHistory.add(_committedText);
    _syncTextToModel();
    _committedText = _captureText();
  }

  Future<void> _openSignaturePad() async {
    final result = await Get.dialog<List<List<Offset>>>(SignaturePadDialog(initialStrokes: _formData.signatureStrokes));
    if (result != null && mounted) {
      _signHistory.add(_formData.signatureStrokes.map((s) => List<Offset>.from(s)).toList());
      setState(() => _formData.signatureStrokes = result);
    }
  }

  Future<void> _downloadPdf() async {
    _commitPendingText();
    final bytes = buildPdfBytes(_formData);
    final savedPath = await savePdfToDevice(bytes, _formData.title);
    AppSnackbar.showSuccess(title: 'PDF Downloaded', message: 'Saved as $savedPath');
  }

  void _handleUndo() {
    if (_activeTool == 'Text') {
      _commitPendingText();
      if (_textHistory.isEmpty) {
        AppSnackbar.showWarning(title: 'Undo', message: 'Nothing left to undo.');
        return;
      }
      final prev = _textHistory.removeLast();
      setState(() {
        _formData.title = prev.title;
        _formData.year = prev.year;
        _formData.subtitle = prev.subtitle;
        _formData.lines = List<FormLineItem>.from(prev.lines);
        _committedText = _captureText();
        _applyTextToControllers();
      });
    } else if (_activeTool == 'Highlight') {
      if (_highlightHistory.isEmpty) {
        AppSnackbar.showWarning(title: 'Undo', message: 'Nothing left to undo.');
        return;
      }
      setState(() => _formData.highlightStrokes = _highlightHistory.removeLast());
    } else if (_activeTool == 'Sign') {
      if (_signHistory.isEmpty) {
        AppSnackbar.showWarning(title: 'Undo', message: 'Nothing left to undo.');
        return;
      }
      setState(() => _formData.signatureStrokes = _signHistory.removeLast());
    }
  }

  void _onToolTap(String tool) {
    if (tool == 'Undo') { _handleUndo(); return; }
    if (tool == 'Share') { _openShareSheet(); return; }
    _commitPendingText();
    setState(() => _activeTool = tool);
    if (tool == 'Sign') _openSignaturePad();
  }

  Future<void> _saveCopy() async {
    if (_isSavingCopy) return;
    _commitPendingText();
    setState(() => _isSavingCopy = true);
    try {
      final bytes = buildPdfBytes(_formData);
      final controller = Get.isRegistered<DocumentsController>()
          ? Get.find<DocumentsController>()
          : Get.put(DocumentsController());
      final err = await controller.saveCopyPdfToDocuments(
        bytes: bytes,
        formData: _formData,
        category: _docCategory,
        docId: _docId,
      );
      if (!mounted) return;
      setState(() => _isSavingCopy = false);
      if (err == null) {
        Get.back();
        AppSnackbar.showSuccess(
          title: 'Edit PDF',
          message: 'Copy saved to My Documents.',
        );
      } else {
        AppSnackbar.showError(title: 'Save Copy Failed', message: err);
      }
    } catch (_) {
      if (mounted) setState(() => _isSavingCopy = false);
      AppSnackbar.showError(
        title: 'Save Copy Failed',
        message: 'Could not save copy.',
      );
    }
  }

  void _openShareSheet() {
    _commitPendingText();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: const BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.download_outlined, color: AppColors.ink), title: const Text('Download PDF to Device', style: TextStyle(fontWeight: FontWeight.w600)), onTap: () { Get.back(); _downloadPdf(); }),
            ListTile(
              leading: const Icon(Icons.copy_outlined, color: AppColors.ink),
              title: const Text('Copy Summary', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                final text = '${_formData.title}\n${_formData.lines.map((l) => '${l.label}: ${l.value}').join('\n')}';
                Clipboard.setData(ClipboardData(text: text));
                Get.back();
                AppSnackbar.showInfo(title: 'Copied', message: 'Form text copied to clipboard.');
              },
            ),
            ListTile(leading: const Icon(Icons.send_outlined, color: AppColors.cyan), title: const Text('Send via Fax', style: TextStyle(fontWeight: FontWeight.w600)), onTap: () { Get.back(); Get.toNamed(AppRoutes.addFaxDetails); }),
          ],
        ),
      ),
    );
  }

  String get _toolHint => switch (_activeTool) {
        'Highlight' => 'Drag anywhere on the form to highlight',
        'Sign' => 'Tap signature area or Sign button to draw your signature',
        _ => 'Tap any word or double-tap/drag to edit inline',
      };

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      backgroundAsset: AppAssets.homepageBg,
      body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      InkWell(onTap: () { _commitPendingText(); Get.back(result: _formData); }, borderRadius: BorderRadius.circular(999), child: Container(width: 38, height: 38, decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle), child: const Icon(Icons.arrow_back, size: 18, color: AppColors.ink))),
                      const SizedBox(width: 14),
                      const Expanded(child: Text('Edit PDF', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink))),
                      ElevatedButton(onPressed: _isSavingCopy ? null : _saveCopy, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.white, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999))), child: Text(_isSavingCopy ? 'Saving...' : 'Save copy', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
                    ],
                  ),
                ),
                Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(_toolHint, style: const TextStyle(fontSize: 11.5, color: AppColors.grey, fontWeight: FontWeight.w600))),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: A4FormSheet(
                      data: _formData, isTextEditable: _activeTool == 'Text', isHighlightMode: _activeTool == 'Highlight',
                      titleController: _titleCtrl, yearController: _yearCtrl, subtitleController: _subtitleCtrl,
                      labelControllers: _labelCtrls, valueControllers: _valueCtrls, onFieldChanged: _onFieldChanged,
                      onHighlightStart: (pt) { _highlightHistory.add(_formData.highlightStrokes.map((s) => s.clone()).toList()); setState(() => _formData.highlightStrokes.add(HighlightStroke(points: [pt], color: _selectedColor, opacity: _highlightOpacity, strokeWidth: _highlightWidth))); },
                      onHighlightUpdate: (pt) { if (_formData.highlightStrokes.isEmpty) return; setState(() => _formData.highlightStrokes.last.points.add(pt)); },
                      onSignatureTap: _openSignaturePad,
                    ),
                  ),
                ),
                PdfEditorToolbar(activeTool: _activeTool, palette: _highlightPalette, selectedColor: _selectedColor, opacity: _highlightOpacity, strokeWidth: _highlightWidth, onColorSelect: (c) => setState(() => _selectedColor = c), onOpacityChanged: (v) => setState(() => _highlightOpacity = v), onWidthChanged: (v) => setState(() => _highlightWidth = v), onToolTap: _onToolTap),
              ],
            ),
      ),
    );
  }
}
