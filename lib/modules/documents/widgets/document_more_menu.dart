import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/pdf_downloader.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../routes/app_routes.dart';
import '../controllers/documents_controller.dart';
import '../models/document_item_model.dart';
import '../models/editable_form_data.dart';

class DocumentMoreMenu extends StatelessWidget {
  const DocumentMoreMenu({
    super.key,
    required this.doc,
    required this.controller,
  });

  final DocumentItemModel doc;
  final DocumentsController controller;

  Future<void> _download() async {
    var formData = controller.getSavedFormData(docId: doc.id, title: doc.title);
    if (formData == null && doc.id.isNotEmpty) {
      formData = await controller.loadFormDataFromServer(doc.id);
    }
    final data = formData ?? EditableFormData.forTitle(doc.title.replaceAll(RegExp(r'\s*\(Copy\)$', caseSensitive: false), ''));
    final bytes = buildPdfBytes(data);
    final saved = await savePdfToDevice(bytes, data.title);
    AppSnackbar.showSuccess(
      title: 'PDF Downloaded',
      message: '${doc.title} downloaded ($saved).',
    );
  }

  Future<void> _rename() async {
    final ctrl = TextEditingController(text: doc.title);
    await Get.dialog(
      AlertDialog(
        title: const Text(
          'Rename Document',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter new name'),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final next = ctrl.text.trim();
              Get.back();
              if (next.isNotEmpty && next != doc.title) {
                controller.renameDocument(doc, next);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_horiz, color: AppColors.grey),
      color: AppColors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        switch (value) {
          case 'download':
            _download();
          case 'preview':
            Get.toNamed(AppRoutes.previewEdit, arguments: doc);
          case 'rename':
            _rename();
          case 'delete':
            controller.openDeleteSheet(doc);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'download',
          child: Text('Download', style: TextStyle(fontSize: 14, color: AppColors.ink)),
        ),
        PopupMenuItem(
          value: 'preview',
          child: Text('Preview & Edit', style: TextStyle(fontSize: 14, color: AppColors.ink)),
        ),
        PopupMenuItem(
          value: 'rename',
          child: Text('Rename', style: TextStyle(fontSize: 14, color: AppColors.ink)),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Text('Delete', style: TextStyle(fontSize: 14, color: AppColors.error)),
        ),
      ],
    );
  }
}
