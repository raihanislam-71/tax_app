import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/pdf_downloader.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../routes/app_routes.dart';
import '../controllers/documents_controller.dart';
import '../models/document_item_model.dart';
import '../models/editable_form_data.dart';
import '../widgets/a4_form_sheet.dart';

class PreviewEditView extends StatefulWidget {
  const PreviewEditView({super.key});

  @override
  State<PreviewEditView> createState() => _PreviewEditViewState();
}

class _PreviewEditViewState extends State<PreviewEditView> {
  late EditableFormData _formData;
  String? _nextRoute;
  String _docCategory = 'other';
  String? _docId;
  String _originalTitle = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final (title, nextRoute, category, docId) = _parseArgs();
    _nextRoute = nextRoute;
    _docCategory = category;
    _docId = docId;
    _originalTitle = title;
    final saved = Get.isRegistered<DocumentsController>()
        ? Get.find<DocumentsController>()
            .getSavedFormData(docId: _docId, title: title)
        : null;
    _formData = saved ?? EditableFormData.forTitle(title);
    if (saved == null && _docId != null && _docId!.isNotEmpty) {
      _loadServerFormData();
    }
  }

  Future<void> _loadServerFormData() async {
    if (!Get.isRegistered<DocumentsController>() || _docId == null) return;
    final loaded =
        await Get.find<DocumentsController>().loadFormDataFromServer(_docId!);
    if (loaded != null && mounted) {
      setState(() => _formData = loaded);
    }
  }

  (String, String?, String, String?) _parseArgs() {
    final arg = Get.arguments;
    if (arg is String) {
      return (
        arg.startsWith('/') ? 'Tax_Return_2024.pdf' : arg,
        arg.startsWith('/') ? arg : null,
        'other',
        null,
      );
    }
    if (arg is DocumentItemModel) {
      return (
        arg.title,
        null,
        arg.isIrsForm ? 'other' : (arg.category.isNotEmpty ? arg.category : 'other'),
        arg.isIrsForm || arg.id.isEmpty ? null : arg.id,
      );
    }
    if (arg is Map) {
      final doc = arg['document'] is DocumentItemModel ? arg['document'] as DocumentItemModel : null;
      final nextRoute = arg['nextRoute'] as String?;
      final title = doc?.title ?? (arg['title'] as String? ?? 'Form 1040');
      final cat = (doc != null && !doc.isIrsForm && doc.category.isNotEmpty)
          ? doc.category
          : 'other';
      final id = (doc != null && !doc.isIrsForm && doc.id.isNotEmpty) ? doc.id : null;
      return (title, nextRoute, cat, id);
    }
    return ('Form 1040', null, 'other', null);
  }

  Future<void> _saveChanges() async {
    if (_nextRoute != null) {
      Get.toNamed(_nextRoute!);
      return;
    }
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final bytes = buildPdfBytes(_formData);
      final controller = Get.isRegistered<DocumentsController>()
          ? Get.find<DocumentsController>()
          : Get.put(DocumentsController());
      final err = await controller.saveEditedPdfToDocuments(
        bytes: bytes,
        formData: _formData,
        category: _docCategory,
        docId: _docId,
        originalTitle: _originalTitle,
      );
      if (!mounted) return;
      setState(() => _isSaving = false);
      if (err == null) {
        Get.back(closeOverlays: true);
        AppSnackbar.showSuccess(
          title: 'Saved',
          message: 'Changes saved to ${_formData.title}.',
        );
      } else {
        AppSnackbar.showError(
          title: 'Save Failed',
          message: err,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _isSaving = false);
      AppSnackbar.showError(
        title: 'Save Failed',
        message: 'Could not save changes.',
      );
    }
  }

  Future<void> _openEditor(String tool) async {
    final updated = await Get.toNamed(
      AppRoutes.pdfEditor,
      arguments: {
        'tool': tool,
        'formData': _formData.clone(),
        'docId': _docId,
        'category': _docCategory,
      },
    );
    if (updated is EditableFormData && mounted) {
      setState(() => _formData = updated);
    }
  }

  Future<void> _downloadPdf() async {
    final bytes = buildPdfBytes(_formData);
    final savedPath = await savePdfToDevice(bytes, _formData.title);
    AppSnackbar.showSuccess(title: 'PDF Downloaded', message: 'Saved as $savedPath');
  }

  void _openMoreSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppColors.ink),
              title: const Text('Edit PDF', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _openEditor('Text');
              },
            ),
            ListTile(
              leading: const Icon(Icons.download_outlined, color: AppColors.ink),
              title: const Text('Download PDF', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _downloadPdf();
              },
            ),
            ListTile(
              leading: const Icon(Icons.send_outlined, color: AppColors.cyan),
              title: const Text('Send via Fax', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.addFaxDetails);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      backgroundAsset: AppAssets.homepageBg,
      body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Get.back(closeOverlays: true),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_back, size: 18, color: AppColors.ink),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Preview & Edit',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _openEditor('Text'),
                        icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.ink),
                      ),
                      IconButton(
                        onPressed: () => AppSnackbar.showInfo(title: 'Preview', message: 'Document preview refreshed.'),
                        icon: const Icon(Icons.refresh, size: 20, color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: A4FormSheet(
                      data: _formData,
                      onSignatureTap: () => _openEditor('Sign'),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(999)),
                  child: const Text('A4 · 1 / 1', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.white)),
                ),
                const SizedBox(height: 12),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(18)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _toolItem(Icons.text_fields, 'Text', () => _openEditor('Text')),
                      _toolItem(Icons.highlight, 'Highlight', () => _openEditor('Highlight')),
                      _toolItem(Icons.edit_outlined, 'Sign', () => _openEditor('Sign')),
                      _toolItem(Icons.more_horiz, 'More', _openMoreSheet),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              _nextRoute != null ? 'Continue  →' : 'Save Changes  →',
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _toolItem(IconData icon, String label, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: const Color(0xFFF3F6F9), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: AppColors.ink),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.grey)),
          ],
        ),
      );
}
